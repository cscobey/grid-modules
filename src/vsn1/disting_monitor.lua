-- Channel 4 Disting envelope and loop monitor.
local M = {}
local header=require(string.format("/%02X/screen_header",gpc()))
local values, note = {}, nil
local plaits=require(string.format("/%02X/plaits_monitor",gpc()))
local function mapped(cc) return type(cc)=='number' and cc>=0 and cc<=127 end
function M.receive(channel,cc,value)
    if channel~=3 or type(value)~='number' or value<0 or value>127 then return false end
    local known=cc==7 or cc==1 or cc==2 or cc==10
        or (mapped(DIST_LOOP_CC) and cc==DIST_LOOP_CC)

    if not known then return false end
    value=math.floor(value)
    if values[cc]==value then return false end
    values[cc]=value
    return true
end
function M.note(channel,pitch)
    if channel~=3 then return false end
    note=pitch
    return true
end
function M.draw(self)
    local color=Colors[4]
    self:ldaf(0,0,319,239,B)
    header.draw(self,'DISTING  CH 4',color)
    local loop=mapped(DIST_LOOP_CC) and values[DIST_LOOP_CC] or nil
    self:ldft('LOOP '..(loop==nil and '--' or (loop>=64 and 'ON' or 'OFF')),8,30,8,color)
    local text=note and (Rn[note%12+1]..(math.floor(note/12)-1)) or '--'
    self:ldft('NOTE '..text,8,52,8,W)
    self:ldl(8,117,311,117,{65,70,78})
    self:ldft('ENVELOPE',8,130,8,color)
    plaits.envelope(self,color,values)
    self:ldsw()
end
return M
