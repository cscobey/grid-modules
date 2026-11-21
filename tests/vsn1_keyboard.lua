-- Run with a Lua runtime from the Grid project root. Grid APIs are stubbed.
gpc = gpc or function() return 0 end
package.preload["/00/screen_header"]=function() return dofile("src/vsn1/screen_header.lua") end
package.preload["/00/keyboard_view"]=function() return dofile("src/vsn1/keyboard_view.lua") end
package.preload["/00/orbit"]=function() return dofile("src/vsn1/orbit.lua") end
package.preload["/00/vsn_saver"] = function() return dofile("src/vsn1/vsn_saver.lua") end
function gis(...) end
ele = {}
for i=0,12 do ele[i]={glc=function() end,glp=function() end} end
package.preload["/00/plaits_monitor"] = package.preload["/00/plaits_monitor"] or function()
    return dofile("src/vsn1/plaits_monitor.lua")
end
package.preload["/00/disting_monitor"] = function() return dofile("src/vsn1/disting_monitor.lua") end
VSN1 = VSN1 or dofile("src/vsn1/vsn1.lua")
local midi, labels, timer_calls, lines = {}, {}, {}, 0
local system, rx_flags,rtm_flags = {}, 1,0
function grxm(kind, flags)
    if kind==2 then rtm_flags=flags return rtm_flags end
    assert(kind == 0)
    if flags ~= nil then rx_flags = flags end
    return rx_flags
end
function gms(channel, command, pitch, velocity)
    assert(channel >= 0 and channel <= 15)
    assert(pitch >= 0 and pitch <= 127 and pitch == math.floor(pitch))
    assert(velocity >= 0 and velocity <= 127)
    midi[#midi + 1] = {channel, command, pitch, velocity}
end
function gtt(index, period)
    assert(index == 14, "VSN1 System timer must be 14; LCD element is 13")
    assert(period > 0 and period <= 65535)
    timer_calls[#timer_calls + 1] = period
end
function gtp(index) assert(index == 14) end
local screen = {}
function screen:ldl(x1,y1,x2,y2,color)
    assert(x1 >= 0 and x2 <= 319 and y1 >= 0 and y2 <= 239)
    assert(type(color) == "table")
    lines = lines + 1
end
function screen:ldaf(...) end
function screen:ldrrf(...) end
function screen:ldr(...) end
function screen:ldft(text,...) labels[#labels + 1] = text end
function screen:ldsw() end
function get(index, event)
    assert(index == 13 and event == "ld")
    VSN1.draw(screen)
end
local function control(index, state, delta)
    return {
        ind = function() return index end,
        bst = function() return state end,
        epva = function() return delta end,
        glc = function() end, glp = function() end
    }
end
local function select_button(index, down) VSN1.select(control(index, down and 127 or 0)) end
local function tap(index) select_button(index,true) select_button(index,false) end
local function turn(direction) VSN1.turn(control(8,0,direction > 0 and 1 or 127)) end
local function pad(index, down) VSN1.pad(control(index,down and 100 or 0)) end
local function last_label(pattern)
    for i = #labels, 1, -1 do if labels[i]:match(pattern) then return labels[i] end end
end
local function tick(n) for i=1,n do VSN1.tick() end end
local function all_notes_off()
    local active = {}
    for _,event in ipairs(midi) do
        local key=event[1]*128+event[3]
        if event[2]==144 then active[key]=true else active[key]=nil end
    end
    assert(next(active)==nil, "A MIDI note was left on")
end

VSN1.init(system)
assert(Si==2 and R==0 and O==0 and Ch==3 and Sel==0)
assert(timer_calls[#timer_calls]==1000)
pad(0,true)
local on=midi[#midi]
select_button(10,true) turn(1) select_button(10,false)
select_button(12,true) turn(1) select_button(12,false)
pad(0,false)
local off=midi[#midi]
assert(off[1]==on[1] and off[3]==on[3] and off[2]==128)
all_notes_off()
print('PASS: keyboard Note Off retains original pitch and channel.')
local saved_si,saved_r,saved_o,saved_ch=Si,R,O,Ch
Si,R,O,Ch=2,0,0,0
turn(1);assert(O==1 and Si==2 and R==0,'Unheld turn did not change octave only')
select_button(9,true);turn(1);select_button(9,false)
assert(Si==3 and O==1,'Hold 9 did not change scale only')
select_button(10,true);turn(1);select_button(10,false)
assert(R==1 and O==1,'Hold 10 did not change root only')
tap(11);assert(Ch==7)
tap(12);assert(Ch==0)
for expected=1,7 do tap(12);assert(Ch==expected) end
tap(12);assert(Ch==0)
select_button(12,true);local selected=Ch;select_button(12,true);assert(Ch==selected,'Duplicate press changed channel twice')
local octave=O;turn(1);assert(O==octave,'Turning while channel button held changed octave')
select_button(12,false)
Si,R,O,Ch=saved_si,saved_r,saved_o,saved_ch
print('PASS: keyboard channel arrows cover all eight channels; hold 9 scale, hold 10 root, unheld octave and duplicate filtering.')


VSN1.init(system);Ch=0;tick(599);assert(not p_s);tick(1);assert(p_s)
VSN1.activity();assert(not p_s)
print('PASS: ten-minute keyboard screensaver and wake-up.')

-- The monitor uses observed CCs only; receiving commands must never emit MIDI.
Ch=2
local before=#midi
local expected_ccs={71,72,73,74,7,1,2,10}
for _,cc in ipairs(expected_ccs) do VSN1.cc(2,cc,64) end
tick(1)
assert(#midi==before,'Monitor echoed MIDI')
assert(last_label('^PLAITS')=='PLAITS  CH 3')
assert(last_label('^A ')=='A 64')
assert(last_label('^HARMONICS')=='HARMONICS')
VSN1.cc(6,7,120)
tick(1)
assert(last_label('^A ')=='A 64','Other MIDI channel modified monitor')
local mon=require('/00/plaits_monitor')
for engine=1,24 do
    mon.receive(2,71,math.floor((engine-1)/23*127+0.5))
    assert(mon.engine()==engine,'Engine name ordering/mapping')
end
mon.receive(2,71,77) -- Engine 15: original chord engine.
local expected={'OCTAVES','FIFTH','sus4','minor','m7','m9','m11','6/9','maj9','maj7','major'}
for index,name in ipairs(expected) do
    mon.receive(2,74,math.floor((index-0.5)/11.22*127+0.5))
    assert(mon.chord()==name,'Stock chord ordering: '..name)
end
mon.receive(2,71,0);assert(mon.chord()==nil,'Non-chord engine showed a chord')
mon.note(2,60);Redraw=1;VSN1.draw(screen)
assert(last_label('^C4$')=='C4')
print('PASS: channel-3 monitor, eight CCs, no MIDI echo, 24 models and 11 stock chords.')

-- Envelope and knob drawing must remain within the LCD at all CC extremes.
for _,value in ipairs({0,127}) do
 for _,cc in ipairs({7,1,2,10,72,73,74}) do mon.receive(2,cc,value) end
 Redraw=1;VSN1.draw(screen)
end
print('PASS: graphical monitor at minimum and maximum CC values.')

-- Simulate firmware dispatch into the actual registered System RX callback.
assert(rx_flags == 7, 'RX flags must preserve USB forwarding and enable internal/external handling')
assert(type(system.midirx_cb) == 'function')
Ch=2
local before=#midi
system:midirx_cb({0,0,0},{2,176,7,93})
tick(1)
assert(last_label('^A ')=='A 93')
system:midirx_cb({0,0,0},{2,176,74,77})
system:midirx_cb({0,0,0},{6,176,7,12})
assert(last_label('^A ')=='A 93')
system:midirx_cb({0,0,0},{2,144,67,100})
tick(1)
assert(last_label('^G4$')=='G4')
assert(#midi==before, 'Native RX callback echoed MIDI')
print('PASS: registered System MIDI RX, routing flags, channel filtering, note tracking and no echo.')

-- Model actual firmware command sizes and fast-font character cells.
local bytes = 0
local metered = {}
function metered:ldaf(...) bytes=bytes+19 end
function metered:ldr(...) bytes=bytes+19 end
function metered:ldl(x1,y1,x2,y2,...)
    assert(x1>=0 and x1<=319 and x2>=0 and x2<=319)
    assert(y1>=0 and y1<=239 and y2>=0 and y2<=239)
    bytes=bytes+19
end
function metered:ldft(text,x,y,size,...)
    local cell=8*math.ceil(size/8)
    assert(size==8,'Monitor must use native 8px font cells')
    assert(x>=0 and x+#text*cell<=320,'Text extends past LCD: '..text)
    assert(y>=0 and y+cell<=240)
    bytes=bytes+21+#text
end
function metered:ldsw() bytes=bytes+8 end
local largest=0
for engine=1,24 do
 mon.receive(2,71,math.floor((engine-1)/23*127+0.5))
 for _,cc in ipairs({72,73,74,7,1,2,10}) do mon.receive(2,cc,127) end
 bytes=0;mon.draw(metered)
 assert(bytes<2048,'Monitor overflows the firmware drawing queue')
 largest=math.max(largest,bytes)
end
print('PASS: all 24 model layouts fit 8px text cells and 2KB draw queue; peak '..largest..' bytes.')
-- Sustained CC input must update on scheduled ticks, without waiting for mode CC.
Ch=2
for value=0,127 do
 system:midirx_cb({0,0,0},{2,176,72,value})
 system:midirx_cb({0,0,0},{2,176,7,value})
 if value%8==0 then tick(1) end
end
tick(1)
assert(last_label('^A ')=='A 127')
assert(timer_calls[#timer_calls]==80)
print('PASS: continuous Timbre/Attack CC stream redraws without model changes.')

-- FH-2-style ADSR: zero settings flat; Sustain changes only the hold level.
local segments={}
local graph={ldaf=function() end,ldft=function() end,ldsw=function() end}
function graph:ldl(x1,y1,x2,y2,color)
 if y1>=145 and y2>=145 and color==Colors[3] then segments[#segments+1]={x1,y1,x2,y2} end
end
for _,cc in ipairs({7,1,2,10}) do mon.receive(2,cc,0) end
mon.draw(graph)
assert(#segments==1)
assert(segments[1][2]==211 and segments[1][4]==211)
mon.receive(2,2,127);segments={};mon.draw(graph)
assert(#segments==4 and segments[3][2]==151 and segments[3][4]==151)
assert(segments[1][1]==segments[1][3],'Zero Attack must have zero width')
local attack_end=segments[1][3]
mon.receive(2,10,127);segments={};mon.draw(graph)
assert(segments[1][3]==attack_end,'Release changed Attack span')
mon.receive(2,7,127);segments={};mon.draw(graph)
assert(segments[1][3]>attack_end,'Attack did not increase its own span')
mon.receive(2,2,0);segments={};mon.draw(graph)
assert(segments[1][4]==151,'Sustain must not change Attack peak')
assert(segments[3][2]==211,'Zero Sustain must lie on baseline')
print('PASS: zero ADSR flat; independent durations; zero Attack instant; Sustain changes hold level only.')

-- Explicit reported case: nonzero Sustain with instantaneous Attack and Decay.
mon.receive(2,7,0)
mon.receive(2,1,0)
mon.receive(2,2,64)
segments={};mon.draw(graph)
assert(#segments==4)
assert(segments[1][1]==segments[1][3] and segments[1][2]>segments[1][4], 'A=0 must rise vertically')
assert(segments[2][1]==segments[2][3] and segments[2][2]<segments[2][4], 'D=0 must fall vertically')
assert(segments[3][2]==segments[3][4] and segments[3][2]>151 and segments[3][2]<211, 'Sustain must set held height')
print('PASS: A=0 vertical rise; D=0 vertical fall; S=64 sets plateau height.')

-- The shared envelope fills the axis while preserving each stage's own width.
for _,a in ipairs({0,64,127}) do
 for _,d in ipairs({0,64,127}) do
  local attack_end,decay_end
  for _,r in ipairs({0,1,64,127}) do
   segments={}
   mon.envelope(graph,Colors[3],{[7]=a,[1]=d,[2]=64,[10]=r})
   assert(#segments==4)
   assert(segments[1][1]==18 and segments[4][3]==302 and segments[4][4]==211,'Envelope did not fill the axis')
   assert(segments[3][3]>=segments[2][3],'Sustain hold ran backwards')
   if attack_end then
    assert(segments[1][3]==attack_end and segments[2][3]==decay_end,'Release changed A/D widths')
   end
   attack_end,decay_end=segments[1][3],segments[2][3]
   if r==0 then assert(segments[4][1]==302,'Zero release was not vertical at the end') end
  end
 end
end
print('PASS: shared ADSR release pinned to x302 at all tested durations; zero release vertical; A/D widths preserved.')
