-- Execute after vsn1_keyboard.lua in the same Lua test VM.
local midi_count, broadcasts, led_changes, illuminated = 0, 0, 0, 0
local frame_bytes, largest_frame, swaps = 0, 0, 0
local rendered_text = {}
local black_only = false
local colored = false
local signature, signatures = {}, {}
function gms(...) midi_count=midi_count+1 end
function gis(x,y,code)
 assert(x==nil and y==nil)
 assert(code:find('grid_wake_local',1,true))
 broadcasts=broadcasts+1
end
ele={}
for index=0,12 do
 ele[index]={
  glc=function() led_changes=led_changes+1 end,
  glp=function(_,layer,value) if value>0 then illuminated=illuminated+1 end end
 }
end
local screen={}
function screen:ldaf(x1,y1,x2,y2,color)
 assert(x1>=0 and x2<=319 and y1>=0 and y2<=239)
 signature[#signature+1]=table.concat({x1,y1,x2,y2,color[1],color[2],color[3]},",")
 if color[1]~=color[2] or color[2]~=color[3] then colored=true end
 if p_s then
  if #signature==1 then
   assert(x1==0 and y1==0 and x2==319 and y2==239,'Background was not cleared before dots')
   assert(color[1]==0 and color[2]==0 and color[3]==0,'Background was not black')
  else
   assert(x2-x1>=1 and x2-x1<=3 and y2-y1>=1 and y2-y1<=3,'Dot size out of range')
  end
 end
 frame_bytes=frame_bytes+19
end
function screen:ldl(x1,y1,x2,y2,color)
 assert(x1>=0 and x1<=319 and x2>=0 and x2<=319)
 assert(y1>=0 and y1<=239 and y2>=0 and y2<=239)
 frame_bytes=frame_bytes+19
end
function screen:ldsw()
 frame_bytes=frame_bytes+8
 swaps=swaps+1
 assert(frame_bytes<2048,'Dots exceeded LCD queue')
 if black_only then assert(#signature==1,'Entry frame contained dots before blackout') end
 largest_frame=math.max(largest_frame,frame_bytes)
 frame_bytes=0
end
function screen:ldr(...) end
function screen:ldrrf(...) end
function screen:ldft(text,x,y,size,color)
 assert(x>=0 and x+#text*8<=320 and y>=0 and y+8<=240)
 rendered_text[#rendered_text+1]=text
 frame_bytes=frame_bytes+32+#text
end
function get(index,event)
 assert(index==13 and event=='ld')
 frame_bytes=0
 signature={}
 VSN1.draw(screen)
 signatures[#signatures+1]=table.concat(signature,";")
 assert(frame_bytes<2048,'Display batch exceeded LCD queue')
 largest_frame=math.max(largest_frame,frame_bytes)
end
VSN1.init({})
broadcasts=0 -- RTM routing is configured at setup, not emitted by the animation.
VSN1.start_saver()
assert(p_s)
assert(#signature==1,'Screensaver did not start with a completely black frame')
local before=swaps
SAVER_DOTS=88
for i=1,150 do VSN1.tick() end
assert(swaps-before==150,'Dots did not update once per timer tick')
SAVER_DOTS=nil
assert(colored,'Dots did not draw their color palette')
assert(midi_count==0 and broadcasts==0,'Idle animation emitted MIDI or wake messages')
assert(led_changes>100 and illuminated>0,'LEDs did not blink')
assert(largest_frame<=1699, "Unexpected batch bytes: "..largest_frame)

local unique={}
for _,v in ipairs(signatures) do unique[v]=true end
local distinct=0 for _ in pairs(unique) do distinct=distinct+1 end
assert(distinct>5,'Dots did not blink')
grid_wake_local()
assert(not p_s and broadcasts==0,'Remote wake re-broadcast itself')
black_only=true
VSN1.start_saver()
assert(p_s)
black_only=false
VSN1.select({ind=function() return 9 end,bst=function() return 127 end})
assert(not p_s and broadcasts==1,'Physical VSN1 activity did not wake peers')
grid_wake_local();assert(broadcasts==1)
VSN1.toggle_mode()
VSN1.start_saver()
assert(not p_s,'Screensaver interrupted Orbit mode')
print('PASS: black entry frame, background cleared before every dots frame, blinking colors, screen bounds and bounded display batches, blinking LEDs, silent idle, VSN peer wake and no echo.')
