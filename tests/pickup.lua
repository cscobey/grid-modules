-- Sources are provided by the host runner; every profile gets a separate VM-like environment.
local function device(source, name)
 local E=setmetatable({}, {__index=_G})
 E.GRID_CC_VALUES={}; E.GRID_PHYSICAL_VALUES={}
 local sent,leds,timers={}, {}, {}
 E.gpc=function() return 0 end
 E.require=function(path)
  assert(path=='/00/pickup')
  return assert(load(PICKUP_SOURCE,'pickup','t',E))()
 end
 E.package={loaded={}}
 E.grxm=function(_,value) return value or 1 end
 E.gtt=function(index,time) timers[index]=time end
 E.gtp=function(index) timers[index]=nil end
 E.gis=function(...) end
 E.glc=function(...) end
 E.glpfs=function(...) end
 E.glp=function(index,layer,value) leds[index]=value end
 E.print=function(...) end
 E.gms=function(ch,cmd,cc,value) sent[#sent+1]={ch,cmd,cc,value} end
 E.ele={}
 for index=0,15 do
  local control={value=0,state=0}
  control.ind=function() return index end
  control.pva=function() return control.value end
  control.bst=function() return control.state end
  control.bva=function() return control.state end
  control.bel=function() return 500 end
  for _,method in ipairs({'pmo','pmi','pma','bmo','bmi','bma','glp','glc'}) do control[method]=function() end end
  E.ele[index]=control
 end
 E.PO16,E.PFB4_1,E.PFB4_2=false,false,false
 local system={}
 local module=assert(load(source,name,'t',E))()
 local po=name=='po16'
 E[po and 'PO16' or (name=='p1' and 'PFB4_1' or 'PFB4_2')]=module
 if po then module.init(system) else module.run(system,255,0) end
 local D={E=E, sent=sent, leds=leds, system=system, module=module}
 function D:rx(ch,cc,value) system:midirx_cb({}, {ch,176,cc,value}) end
 function D:move(index,value)
  E.ele[index].value=value
  if po then module.change(E.ele[index]) else module.run(E.ele[index],index,1) end
 end
 function D:poll()
  if po then module.pickup_tick() else module.run(E.ele[0],0,6) end
 end
 function D:button(index,pressed)
  E.ele[index].state=pressed and 127 or 0
  module.run(E.ele[index],index,3)
 end
 assert(type(system.midirx_cb)=='function' and timers[0]==40)
 return D
end

for _,spec in ipairs({{PO_SOURCE,'po16',0,7},{P1_SOURCE,'p1',0,75},{P2_SOURCE,'p2',4,75}}) do
 local D=device(spec[1],spec[2]);local ch,cc=spec[3],spec[4]
 D:rx(ch,cc,100);assert(D.leds[0]==100 and #D.sent==0)
 D:move(0,20);D:move(0,60);assert(#D.sent==0 and D.leds[0]==100)
 D:move(0,105);assert(#D.sent==1 and D.sent[1][4]==105)
 D:rx(ch,cc,80);D:move(0,100);assert(#D.sent==1 and D.leds[0]==80)
 D:move(0,75);assert(#D.sent==2 and D.sent[2][4]==75)
 D:rx(ch,cc,75);D:move(0,74);assert(#D.sent==3,'Own-value echo re-armed pickup')
 local before=#D.sent;D:move(0,74);assert(#D.sent==before,'Repeated value emitted MIDI')
 print('PASS: '..spec[2]..' feedback LED, blocked movement, target crossing, external re-arm and echo filtering.')
end

local D=device(PO_SOURCE,'po16')
D:rx(0,7,90);D:rx(4,7,30);D:rx(0,71,60)
D:move(0,0);D:move(0,95);assert(D.leds[0]==95)
D.module.bank();assert(D.leds[0]==30)
local n=#D.sent;D:move(0,80);assert(#D.sent==n)
D:move(0,25);assert(D.sent[#D.sent][1]==4 and D.sent[#D.sent][4]==25)
D.module.bank();assert(D.leds[0]==95)
n=#D.sent;D:move(0,50);assert(#D.sent==n)
D:move(0,96);assert(#D.sent==n+1)
D.E.P16_shift[1]=true;D:poll();assert(D.leds[0]==60)
n=#D.sent;D:move(0,90);assert(#D.sent==n)
D:move(0,59);assert(D.sent[#D.sent][3]==71)
D.E.P16_shift[1]=false;D:poll();assert(D.leds[0]==96)
print('PASS: PO16 bank and remote shift swaps select distinct LEDs and require pickup each time.')

for _,spec in ipairs({{P1_SOURCE,'p1',0},{P2_SOURCE,'p2',4}}) do
 local D=device(spec[1],spec[2]);local ch=spec[3]
 D:rx(ch,75,100);D:rx(ch,77,20);D:rx(ch,76,80)
 D:move(0,0);D:move(0,100)
 D:button(8,true);assert(D.leds[0]==20)
 local n=#D.sent;D:move(0,70);assert(#D.sent==n)
 D:move(0,19);assert(D.sent[#D.sent][3]==77)
 D:button(8,false);assert(D.leds[0]==100)
 n=#D.sent;D:move(0,50);assert(#D.sent==n)
 D:move(0,100)
 n=#D.sent;D:move(4,10);D:move(4,50);assert(#D.sent==n)
 D:move(4,81);assert(D.sent[#D.sent][3]==76)
 print('PASS: '..spec[2]..' shifted knob memory and fader pickup.')
end
local P=device(P2_SOURCE,'p2')
P:rx(0,80,65);P:rx(4,76,100)
P:move(4,0);P:move(4,100)
P.E.s_m(1);assert(P.leds[4]==65)
local n=#P.sent;P:move(4,90);assert(#P.sent==n)
P:move(4,64);assert(P.sent[#P.sent][1]==0 and P.sent[#P.sent][3]==80)
P.E.s_m(0);assert(P.leds[4]==100)
print('PASS: PBF4 alternate mode selects the received fader value rather than requiring zero.')

-- Channel-4 double tap preserves hold-shift and follows received loop feedback.
local loop=device(P1_SOURCE,'p1')
local button=loop.E.ele[11]
local elapsed=60
button.bel=function() return elapsed end
local observed,shift_messages={},{}
loop.E.VSN1={cc=function(ch,cc,value) observed[#observed+1]={ch,cc,value} end}
loop.E.gis=function(x,y,code)
 if code:find('VSN1.cc',1,true) then assert(load(code,'feedback','t',loop.E))() end
 if code:find('P16_shift[4]',1,true) then shift_messages[#shift_messages+1]=code end
end
local function tap()
 elapsed=60
 loop:button(11,true)
 loop:button(11,false)
end
tap() assert(#loop.sent==0,'Single tap sent a loop toggle')
loop:button(11,true)
loop:button(11,true) -- Duplicate pressure must not toggle again.
loop:button(11,false)
assert(#loop.sent==1 and loop.sent[1][1]==3 and loop.sent[1][3]==85 and loop.sent[1][4]==127)
assert(#observed==1 and observed[1][3]==127,'VSN1 was not notified')
assert(#shift_messages>=4,'Button lost its existing PO16 shift messages')
tap();tap()
assert(#loop.sent==2 and loop.sent[2][4]==0,'Next double tap did not disable loop')
loop:rx(3,85,127)
tap();tap()
assert(#loop.sent==3 and loop.sent[3][4]==0,'Toggle ignored externally received loop state')
local before=#loop.sent
tap()
loop.module.run(button,11,6) -- Double-tap window expired.
tap()
assert(#loop.sent==before,'Separated taps toggled loop')
loop.module.run(button,11,6)
elapsed=500;loop:button(11,true);loop:button(11,false)
tap()
assert(#loop.sent==before,'A long shift hold counted as a first tap')
print('PASS: pfb4-1 ch4 CC85 double tap, duplicate filtering, timeout, hold-shift, VSN feedback and received-state toggle.')

-- Real peer wake hooks must restore locally rather than echoing notifications.
local peers={device(PO_SOURCE,'po16'),device(P1_SOURCE,'p1'),device(P2_SOURCE,'p2')}
local broadcasts=0
for _,sender in ipairs(peers) do
 sender.E.gis=function(x,y,code)
  if x==nil and y==nil and code:find('grid_wake_local',1,true) then
   broadcasts=broadcasts+1
   assert(broadcasts<10,'Wake notification loop')
   for _,receiver in ipairs(peers) do
    if receiver~=sender then receiver.E.grid_wake_local() end
   end
  end
 end
end
for _,peer in ipairs(peers) do peer.E.p_s=true end
peers[1]:move(0,15)
for _,peer in ipairs(peers) do assert(peer.E.p_s==false) end
assert(broadcasts==1)
for _,peer in ipairs(peers) do peer.E.p_s=true end
peers[2]:move(0,30)
for _,peer in ipairs(peers) do assert(peer.E.p_s==false) end
assert(broadcasts==2)
for _,peer in ipairs(peers) do peer.E.grid_wake_local() end
assert(broadcasts==2,'Received wake re-broadcast itself')
print('PASS: bidirectional peer wake-up restores all modules with no notification loops.')

-- The real profile guards route correctly with the PO16 above the VSN1.
local setup={device(PO_SOURCE,'po16'),device(P1_SOURCE,'p1'),device(P2_SOURCE,'p2')}
local observed={}
local vsn={VSN1={cc=function(ch,cc,value) observed[#observed+1]={ch,cc,value} end},grid_wake_local=function() end}
setmetatable(vsn,{__index=_G})
for _,sender in ipairs(setup) do
 sender.E.gis=function(x,y,code)
  assert(x==nil and y==nil,'Layout still depends on obsolete relative coordinates')
  for _,receiver in ipairs(setup) do
   assert(load(code,'peer message','t',receiver.E))()
  end
  assert(load(code,'vsn message','t',vsn))()
 end
end
setup[2]:button(11,true)
assert(setup[1].E.P16_shift[4]==true,'Left PBF4 channel-4 shift did not reach PO16')
setup[2]:button(11,false)
assert(setup[1].E.P16_shift[4]==false)
setup[3]:button(8,true)
assert(setup[1].E.P16_shift[5]==true,'Middle PBF4 channel-5 shift did not reach PO16')
setup[3]:button(8,false)
assert(setup[1].E.P16_shift[5]==false)
setup[1]:move(2,64);setup[1]:move(3,65)
assert(#observed==2 and observed[1][1]==2 and observed[2][1]==3,'PO16 monitor did not reach VSN1')
local toggle=setup[2].E.ele[11]
toggle.bel=function() return 60 end
setup[2]:button(11,true);setup[2]:button(11,false)
setup[2]:button(11,true);setup[2]:button(11,false)
assert(observed[#observed][1]==3 and observed[#observed][2]==85,'Loop update did not reach VSN1')
for i=1,6 do setup[1]:poll() end -- Let the physical-wake rate limit expire.
for _,peer in ipairs(setup) do peer.E.p_s=true end
setup[1]:move(0,10)
for _,peer in ipairs(setup) do assert(not peer.E.p_s,'Group wake missed a profile') end
print('PASS: stacked-layout routing for both PBF4 shifts, PO16 monitors, loop indicator and group wake.')

-- Middle PBF4's accessible utility button replaces the covered PO16 utility.
local po=setup[1]
po:rx(0,7,70);po:rx(4,7,100)
assert(po.E.Bank==0)
setup[3].module.run({},255,4)
assert(po.E.Bank==4 and po.leds[0]==100,'Remote utility did not select channels 5-8 and their LEDs')
local sent_before=#po.sent
po:move(0,20)
assert(#po.sent==sent_before,'Bank switch bypassed pickup')
po:move(0,105)
assert(po.sent[#po.sent][1]==4 and po.sent[#po.sent][3]==7)
setup[3].module.run({},255,4)
assert(po.E.Bank==0 and po.leds[0]==70,'Second remote utility did not restore channels 1-4')
sent_before=#po.sent
po:move(0,100)
assert(#po.sent==sent_before,'Returning bank bypassed pickup')
po:move(0,65)
assert(po.sent[#po.sent][1]==0 and po.sent[#po.sent][3]==7)
print('PASS: accessible middle-PBF4 utility toggles PO16 banks, restores target LEDs and preserves pickup.')
