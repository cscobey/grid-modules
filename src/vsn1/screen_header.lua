-- Consistent instrument/scale row with the root right-aligned beneath it.
local M={}
function M.draw(self,title,color)
    self:ldft(title,8,6,8,color)
    local scale=Sn[Si]
    local root='ROOT '..Rn[R+1]
    self:ldft(scale,312-#scale*8,6,8,Sel==1 and color or W)
    self:ldft(root,312-#root*8,30,8,Sel==2 and color or W)
end
return M
