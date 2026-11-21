-- Multicolor blinking dots; clear both entry and every animation frame.
local M = {}
local lights, dots, blank
local black={0,0,0}
function M.reset() lights,dots,blank={},{},true end
function M.tick()
    local count=math.floor(math.max(24,math.min(88,SAVER_DOTS or 72)))
    for i=1,count do
        local q=dots[i]
        if not q then
            local size=math.random(2,4)
            q={x=math.random(0,320-size),y=math.random(0,240-size),size=size,
                on=math.random(1,3)==1,ticks=math.random(2,16),color=math.random(1,8)}
            dots[i]=q
        end
        q.ticks=q.ticks-1
        if q.ticks<=0 then
            q.on=not q.on
            q.ticks=q.on and math.random(4,15) or math.random(3,25)
            if q.on then
                q.color=math.random(1,8)
                q.x,q.y=math.random(0,320-q.size),math.random(0,240-q.size)
            end
        end
    end
    for i=#dots,count+1,-1 do dots[i]=nil end
    for index = 0, 12 do
        local q = lights[index]
        if not q then
            q = {on = false, ticks = math.random(2, 15), color = math.random(1, 8), burst = 0}
            lights[index] = q
        end
        q.ticks = q.ticks - 1
        if q.ticks <= 0 then
            q.on = not q.on
            if q.on then
                q.ticks = math.random(7, 15)
                q.burst = math.random(1, 6) == 1 and math.random(4, 8) or 0
            else
                q.ticks, q.color, q.burst = math.random(17, 38), math.random(1, 8), 0
            end
        end
        local visible = q.on
        if visible and q.burst > 0 then
            q.burst = q.burst - 1
            visible = q.burst % 2 ~= 0
        end
        local color = visible and Colors[q.color] or B
        local element = ele[index]
        element:glc(1, {{color[1], color[2], color[3], 1}})
        element:glp(1, visible and 127 or 0)
        if index == 8 then
            element:glc(2, {{color[1], color[2], color[3], 1}})
            element:glp(2, visible and 127 or 0)
        end
    end
end






function M.draw(self)
    -- Full background clear must come first, even if the last page had lines.
    self:ldaf(0,0,319,239,black)
    if blank then
        blank=false
        self:ldsw()
        return -- Show a completely black frame before the animation starts.
    end
    local brightness=math.max(10,math.min(100,SAVER_BRIGHT or 65))/100
    for _,q in ipairs(dots) do
        if q.on then
            local c=Colors[q.color]
            local color={math.floor(c[1]*brightness+0.5),math.floor(c[2]*brightness+0.5),math.floor(c[3]*brightness+0.5)}
            self:ldaf(q.x,q.y,q.x+q.size-1,q.y+q.size-1,color)
        end
    end
    self:ldsw()
end
return M
