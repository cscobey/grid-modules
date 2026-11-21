-- Keyboard drawing, separate from the performance event handlers.
local M={}
local header=require(string.format("/%02X/screen_header",gpc()))
function M.draw(self)
    if Redraw==1 then Redraw=0 local active_keys, pitch_classes = Keys, Kp
    local c=Colors[Ch+1]self:ldaf(0,0,319,239,c)self:ldrrf(2,2,317,237,4,B)local ci=Ch==0 and 1 or Ch local title=(Ch==1 and 'TWINCUSSION' or Chn[ci])..'  CH '..(Ch+1) header.draw(self,title,c)local x,y,w,h,bk=37,70,35,100,50 self:ldr(x,y,x+245,y+h,c)for i=1,6 do if i==1 or i==2 or i==4 or i==5 or i==6 then self:ldl(x+i*w,y+bk,x+i*w,y+h,c)else self:ldl(x+i*w,y,x+i*w,y+h,c)end end for i=1,8 do if active_keys[i]then local p=pitch_classes[i]local k=Px[p+1]if Pb[p+1]==0 then self:ldaf(x+k*w+3,y+bk+2,x+(k+1)*w-2,y+h-2,c)end end end for i=1,5 do local k=x+({1,2,4,5,6})[i]*w-7 self:ldaf(k,y,k+14,y+bk,B)self:ldr(k,y,k+14,y+bk,c)end for i=1,8 do if active_keys[i]and Pb[pitch_classes[i]+1]==1 then local k=Px[pitch_classes[i]+1]self:ldaf(x+k*w-6,y,x+k*w+7,y+bk,c)end end self:ldft("OCT "..O,10,217,12,W)self:ldsw()end
end

return M
