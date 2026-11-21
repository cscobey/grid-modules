-- Channel-4 monitor routing, unknown-state honesty, shared envelope and no echo.
local labels, segments, bytes, midi = {}, {}, 0, 0
local positions={}
local system={}
function grxm(_,v) return v or 1 end
function gms(...) midi=midi+1 end
function gtt(index,ms) assert(index==14 and ms>0) end
function gtp(index) assert(index==14) end
function gis(...) end
local screen={}
function screen:ldaf(x1,y1,x2,y2,c)
 assert(x1>=0 and y1>=0 and x2<=319 and y2<=239)
 bytes=bytes+19
end
function screen:ldft(text,x,y,size,c)
 assert(size==8 and x>=0 and y>=0 and x+#text*8<=320 and y+8<=240)
 positions[text]={x,y}
 labels[#labels+1]=text
 bytes=bytes+32+#text
end
function screen:ldl(x1,y1,x2,y2,c)
 assert(x1>=0 and y1>=0 and x2<=319 and y2<=239)
 segments[#segments+1]={x1,y1,x2,y2,c}
 bytes=bytes+19
end
function screen:ldsw() assert(bytes<2048,'Channel-4 monitor exceeded LCD queue') end
function get(index,event)
 assert(index==13 and event=='ld')
 labels,segments,bytes={},{},0
 VSN1.draw(screen)
end
local function label(wanted)
 for _,v in ipairs(labels) do if v==wanted then return true end end
 return false
end
local function draw() Redraw=1 get(13,'ld') end
VSN1.init(system)
DIST_LOOP_CC,DIST_SAMPLE_CC=nil,nil
Ch=3 draw()
assert(label('DISTING  CH 4') and label('LOOP --') and not label('SAMPLE'))
local scale,root=Sn[Si],'ROOT '..Rn[R+1]
assert(positions[scale][1]+#scale*8==312 and positions[scale][2]==6,'Scale not right-aligned beside instrument')
assert(positions[root][1]+#root*8==312 and positions[root][2]==30,'Root not right-aligned on former sample-label row')
assert(positions['LOOP --'][2]==30,'Loop status moved from header row')
assert(not label('LOOP OFF'),'Unobserved loop falsely displayed OFF')
-- Known ADSR controls work with no assumptions about loop/sample mappings.
for _,cc in ipairs({7,1,2,10}) do system:midirx_cb({}, {3,176,cc,0}) end
draw()
assert(label('A 0') and label('D 0') and label('S 0') and label('R 0'))
local flat=false
for _,line in ipairs(segments) do if line[2]==211 and line[4]==211 and line[5]==Colors[4] then flat=true end end
assert(flat,'Channel-4 zero envelope was not flat')
system:midirx_cb({}, {3,176,2,64})
system:midirx_cb({}, {3,144,60,100})
VSN1.tick()
assert(label('S 64') and label('NOTE C4'))
DIST_LOOP_CC=85
system:midirx_cb({}, {3,176,85,127})
VSN1.tick() assert(label('LOOP ON'))
system:midirx_cb({}, {3,176,85,0})
VSN1.tick() assert(label('LOOP OFF'))
assert(not label('SAMPLE'),'Removed sample field returned')
system:midirx_cb({}, {2,176,7,92})
draw() assert(label('A 0'),'Plaits CC changed channel-4 envelope')
assert(midi==0,'Read-only monitor emitted MIDI')
DIST_LOOP_CC,DIST_SAMPLE_CC=nil,nil
print('PASS: channel-4 envelope, right-aligned scale/root, removed sample field, CC85 loop, note display, channel isolation and no MIDI echo.')
