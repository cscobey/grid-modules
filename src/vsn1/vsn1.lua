-- VSN1R: keyboard, channel monitors and MIDI-clocked Orbit.
local M = {}
local hp=string.format("/%02X/screen_header",gpc())
package.loaded[hp]=nil
local kp=string.format("/%02X/keyboard_view",gpc())
package.loaded[kp]=nil
local keyboard=require(kp)
local monitor_path = string.format("/%02X/plaits_monitor", gpc())
package.loaded[monitor_path] = nil
local monitor = require(monitor_path)
local dp=string.format("/%02X/disting_monitor",gpc())
package.loaded[dp]=nil
local disting=require(dp)
local saver_path = string.format("/%02X/vsn_saver", gpc())
package.loaded[saver_path] = nil
local saver = require(saver_path)
local op=string.format("/%02X/orbit",gpc())
package.loaded[op]=nil
local orbit=require(op)
local wake_sent = false
local held = {}
local modifiers, pad_down = {}, {}
local timer, idle_ms = 14, 600000
local frame_ms, keyboard_ms = 40, 1000
local idle_elapsed = 0
local monitor_pending = false
local mode="keyboard"
local clock_running,clock_phase=false,0

local function clamp(value, low, high)
    return math.max(low, math.min(high, value))
end

local function pad_pitch(index)
    local scale = Sc[Si]
    return 12 + 12 * (O + math.floor(index / #scale)) + R + scale[index % #scale + 1]
end

local function note_off(channel, pitch)
    gms(channel, 128, pitch, 0)
end

function M.release_all()
    for index, note in pairs(held) do
        note_off(note.channel, note.pitch)
        held[index] = nil
        if Keys then Keys[index + 1] = false end
    end
    if #orbit.tr==4 then orbit.stop() end
    Redraw = 1
end

function M.restore_leds()
    if mode=="orbit" then orbit.leds() return end
    local color = Colors[Ch + 1]
    for index = 0, 12 do
        local value = index < 8 and (Keys[index + 1] and 127 or 0) or (Sel == index - 8 and 127 or 0)
        ele[index]:glc(1, {{color[1], color[2], color[3], 1}})
        ele[index]:glp(1, value)
    end
    local dim, bright = {}, {}
    for i = 1, 3 do dim[i], bright[i] = math.floor(color[i] * 0.25), math.floor(color[i] * 0.75) end
    ele[8]:glc(2, {{dim[1],dim[2],dim[3],1},{bright[1],bright[2],bright[3],1},{dim[1],dim[2],dim[3],1}})
    ele[8]:glp(2, 127)
end

function M.activity()
    local was_asleep = p_s
    p_s, idle_elapsed = false, 0
    Redraw = 1
    if was_asleep then saver.reset() M.restore_leds() end
end

function M.user_activity()
    M.activity()
    if not wake_sent then
        gis(nil, nil, "if grid_wake_local then grid_wake_local() end")
        wake_sent = true
    end
end

function M.start_saver()
    if mode == "orbit" or next(held) then return end
    p_s, idle_elapsed = true, idle_ms
    saver.reset()
    saver.tick()
    Redraw = 1
    get(13, "ld")
    gtt(timer, 100)
end

function M.init(self)
    Sc={{0,1,2,3,4,5,6,7,8,9,10,11},{0,2,4,5,7,9,11},{0,2,3,5,7,9,10},{0,1,3,5,7,8,10},{0,2,4,6,7,9,11},{0,2,4,5,7,9,10},{0,2,3,5,7,8,10},{0,2,4,7,9},{0,3,5,7,10}}
    Sn={"CHROMATIC","IONIAN","DORIAN","PHRYGIAN","LYDIAN","MIXOLYDIAN","AEOLIAN","MAJOR PENT","MINOR PENT"}
    Rn={"C","C#","D","D#","E","F","F#","G","G#","A","A#","B"}
    Colors={{255,0,0},{255,128,0},{255,255,0},{0,255,0},{0,255,255},{0,0,255},{128,0,255},{128,128,255}}
    W={255,255,255}
    B={0,0,0}
    Chn={"OVERTONE","PLAITS","DISTING","CH 5","CH 6","ZOIA","CH 8"}
    ChX={184,219,200,252,252,252,252}
    Rx={290,275,290,275,290,290,275,290,275,290,275,290}
    Keys={false,false,false,false,false,false,false,false}
    Si=2 R=0 O=0 Kp={0,0,0,0,0,0,0,0}
    Kx={0,1,2,3,4,5,6,7}
    Kb={0,0,0,0,0,0,0,0}
    Px={0,1,1,2,2,3,4,4,5,5,6,6}
    Pb={0,1,0,1,0,0,1,0,1,0,1,0}
    Ch=3
    Sel=0
    Redraw=1
    held = {}
    modifiers, pad_down = {}, {}
    mode="keyboard"
    clock_running,clock_phase=false,0
    idle_elapsed = 0
    monitor_pending = false
    -- Receive the actual MIDI stream from Grid neighbors and external sources.
    -- Preserve the existing USB-forwarding bit while enabling RX handling.
    grxm(0, grxm(0) | 6)
    self.midirx_cb = function(_, header, event) M.midi_receive(event) end
    self.rtmrx_cb=function(_,header,byte) M.realtime(byte) end
    grxm(2,7)
    r_s = M.activity -- Receive wake-ups locally without forwarding them.
    grid_wake_local = M.activity
    grid_saver_start = M.start_saver
    wake_sent = false
    saver.reset()
    orbit.init()
    gis(nil,nil,"if grid_wake_local then grxm(2,7) end")
    M.activity()
    gtp(timer)
    gtt(timer, keyboard_ms)
end

function M.toggle_mode()
    M.release_all()
    modifiers,pad_down={},{}
    mode=mode=="keyboard" and "orbit" or "keyboard"
    Sel=0
    if mode=="orbit" then orbit.enter(Ch,clock_running,clock_phase) end
    M.restore_leds()
    M.user_activity()
    gtp(timer)
    gtt(timer,mode=="orbit" and frame_ms or keyboard_ms)
end

function M.wheel(self)
    if mode=="orbit" then
        orbit.wheel(self:bst()>0,self:bel())
        M.user_activity()
    end
end

function M.realtime(byte)
    if byte==250 then clock_running,clock_phase=true,0
    elseif byte==251 then clock_running=true
    elseif byte==252 then clock_running=false end
    if mode=="orbit" then orbit.rtm(byte) end
    if byte==248 and clock_running then clock_phase=(clock_phase+1)%6 end
end

function M.pad(self)
    local index, velocity = self:ind(), self:bst()
    if mode=="orbit" then
        orbit.pad(index,velocity>0,self:bel())
        M.user_activity()
        return
    end
    local color = Colors[Ch + 1]
    self:glc(1, {{color[1], color[2], color[3], 1}})
    self:glp(1, velocity)
    if velocity > 0 then
        if held[index] then note_off(held[index].channel, held[index].pitch) end
        local pitch = pad_pitch(index)
        held[index] = {pitch = pitch, channel = Ch}
        Kp[index + 1], Keys[index + 1] = pitch % 12, true
        gms(Ch, 144, pitch, velocity)
        monitor.note(Ch, pitch)
        disting.note(Ch,pitch)
    else
        local note = held[index]
        if note then
            note_off(note.channel, note.pitch)
            held[index] = nil
        end
        Keys[index + 1] = false
    end
    pad_down[index] = velocity > 0
    M.user_activity()
end

function M.select(self)
    local index,pressed=self:ind(),self:bst()>0
    if mode=="orbit" then
        if pressed and not modifiers[index] then orbit.setpar(index-8) end
        modifiers[index]=pressed
        M.user_activity()
        return
    end
    if (index==11 or index==12) and pressed and not modifiers[index] then
        Ch=(Ch+(index==11 and -1 or 1))%8
    end
    modifiers[index]=pressed
    if mode=="keyboard" then
        Sel=modifiers[9] and 1 or modifiers[10] and 2 or 0
    end
    M.restore_leds()
    M.user_activity()
end

function M.turn(self)
    local direction = self:epva() == 1 and 1 or -1
    if mode=="orbit" then
        orbit.jog(direction)
        M.user_activity()
        return
    elseif modifiers[9] then Si=clamp(Si+direction,1,#Sc)
    elseif modifiers[10] then R=clamp(R+direction,0,11)
    elseif not modifiers[11] and not modifiers[12] then O=clamp(O+direction,0,5)
    end
    local color = Colors[Ch + 1]
    local dim, bright = {}, {}
    for i = 1, 3 do
        dim[i], bright[i] = math.floor(color[i] * 0.25), math.floor(color[i] * 0.75)
    end
    self:glc(2, {{dim[1],dim[2],dim[3],1}, {bright[1],bright[2],bright[3],1}, {dim[1],dim[2],dim[3],1}})
    M.user_activity()
end

-- System MIDI RX handler: observe only, never echo MIDI.
function M.midi_receive(event)
    if type(event) ~= "table" or (event[1] ~= 2 and event[1] ~= 3) then return end
    if event[2] == 176 then
        M.cc(event[1], event[3], event[4])
    elseif event[2] == 144 and event[4] > 0 then
        monitor.note(event[1], event[3])
        disting.note(event[1],event[3])
        if Ch == event[1] then M.request_monitor() end
    end
end

-- Receives observed CC commands directly from the PO16, without MIDI echo.
function M.request_monitor()
    M.activity()
    if mode == "keyboard" and not monitor_pending then
        monitor_pending = true
        gtt(timer, 80)
    end
end

function M.cc(channel, cc, value)
    local changed=monitor.receive(channel,cc,value)
    changed=disting.receive(channel,cc,value) or changed
    if changed and Ch==channel then M.request_monitor() end
end

function M.draw(self)
    if Redraw ~= 1 then return end
    if p_s then
        Redraw = 0
        saver.draw(self)
    elseif mode == "orbit" then
        Redraw = 0
        orbit.draw(self)
    elseif Ch == 2 then
        Redraw = 0
        monitor.draw(self)
    elseif Ch==3 then
        Redraw=0
        disting.draw(self)
    else keyboard.draw(self) end
end

function M.tick()
    wake_sent = false
    monitor_pending = false
    local delay = mode == "keyboard" and (Ch == 2 or Ch == 3) and 80 or keyboard_ms
    if mode == "orbit" then
        orbit.watchdog()
        delay = frame_ms
        Redraw = 1
    else
        if next(held) then idle_elapsed = 0
        elseif not p_s then idle_elapsed = idle_elapsed + delay end
        if idle_elapsed >= idle_ms then p_s = true end
        if p_s then saver.tick() delay = 100 Redraw = 1 end
    end
    if Redraw == 1 then get(13, "ld") end
    gtt(timer, delay)
end

return M
