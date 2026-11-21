-- Run from project root with Lua. Verifies outgoing MIDI and monitor forwarding.
gpc = function() return 0 end
package.preload["/00/pickup"] = function() return dofile("src/shared/pickup.lua") end
local controller = dofile('src/po16/po16.lua')
GRID_CC_VALUES = {}
GRID_PHYSICAL_VALUES = {}
function grxm(_, flags) return flags or 1 end
local sent, forwarded = {}, {}
ele = {}
for i=0,15 do ele[i]={} end
function glc(...) end
function glp(...) end
function glpfs(...) end
function gtp(index) assert(index==16) end
function gtt(index,period) assert((index==0 or index==16) and period>0) end
VSN1={cc=function(channel,cc,value) forwarded[#forwarded+1]={channel,cc,value} end}
function gis(x,y,code)
    if code:find('VSN1.cc',1,true) then assert(x==nil and y==nil);assert(load(code))() end
end
function gms(channel,command,cc,value) sent[#sent+1]={channel,command,cc,value} end
controller.init({})
local normal,shifted={7,1,2,10},{71,72,73,74}
local count=0
for _,bank in ipairs({0,4}) do
 for _,alternate in ipairs({false,true}) do
  for _,shift in ipairs({false,true}) do
   for index=0,15 do
    for id in pairs(GRID_CC_VALUES) do GRID_CC_VALUES[id]=nil end
    Bank,Ch2_alt=bank,alternate
    local channel=index%4+bank
    P16_shift[channel+1]=shift
    local value=index*8
    local self={ind=function() return index end,pva=function() return value end,pmo=function() end,pmi=function() end,pma=function() end}
    local before_sent,before_forwarded=#sent,#forwarded
    controller.change(self)
    local row=math.floor(index/4)+1
    local expected=shift and shifted[row] or normal[row]
    if index%4==1 and alternate then expected=(shift and 84 or 80)+row end
    local event=sent[#sent]
    assert(#sent==before_sent+1,'Forwarding emitted extra MIDI')
    assert(event[1]==channel and event[2]==176 and event[3]==expected and event[4]==value)
    if channel==2 or channel==3 then
     local observed=forwarded[#forwarded]
     assert(#forwarded==before_forwarded+1)
     assert(observed[1]==channel and observed[2]==expected and observed[3]==value)
    else assert(#forwarded==before_forwarded) end
    count=count+1
   end
  end
 end
end
print('PASS: '..count..' PO16 mapping cases; channels 3 and 4 forwarded; no extra MIDI.')
