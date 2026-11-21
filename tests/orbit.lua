-- Adapted Orbit: external clock, transport, editing, note cleanup and LCD budget.
local time,mask,midi,frames,bytes,peak=1000000,0,{},0,0,0
function gmicros() return time end
function grxm(kind,value) if kind==2 then mask=value return value end return value or 1 end
function gms(ch,cmd,n,v)
 assert(ch>=0 and ch<=15 and n>=0 and n<=127 and v>=0 and v<=127)
 midi[#midi+1]={ch,cmd,n,v}
end
function gis(...) end
function gtt(index,ms) assert(index==14 and ms>0) end
function gtp(index) assert(index==14) end
local screen={}
local function bounds(x1,y1,x2,y2)
 assert(x1>=0 and y1>=0 and x2<=319 and y2<=239,'Orbit drew outside LCD')
end
function screen:ldaf(x1,y1,x2,y2,c) bounds(x1,y1,x2,y2) bytes=bytes+19 end
function screen:ldrrf(x1,y1,x2,y2,r,c) bounds(x1,y1,x2,y2) bytes=bytes+21 end
function screen:ldl(x1,y1,x2,y2,c)
 assert(x1>=0 and y1>=0 and x1<=319 and y1<=239 and x2>=0 and y2>=0 and x2<=319 and y2<=239)
 bytes=bytes+19
end
function screen:ldpo(xs,ys,c)
 for i,x in ipairs(xs) do assert(x>=0 and x<=319 and ys[i]>=0 and ys[i]<=239) end
 bytes=bytes+24+4*#xs
end
function screen:ldft(text,x,y,size,c)
 assert(size==8 and x>=0 and y>=0 and x+#text*8<=320 and y+8<=240,'Orbit text overflow')
 bytes=bytes+32+#text
end
function screen:ldsw() bytes=bytes+8 assert(bytes<2048,'Orbit exceeded draw queue: '..bytes) peak=math.max(peak,bytes) frames=frames+1 end
function get(index,event) assert(index==13 and event=='ld') bytes=0 VSN1.draw(screen) end
local sys={}
VSN1.init(sys)
assert(mask==7 and type(sys.rtmrx_cb)=='function','Realtime reception was not enabled')
local engine=package.loaded['/00/orbit']
local function rx(byte) time=time+20833 sys:rtmrx_cb({},byte) end
local function on_count()
 local n=0 for _,v in ipairs(midi) do if v[2]==144 then n=n+1 end end return n
end
local function button(i,state,ms)
 return {ind=function()return i end,bst=function()return state and 127 or 0 end,bel=function()return ms or 60 end,
  glc=function()end,glp=function()end,epva=function()return state and 1 or 127 end}
end
local function tap(i)
 VSN1.select(button(i,true));VSN1.select(button(i,false))
end
local function turn(up) VSN1.turn(button(8,up)) end
rx(250) for i=1,6 do rx(248) end
assert(on_count()==0,'Keyboard mode emitted sequencer notes')
VSN1.toggle_mode()
assert(engine.play and engine.channel==3,'Orbit did not join the running transport on the selected channel')
rx(248)
assert(engine.ctr==0 and on_count()>0)
for i=1,5 do rx(248) end
assert(engine.ctr==0,'Orbit advanced faster than six clocks per step')
rx(248) assert(engine.ctr==1)
local counter=engine.ctr
for i=1,5 do time=time+40000 VSN1.tick() end
assert(engine.ctr==counter,'A display timer advanced the sequence without MIDI clock')
rx(254) assert(engine.ctr==counter,'Active sensing advanced the sequence')
rx(252) assert(not engine.play and next(engine.on)==nil,'Stop left notes held')
local stopped=engine.ctr
rx(251) for i=1,6 do rx(248) end
assert(engine.ctr==stopped+1,'Continue reset the playhead')
rx(250) rx(248) assert(engine.ctr==0,'Start did not reset the playhead')
-- Duplicate pad-pressure events must not toggle twice; muting cuts a held note.
VSN1.pad(button(4,true));VSN1.pad(button(4,true))
assert(engine.tr[1].mute and engine.on[1]==nil)
VSN1.pad(button(4,false))
VSN1.pad(button(1,true));VSN1.pad(button(1,false)) assert(engine.sel==2)
tap(9);local hits=engine.tr[2].h;turn(true);assert(engine.tr[2].h==math.min(engine.tr[2].s,hits+1))
tap(10);turn(false);assert(engine.tr[2].s==15)
tap(11);turn(true);assert(engine.tr[2].r>=0 and engine.tr[2].r<engine.tr[2].s)
tap(12);assert(engine.par==4);tap(12);assert(engine.par==5)
local root=R;turn(true);assert(R==(root+1)%12)
tap(12);assert(engine.par==6);local scale=Si;turn(true);assert(Si==scale%#Sc+1)
tap(12);assert(engine.par==4)
for t=1,4 do
 local n=engine.note(t);local in_scale=false
 for _,v in ipairs(Sc[Si]) do if (n-R)%12==v then in_scale=true end end
 assert(in_scale,'Track note escaped the chosen key')
end
for steps=1,16 do
 local tr=engine.tr[1];tr.s=steps;tr.r=0;tr.h=0;engine.calc(1)
 for i=0,steps-1 do assert(not tr.pat[i],'Zero hits was not silent') end
 tr.h=steps;engine.calc(1)
 for i=0,steps-1 do assert(tr.pat[i],'Full hits missed a step') end
end
-- Maximum-size, all-hit drawing must stay within the hardware queue.
for t=1,4 do engine.tr[t].s=16;engine.tr[t].h=16;engine.calc(t) end
engine.full,engine.infod=true,true;time=time+40000
VSN1.tick() assert(frames>0)
-- Hold-and-turn edits velocity, not external clock tempo or randomization.
VSN1.wheel(button(8,true));local velocity=ORBIT_VELOCITY or 100
turn(false);VSN1.wheel(button(8,false,900))
assert(ORBIT_VELOCITY==velocity-1)
-- Clock loss sends Note Off and never falls back to an internal clock.
rx(250);rx(248);time=time+800000;VSN1.tick()
assert(not engine.play and engine.clock_lost and next(engine.on)==nil,'Clock-loss watchdog left notes held')
local before=on_count()
for i=1,10 do time=time+40000 VSN1.tick() end
assert(on_count()==before,'Clock loss started an internal sequence')
-- Leaving Orbit must release every sounding note and retain keyboard mode.
rx(250);rx(248);VSN1.toggle_mode()
assert(not engine.play and next(engine.on)==nil)
rx(248);assert(on_count()>=before)
rx(252)
print('PASS: Orbit external 24PPQN clock / six clocks per step; Start/Stop/Continue, no timer clock, clock-loss cleanup, editing, all keys, mutes and max LCD budget '..peak..' bytes.')
