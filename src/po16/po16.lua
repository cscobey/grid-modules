-- PO16 controller. Loaded once by the page's System Setup event.
-- MIDI channels are zero-based at the gms boundary.
local M = {}
local pickup
local normal_cc = {7, 1, 2, 10}
local shifted_cc = {71, 72, 73, 74}
local palette = {
    {255, 0, 0}, {255, 128, 0}, {255, 255, 0}, {0, 255, 0},
    {0, 255, 255}, {0, 0, 255}, {128, 0, 255}, {128, 128, 255}
}
local animation = {}
local system_timer = 16
local idle_ms = 600000

local function notify_neighbors(code)
    gis(nil,nil,"if PFB4_1 or PFB4_2 then "..code.." end")
end

function M.colors()
    for index = 0, 15 do
        local color = palette[index % 4 + Bank + 1]
        glc(index, 1, color[1], color[2], color[3])
    end
end

function M.activity()
    if p_s then
        p_s = false
        gtp(system_timer)
        animation = {}
        for index = 0, 15 do
            glpfs(index, 1, 0, 0, 0)
        end
    end
    for index = 0, 15 do
        local value = ele[index].saved_value
        if value ~= nil then glp(index, 1, value) end
    end
    M.colors()
    gtt(system_timer, idle_ms)
    if pickup then pickup.poll() end
end

function M.init(self)
    -- Keep these globals: the existing PBF4 profiles address them directly.
    Bank = Bank or 0
    P16_shift = P16_shift or {false, false, false, false, false, false, false, false}
    Ch2_alt = Ch2_alt or false
    p_s = false
    animation = {}
    midi_auto_ch = function(self) return self:ind() % 4 + Bank end
    s_c = M.colors
    r_s = M.activity
    grid_wake_local = M.activity
    grid_saver_start = function() p_s = false M.tick() end
    local path = string.format("/%02X/pickup", gpc())
    package.loaded[path] = nil
    pickup = require(path).new({count = 16, route = function(index) return M.route(index) end,
        send = function(ch, cc, value) M.send_cc(ch, cc, value) end, wake = M.activity})
    pickup.start(self)
    M.colors()
    gtt(system_timer, idle_ms)
end

local function route(index)
    local row = math.floor(index / 4) + 1
    local column = index % 4
    local channel = column + Bank + 1
    local shifted = P16_shift[channel]
    local cc = shifted and shifted_cc[row] or normal_cc[row]
    -- Preserve the original alternate behavior in BOTH banks (channels 2 and 6).
    if column == 1 and Ch2_alt then
        cc = (shifted and 84 or 80) + row
    end
    return channel - 1, cc
end

local function send_cc(channel, cc, value)
    gms(channel, 176, cc, value)
    if channel == 2 or channel == 3 then
        gis(nil, nil, "if VSN1 and VSN1.cc then VSN1.cc(" .. channel .. "," .. cc .. "," .. value .. ") end")
    end
end

M.route = route
M.send_cc = send_cc

function M.change(self)
    self:pmo(7) self:pmi(0) self:pma(127)
    pickup.move(self:ind(), self:pva())
    pickup.touch()
    pickup.poll()
end

function M.pickup_tick() pickup.tick() end

function M.bank()
    pickup.touch()
    Bank = Bank == 0 and 4 or 0
    M.colors()
    pickup.poll()
end

function M.tick()
    if not p_s then
        p_s = true
        animation = {}
        -- Existing PBF4 exports define s_p, not start_pulse.
        notify_neighbors("if s_p then s_p() end")
        for index = 0, 15 do glpfs(index, 1, 0, 0, 0) end
    end
    for index = 0, 15 do
        local light = animation[index]
        if not light then
            light = {on = false, ticks = math.random(8, 25), color = math.random(1, 8), burst = 0}
            animation[index] = light
        end
        light.ticks = light.ticks - 1
        if light.ticks <= 0 then
            light.on = not light.on
            if light.on then
                light.ticks = math.random(5, 14)
                light.burst = math.random(1, 6) == 1 and math.random(4, 8) or 0
            else
                light.ticks = math.random(15, 35)
                light.color = math.random(1, 8)
                light.burst = 0
            end
        end
        local visible = light.on
        if visible and light.burst > 0 then
            light.burst = light.burst - 1
            visible = light.burst % 2 ~= 0
        end
        local color = visible and palette[light.color] or {0, 0, 0}
        glc(index, 1, color[1], color[2], color[3])
        glp(index, 1, visible and 127 or 0)
    end
    gtt(system_timer, 100)
end

return M
