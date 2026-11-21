-- MIDI CC feedback and soft takeover for physical pots/faders.
-- Cache is shared across bank/shift/mode changes in this module Lua VM.
-- No feedback is echoed.
local M = {}
function M.new(config)
    GRID_CC_VALUES = GRID_CC_VALUES or {}
    GRID_PHYSICAL_VALUES = GRID_PHYSICAL_VALUES or {}
    local values, physical = GRID_CC_VALUES, GRID_PHYSICAL_VALUES
    local bindings = {}
    local wake_cooldown = 0
    local P = {}
    local function key(channel, cc) return channel * 128 + cc end
    local function bind(index)
        local channel, cc = config.route(index)
        if channel == nil then bindings[index] = nil return nil end
        local id = key(channel, cc)
        local binding = bindings[index]
        if not binding or binding.key ~= id then
            binding = {key = id, channel = channel, cc = cc, caught = false, previous = physical[index]}
            bindings[index] = binding
        end
        return binding
    end
    local function led(index, binding)
        local value = values[binding.key]
        if value ~= nil then
            ele[index].saved_value = value
            if not p_s then glp(index, 1, value) end
        elseif not p_s then
            -- An unobserved destination has no trustworthy feedback value.
            glp(index, 1, 0)
            ele[index].saved_value = nil
        end
    end
    function P.poll()
        for index = 0, config.count - 1 do
            local binding = bind(index)
            if binding then led(index, binding) end
        end
    end
    function P.move(index, value)
        local binding = bind(index)
        if not binding then return false end
        value = math.max(0, math.min(127, math.floor(value)))
        local target = values[binding.key]
        local previous = binding.previous
        physical[index] = value
        binding.previous = value
        if target == nil then
            -- No startup dump / feedback yet: first movement initializes it.
            binding.caught = true
        elseif not binding.caught then
            local reached = math.abs(value - target) <= 1
            local crossed = previous ~= nil and (previous - target) * (value - target) <= 0
            binding.caught = reached or crossed
        end
        if not binding.caught then led(index, binding) return false end
        -- Crossing establishes control. Suppress repeated identical CC values.
        local changed = target ~= value
        values[binding.key] = value
        led(index, binding)
        if changed then config.send(binding.channel, binding.cc, value) end
        return changed
    end
    function P.receive(event)
        if type(event) ~= "table" or event[2] ~= 176 then return end
        local channel, cc, value = event[1], event[3], event[4]
        if type(channel) ~= "number" or type(cc) ~= "number" or type(value) ~= "number" then return end
        if channel < 0 or channel > 15 or cc < 0 or cc > 127 or value < 0 or value > 127 then return end
        local id = key(channel, cc)
        value = math.floor(value)
        if values[id] == value then return end -- Own-value echo must not re-arm pickup.
        values[id] = value
        for index = 0, config.count - 1 do
            local binding = bind(index)
            if binding and binding.key == id then
                binding.caught = false
                binding.previous = physical[index]
            end
        end
        if config.wake then config.wake() end
        P.poll()
    end
    function P.touch()
        if config.wake then config.wake() end
        if wake_cooldown <= 0 then
            -- Receivers restore locally; this handler must never re-broadcast.
            gis(nil, nil, "if grid_wake_local then grid_wake_local() end")
            wake_cooldown = 200
        end
    end
    function P.start(system)
        grxm(0, grxm(0) | 6) -- Handle internal Grid and external MIDI; retain USB routing.
        system.midirx_cb = function(_, header, event) P.receive(event) end
        P.poll()
        gtt(0, 40) -- Dedicated pot-0 timer; leave gesture/screensaver timers alone.
    end
    function P.tick()
        wake_cooldown = math.max(0, wake_cooldown - 40)
        P.poll()
        gtt(0, 40)
    end
    return P
end
return M
