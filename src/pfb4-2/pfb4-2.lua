-- PFB4 channels 5-8: original event code moved verbatim into a Lua library.
-- Existing gestures/modes retained; pots/faders now use MIDI feedback pickup.
local M = {}
local handlers = {}
local pickup

-- Address profile roles so stacked and rearranged modules remain connected.
local function send_po(code)
    gis(nil,nil,"if PO16 then "..code.." end")
end
local function send_peer(code)
    gis(nil,nil,"if PFB4_1 then "..code.." end")
end

handlers[0] = {}
handlers[0][0] = function(self)
    --[[@cb]] --[[Potmeter Init]]
end

handlers[0][1] = function(self)
    --[[@spc]] self:pmo(7)self:pmi(0)self:pma(127)--[[@cb]] local e=self:ind()local v=self:pva()local cc=75 local ch=e+4 if mode~=0 then ch=mode-1 if mode==1 then cc=71+e else cc=91 end elseif ele[e+8]:bst()==127 then cc=77 end gms(ch,176,cc,v)self.saved_value=v r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[0][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[1] = {}
handlers[1][0] = function(self)
    --[[@cb]] --[[Potmeter Init]]
end

handlers[1][1] = function(self)
    --[[@spc]] self:pmo(7)self:pmi(0)self:pma(127)--[[@cb]] local e=self:ind()local v=self:pva()local cc=75 local ch=e+4 if mode~=0 then ch=mode-1 if mode==1 then cc=71+e else cc=92 end elseif ele[e+8]:bst()==127 then cc=77 end gms(ch,176,cc,v)self.saved_value=v r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[1][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[2] = {}
handlers[2][0] = function(self)
    --[[@cb]] --[[Potmeter Init]]
end

handlers[2][1] = function(self)
    --[[@spc]] self:pmo(7)self:pmi(0)self:pma(127)--[[@cb]] local e=self:ind()local v=self:pva()local cc=75 local ch=e+4 if mode~=0 then ch=mode-1 if mode==1 then cc=71+e else cc=93 end elseif ele[e+8]:bst()==127 then cc=77 end gms(ch,176,cc,v)self.saved_value=v r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[2][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[3] = {}
handlers[3][0] = function(self)
    --[[@cb]] --[[Potmeter Init]]
end

handlers[3][1] = function(self)
    --[[@spc]] self:pmo(7)self:pmi(0)self:pma(127)--[[@cb]] local e=self:ind()local v=self:pva()local cc=75 local ch=e+4 if mode~=0 then ch=mode-1 if mode==1 then cc=71+e else cc=94 end elseif ele[e+8]:bst()==127 then cc=77 end gms(ch,176,cc,v)self.saved_value=v r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[3][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[4] = {}
handlers[4][0] = function(self)
    --[[@cb]] --[[Potmeter Init]]
end

handlers[4][1] = function(self)
    --[[@spc]] self:pmo(7)self:pmi(0)self:pma(127)--[[@cb]] local e=self:ind()local v=self:pva()local cc=76 local ch=4+(e-4)if mode~=0 then ch=mode-1 if mode==1 then cc=80+(e-4)else cc=71+(e-4)end if not self.catch then if v==0 then self.catch=true end end if self.catch then gms(ch,176,cc,v)end else self.catch=false gms(ch,176,cc,v)end glp(e,1,v)self.saved_value=v r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[4][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[5] = {}
handlers[5][0] = function(self)
    --[[@cb]] --[[Potmeter Init]]
end

handlers[5][1] = function(self)
    --[[@spc]] self:pmo(7)self:pmi(0)self:pma(127)--[[@cb]] local e=self:ind()local v=self:pva()local cc=76 local ch=4+(e-4)if mode~=0 then ch=mode-1 if mode==1 then cc=80+(e-4)else cc=71+(e-4)end if not self.catch then if v==0 then self.catch=true end end if self.catch then gms(ch,176,cc,v)end else self.catch=false gms(ch,176,cc,v)end glp(e,1,v)self.saved_value=v r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[5][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[6] = {}
handlers[6][0] = function(self)
    --[[@cb]] --[[Potmeter Init]]
end

handlers[6][1] = function(self)
    --[[@spc]] self:pmo(7)self:pmi(0)self:pma(127)--[[@cb]] local e=self:ind()local v=self:pva()local cc=76 local ch=4+(e-4)if mode~=0 then ch=mode-1 if mode==1 then cc=80+(e-4)else cc=71+(e-4)end if not self.catch then if v==0 then self.catch=true end end if self.catch then gms(ch,176,cc,v)end else self.catch=false gms(ch,176,cc,v)end glp(e,1,v)self.saved_value=v r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[6][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[7] = {}
handlers[7][0] = function(self)
    --[[@cb]] --[[Potmeter Init]]
end

handlers[7][1] = function(self)
    --[[@spc]] self:pmo(7)self:pmi(0)self:pma(127)--[[@cb]] local e=self:ind()local v=self:pva()local cc=76 local ch=4+(e-4)if mode~=0 then ch=mode-1 if mode==1 then cc=80+(e-4)else cc=71+(e-4)end if not self.catch then if v==0 then self.catch=true end end if self.catch then gms(ch,176,cc,v)end else self.catch=false gms(ch,176,cc,v)end glp(e,1,v)self.saved_value=v r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[7][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[8] = {}
handlers[8][0] = function(self)
    --[[@cb]] --[[Button Init]]
end

handlers[8][3] = function(self)
    --[[@sbc]] self:bmo(-2)self:bmi(0)self:bma(127)--[[@cb]] local e=self:ind()if mode==3 then if self:bst()==127 then gms(6,192,e-8,0)s_m(0)glp(10,1,0)end return end local s=e-3 local n=28+e if mode==1 or mode==2 then if self:bst()==127 then if not self.note_on then self.note_on=true gms(mode-1,144,n,127)end elseif self.note_on then self.note_on=false gms(mode-1,128,n,0)end return end if self:bst()>0 then send_po("P16_shift["..s.."]=true")else send_po("P16_shift["..s.."]=false")end self.saved_value=self:bva()r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[8][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[9] = {}
handlers[9][0] = function(self)
    --[[@cb]] --[[Button Init]]
end

handlers[9][3] = function(self)
    --[[@sbc]] self:bmo(-2)self:bmi(0)self:bma(127)--[[@cb]] local e=self:ind()if mode==3 then if self:bst()==127 then gms(6,192,e-8,0)s_m(0)glp(10,1,0)end return end local s=e-3 local n=28+e if mode==1 or mode==2 then if self:bst()==127 then glp(9,1,127)gms(mode-1,144,n,127)else glp(9,1,127)gms(mode-1,128,n,0)end return end if self:bst()>0 then send_po("P16_shift["..s.."]=true")else send_po("P16_shift["..s.."]=false")end self.saved_value=self:bva()r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[9][6] = function(self)
    --[[@cb]] print("tick")
end

handlers[10] = {}
handlers[10][0] = function(self)
    --[[@cb]] 
end

handlers[10][3] = function(self)
    --[[@sbc]] self:bmo(-2)self:bmi(0)self:bma(127)--[[@cb]] local e=self:ind()local s=e-3 local n=28+e local b=self:bst()if mode==3 then if b==127 then gms(6,192,e-8,0)mode=0 s_m_c()glp(10,1,0)return end end if mode==1 or mode==2 then if b==127 then glp(10,1,127)if not self.note_on then self.note_on=true gms(mode-1,144,n,127)end elseif self.note_on then self.note_on=false glp(10,1,127)gms(mode-1,128,n,0)end else if b==127 then if not self.down then self.down=true if z_tap then e10_hold=false s_m(3)z_tap=false gtp(10)else z_tap=true e10_hold=true gtt(10,300)end end else self.down=false e10_hold=false end end if b==127 then send_po("P16_shift["..s.."]=true")else send_po("P16_shift["..s.."]=false")end self.saved_value=self:bva()r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[10][6] = function(self)
    --[[@cb]] z_tap=false
end

handlers[11] = {}
handlers[11][0] = function(self)
    --[[@cb]] --[[Button Init]]
end

handlers[11][3] = function(self)
    --[[@sbc]] self:bmo(-2)self:bmi(0)self:bma(127)--[[@cb]] local e=self:ind()local b=self:bst()if mode==3 then if self:bst()==127 then gms(6,192,e-8,0)s_m(0)glp(10,1,0)end return end local s=e-3 local n=28+e if mode~=0 then if b==127 then if not self.note_on then self.note_on=true gms(mode-1,144,n,127)end elseif self.note_on then self.note_on=false gms(mode-1,128,n,0)end else if b==127 and not self.down then self.down=true if self.tap then if e10_hold then self.cloud=not self.cloud gms(3,176,83,self.cloud and 127 or 0)else self.mode=not self.mode gms(3,176,81,self.mode and 127 or 0)gms(3,176,82,self.mode and 0 or 127)end self.tap=false gtp(11)else self.tap=true gtt(11,300)end elseif b==0 then self.down=false end end send_po("P16_shift[8]="..(b==127 and "true" or "false"))self.saved_value=self:bva()r_m_t()--[[@sglp]] self:glp(-1,-1)
end

handlers[11][6] = function(self)
    --[[@cb]] self.tap=false if mode==3 and self.tap then self.tap=false gms(6,192,2,0)s_m(0)end
end

handlers[255] = {}
handlers[255][0] = function(self)
    --[[@cb]] p_s=false mode=0 chord_cc={7,1,2,10}drum_cc={90,91,92,93}c={{255,0,0},{255,128,0},{255,255,0},{0,255,0},{0,255,255},{0,0,255},{128,0,255},{128,128,255}}function s_c()for i=0,11 do local x=c[i%4+5]glc(i,1,x[1],x[2],x[3])end for i=8,11 do if ele[i].saved_value~=nil then glp(i,1,ele[i].saved_value)end end end function s_m_c()if mode==0 then s_c()elseif mode==3 then local x=c[7]for i=8,11 do glc(i,1,x[1],x[2],x[3])glp(i,1,127)end else local x=c[mode]for i=0,11 do glc(i,1,x[1],x[2],x[3])glp(i,1,127)end end end function s_m(m)if mode~=m then mode=m for i=4,7 do ele[i].catch=false end end s_m_c()end function r_m_t()send_peer("r_s()")send_po("r_s()")x_p()end function s_p()p_s=true gtt(12,2500)end function x_p()p_s=false gtp(12)for i=0,11 do glpfs(i,1,0,0,0)if ele[i].saved_value~=nil then glp(i,1,ele[i].saved_value)end end s_m_c()end function r_s()x_p()gtt(12,600000)end s_m_c()
end

handlers[255][4] = function(self)
    send_po("if PO16.bank then PO16.bank() end")
end

handlers[255][6] = function(self)
    --[[@cb]] b=b or{}if not p_s then p_s=true b={}for i=0,11 do b[i]={on=false,timer=math.random(2,15)+math.random(5,12),col=((math.random(1,8)+3)%8)+1,burst=0}glpfs(i,1,0,0,0)end end for i=0,11 do if not b[i]then b[i]={on=false,timer=math.random(2,15)+math.random(5,12),col=((math.random(1,8)+3)%8)+1,burst=0}end local q=b[i]q.timer=q.timer-1 if q.timer<=0 then q.on=not q.on if q.on then q.timer=math.random(7,15)q.burst=math.random(1,6)==1 and math.random(4,8)or 0 else q.timer=math.random(17,38)q.col=((q.col+math.random(1,7)-1)%8)+1 q.burst=0 end end if q.on then local x=c[q.col]if q.burst>0 then q.burst=q.burst-1 if q.burst%2==0 then glc(i,1,0,0,0)glp(i,1,0)else glc(i,1,x[1],x[2],x[3])glp(i,1,127)end else glc(i,1,x[1],x[2],x[3])glp(i,1,127)end else glc(i,1,0,0,0)glp(i,1,0)end end gtt(12,100)
end

local function route(index)
    local m = mode or 0
    if index < 4 then
        if m ~= 0 then return m - 1, m == 1 and (71 + index) or (91 + index) end
        return index + 4, ele[index + 8]:bst() == 127 and 77 or 75
    end
    if m ~= 0 then return m - 1, (m == 1 and 80 or 71) + index - 4 end
    return index, 76
end

local function start_pickup(system)
    local path = string.format("/%02X/pickup", gpc())
    package.loaded[path] = nil
    pickup = require(path).new({count = 8, route = route,
        send = function(ch, cc, value) gms(ch, 176, cc, value) end,
        wake = function() if r_s then r_s() end end})
    pickup.start(system)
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
