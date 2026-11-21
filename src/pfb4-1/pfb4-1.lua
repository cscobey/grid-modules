-- PFB4 channels 1-4: original event code moved verbatim into a Lua library.
-- Existing gestures/modes retained; pots/faders now use MIDI feedback pickup.
local M = {}
local handlers = {}
local pickup

-- Address profile roles so stacked and rearranged modules remain connected.
local function send_po(code)
    gis(nil,nil,"if PO16 then "..code.." end")
end
local function send_peer(code)
    gis(nil,nil,"if PFB4_2 then "..code.." end")
end

-- Fourth channel button: two short taps toggle ch4 CC85, preserving hold-shift.
local function loop_button(self)
    if self:bst()>0 then
        if self.loop_down then return end
        self.loop_down=true
        self.loop_second=self.loop_wait or false
        self.loop_wait=false
        gtp(11)
        if self.loop_second then
            local key=3*128+85
            local current=GRID_CC_VALUES[key] or 0
            local value=current>=64 and 0 or 127
            GRID_CC_VALUES[key]=value
            gms(3,176,85,value)
            gis(nil,nil,"if VSN1 and VSN1.cc then VSN1.cc(3,85,"..value..") end")
        end
    elseif self.loop_down then
        self.loop_down=false
        if not self.loop_second and self:bel()<300 then
            self.loop_wait=true
            gtt(11,300)
        end
        self.loop_second=false
    end
end

handlers[0] = {}
handlers[0][0] = function(self)
    --[[@cb]] --[[Potmeter Init]]
end

handlers[0][1] = function(self)
    --[[@spc]] self:pmo(7)self:pmi(0)self:pma(127)--[[@sglp]] self:glp(-1,-1)--[[@cb]] local e=self:ind()local cc=75 if ele[e+8]:bst()==127 then cc=77 end gms(e,176,cc,self:pva())self.saved_value=self:pva()r_m_t()
end

handlers[0][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[1] = {}
handlers[1][0] = function(self)
    --[[@cb]] --[[Potmeter Init]]
end

handlers[1][1] = function(self)
    --[[@spc]] self:pmo(7)self:pmi(0)self:pma(127)--[[@sglp]] self:glp(-1,-1)--[[@cb]] local e=self:ind()local cc=75 if ele[e+8]:bst()==127 then cc=77 end gms(e,176,cc,self:pva())self.saved_value=self:pva()r_m_t()
end

handlers[1][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[2] = {}
handlers[2][0] = function(self)
    --[[@cb]] --[[Potmeter Init]]
end

handlers[2][1] = function(self)
    --[[@spc]] self:pmo(7)self:pmi(0)self:pma(127)--[[@sglp]] self:glp(-1,-1)--[[@cb]] local e=self:ind()local cc=75 if ele[e+8]:bst()==127 then cc=77 end gms(e,176,cc,self:pva())self.saved_value=self:pva()r_m_t()
end

handlers[2][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[3] = {}
handlers[3][0] = function(self)
    --[[@cb]] --[[Potmeter Init]]
end

handlers[3][1] = function(self)
    --[[@spc]] self:pmo(7)self:pmi(0)self:pma(127)--[[@sglp]] self:glp(-1,-1)--[[@cb]] local e=self:ind()local cc=75 if ele[e+8]:bst()==127 then cc=77 end gms(e,176,cc,self:pva())self.saved_value=self:pva()r_m_t()
end

handlers[3][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[4] = {}
handlers[4][0] = function(self)
    --[[@cb]] --[[Potmeter Init]]
end

handlers[4][1] = function(self)
    --[[@spc]] self:pmo(7)self:pmi(0)self:pma(127)--[[@sglp]] self:glp(-1,-1)--[[@cb]] local e=self:ind()local v=self:pva()local ch=e-4 gms(ch,176,76,v)self.saved_value=v r_m_t()
end

handlers[4][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[5] = {}
handlers[5][0] = function(self)
    --[[@cb]] --[[Potmeter Init]]
end

handlers[5][1] = function(self)
    --[[@spc]] self:pmo(7)self:pmi(0)self:pma(127)--[[@cb]] local e=self:ind()local v=self:pva()local ch=e-4 gms(ch,176,76,v)self.saved_value=v r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[5][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[6] = {}
handlers[6][0] = function(self)
    --[[@cb]] --[[Potmeter Init]]
end

handlers[6][1] = function(self)
    --[[@spc]] self:pmo(7)self:pmi(0)self:pma(127)--[[@cb]] local e=self:ind()local v=self:pva()local ch=e-4 gms(ch,176,76,v)self.saved_value=v r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[6][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[7] = {}
handlers[7][0] = function(self)
    --[[@cb]] --[[Potmeter Init]]
end

handlers[7][1] = function(self)
    --[[@spc]] self:pmo(7)self:pmi(0)self:pma(127)--[[@cb]] local e=self:ind()local v=self:pva()local ch=e-4 gms(ch,176,76,v)self.saved_value=v r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[7][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[8] = {}
handlers[8][0] = function(self)
    --[[@cb]] --[[Button Init]]
end

handlers[8][3] = function(self)
    --[[@sbc]] self:bmo(-2)self:bmi(0)self:bma(127)--[[@cb]] local s=self:ind()-7 if self:bst()==127 then if not self.down then self.down=true if self.last_t and self:bel()<300 then local m=s send_peer("s_m(mode=="..m.." and 0 or "..m..")")self.last_t=nil else self.last_t=self:bel()end send_po("P16_shift["..s.."]=true")end else self.down=false send_po("P16_shift["..s.."]=false")end self.saved_value=self:bva()r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[8][6] = function(self)
    --[[@cb]] self.tap=false
end

handlers[9] = {}
handlers[9][0] = function(self)
    --[[@cb]] --[[Button Init]]
end

handlers[9][3] = function(self)
    --[[@sbc]] self:bmo(-2)self:bmi(0)self:bma(127)--[[@cb]] local s=self:ind()-7 if self:bst()==127 then if not self.down then self.down=true if self.last_t and self:bel()<300 then send_peer("s_m(mode==2 and 0 or 2)")send_po("Ch2_alt=not Ch2_alt")self.last_t=nil else self.last_t=self:bel()end send_po("P16_shift[2]=true")end else self.down=false send_po("P16_shift[2]=false")end self.saved_value=self:bva()r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[9][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[10] = {}
handlers[10][0] = function(self)
    --[[@cb]] --[[Button Init]]
end

handlers[10][3] = function(self)
    --[[@sbc]] self:bmo(-2)self:bmi(0)self:bma(127)--[[@cb]] local s=self:ind()-7 if self:bst()>0 then send_po("P16_shift["..s.."]=true")else send_po("P16_shift["..s.."]=false")end self.saved_value=self:bva()if self:bst()>0 then e10_hold=true else e10_hold=false end r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[10][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[11] = {}
handlers[11][0] = function(self)
    --[[@cb]] --[[Button Init]]
end

handlers[11][3] = function(self)
    loop_button(self)
    --[[@sbc]] self:bmo(-2)self:bmi(0)self:bma(127)--[[@cb]] local s=self:ind()-7 if self:bst()>0 then send_po("P16_shift["..s.."]=true")else send_po("P16_shift["..s.."]=false")end self.saved_value=self:bva()if self:bst()>0 then e10_hold=true else e10_hold=false end r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[11][6] = function(self)
    self.loop_wait=false
    --[[@cb]] self.tap=false
end

handlers[255] = {}
handlers[255][0] = function(self)
    --[[@cb]] color_step=0 p_s=false t_t=0 e10_hold=false c={{255,0,0},{255,128,0},{255,255,0},{0,255,0},{0,255,255},{0,0,255},{128,0,255},{128,128,255}}function s_c()for i=0,11 do local x=c[i%4+1]glc(i,1,x[1],x[2],x[3])end end function r_m_t()send_po("r_s()")send_peer("r_s()")x_p()end function s_p()p_s=true t_t=0 for i=0,11 do glpfs(i,1,math.floor((i*21.3)%256),1,3)end gtt(12,2500)end function x_p()p_s=false gtp(12)for i=0,11 do glpfs(i,1,0,0,0)end s_c()for i=0,11 do if ele[i].saved_value~=nil then glp(i,1,ele[i].saved_value)end end end function r_s()if p_s then x_p()end gtt(12,600000)end s_c()
end

handlers[255][4] = function(self)
    gis(nil, nil, "if grid_saver_start then grid_saver_start() end")
    grid_saver_start()
end

handlers[255][6] = function(self)
    --[[@cb]] b=b or{}if not p_s then p_s=true b={}for i=0,11 do glpfs(i,1,0,0,0)end end for i=0,11 do if not b[i]then b[i]={on=false,timer=math.random(2,15),col=math.random(1,8),burst=0}end local q=b[i]q.timer=q.timer-1 if q.timer<=0 then q.on=not q.on if q.on then q.timer=math.random(7,15)q.burst=math.random(1,6)==1 and math.random(4,8)or 0 else q.timer=math.random(17,38)q.col=math.random(1,8)q.burst=0 end end if q.on then local x=c[q.col]if q.burst>0 then q.burst=q.burst-1 if q.burst%2==0 then glc(i,1,0,0,0)glp(i,1,0)else glc(i,1,x[1],x[2],x[3])glp(i,1,127)end else glc(i,1,x[1],x[2],x[3])glp(i,1,127)end else glc(i,1,0,0,0)glp(i,1,0)end end gtt(12,100)
end

local function route(index)
    if index < 4 then
        local cc, channel = 75, index
        if ele[index + 8]:bst() == 127 then cc = 77 end
        return channel, cc
    end
    return index - 4, 76
end

local function start_pickup(system)
    local path = string.format("/%02X/pickup", gpc())
    package.loaded[path] = nil
    pickup = require(path).new({count = 8, route = route,
        send = function(ch, cc, value) gms(ch, 176, cc, value) end,
        wake = function() if r_s then r_s() end end})
    pickup.start(system)
    ele[11].loop_down,ele[11].loop_wait,ele[11].loop_second=false,false,false
    gtp(11)
    grid_saver_start = function() p_s = false gtt(12, 100) end
    -- Remote activity/mode calls must also restore the current destination LEDs.
    local old_wake = r_s
    r_s = function(...) old_wake(...) pickup.poll() end
    grid_wake_local = r_s
    r_m_t = function() pickup.touch() end
    if s_m then
        local old_mode = s_m
        s_m = function(...) old_mode(...) pickup.poll() end
    end
end

function M.run(self, element, event)
    if element == 0 and event == 6 then
        if pickup then pickup.tick() end
        return
    end
    if element < 8 and event == 1 then
        self:pmo(7) self:pmi(0) self:pma(127)
        pickup.move(element, self:pva())
        r_m_t()
        pickup.poll()
        return
    end
    local group = handlers[element]
    local handler = group and group[event]
    if handler then handler(self) end
    if element == 255 and event == 0 then start_pickup(self)
    elseif pickup and not (element == 255 and event == 6) then
        if event == 3 then pickup.touch() end
        pickup.poll()
    end
end

return M
