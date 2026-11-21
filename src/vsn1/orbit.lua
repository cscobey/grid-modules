-- Adapted from the community/recommended ORBIT VSN1 profile Ql1asJtLjEodc6GA02Ya.
-- Original preserved in references/orbit/orbit-original.lua. External MIDI clock only.
-- Sends MIDI notes (e.g. to an Ableton Drum Rack). Loaded from System Setup.

local O = {}

local COL = {{255, 120, 0}, {0, 200, 255}, {255, 0, 170}, {170, 255, 0}}
local BG, GREY, DARK, WHITE, ACC = {0, 0, 0}, {120, 120, 120}, {38, 38, 46}, {255, 255, 255}, {255, 140, 0}
local function clamp(v, a, b) if v < a then return a elseif v > b then return b end return v end
local CX, CY = 160, 124
local RAD, DOT = {106, 82, 58, 34}, {6, 5, 4, 3}
local PNAME = {"HITS", "STEPS", "ROT", "NOTE"}
local NN = {"C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"}
-- track note = scale degree (0..27 = 4 octaves), always inside the key
function O.note(t)
  local d=O.tr[t].d
  local sc=Sc[Si]
  return clamp(12+12*_G.O+R+12*(d//#sc)+sc[d%#sc+1],0,127)
end

function O.nname(n) return NN[n % 12 + 1] .. (n // 12 - 1) end

O.tr = {}
O.sel, O.par = 1, 1
O.play = false
O.acc, O.jd, O.jt = 0, false, false   -- jog accumulator, wheel held, turned while held
O.ctr, O.cc, O.due = -1, 0, 0
O.on = {}
O.full, O.stepd, O.infod = true, false, true

local function dim(c, k) return {math.floor(c[1] * k), math.floor(c[2] * k), math.floor(c[3] * k)} end

-- Euclidean pattern: hit at step i if ((i + rot) * hits) mod steps < hits
function O.calc(t)
  local tr = O.tr[t]
  tr.h = clamp(tr.h, 0, tr.s)
  tr.r = clamp(tr.r, 0, tr.s - 1)
  tr.pat, tr.x, tr.y = {}, {}, {}
  for i = 0, tr.s - 1 do
    tr.pat[i] = ((i + tr.r) * tr.h) % tr.s < tr.h and tr.h > 0
    local a = 2 * math.pi * i / tr.s - math.pi / 2
    tr.x[i] = math.floor(CX + math.cos(a) * RAD[t] + 0.5)
    tr.y[i] = math.floor(CY + math.sin(a) * RAD[t] + 0.5)
  end
end

function O.init()
  local d={{4,16,0},{2,16,4},{7,16,0},{3,5,0}}
  local degrees={0,4,9,14}
  for t=1,4 do
    O.tr[t]={h=d[t][1],s=d[t][2],r=d[t][3],d=degrees[t],mute=false}
    O.calc(t)
  end
  O.channel=Ch
  O.on={}
  O.sel,O.par=1,1
  O.full,O.infod,O.stepd=true,true,false
  O.down={}
  O.last_clock=nil
  O.clock_lost=false
  O.play=false
  O.ctr,O.cc=-1,0
end

function O.enter(channel,running,phase)
  O.channel=channel
  O.full,O.infod,O.last=true,true,-40000
  O.down={}
  O.jd,O.jt=false,false
  if running then O.start() O.cc=phase or 0 end
  O.leds()
end

-- ---------- transport ----------
local function notesoff()
  for t = 1, 4 do
    if O.on[t] then gms(O.channel, 128, O.on[t], 0) O.on[t] = nil end
  end
end

function O.start()
  O.play, O.ctr, O.cc = true, -1, 0
  O.last_clock=nil
  O.clock_lost=false
  O.infod = true
end

function O.stop()
  O.play = false
  notesoff()
  O.full, O.infod = true, true
  O.leds()
end

function O.toggle() if O.play then O.stop() else O.start() end end

function O.advance()
  notesoff()
  O.ctr = O.ctr + 1
  for t = 1, 4 do
    local tr = O.tr[t]
    local p = O.ctr % tr.s
    tr.hit = tr.pat[p] and not tr.mute
    if tr.hit then
      local n = O.note(t)
      gms(O.channel, 144, n, ORBIT_VELOCITY or 100)
      O.on[t] = n
    end
  end
  O.stepd = true
  O.flash()
end

-- No timer advances the pattern: only incoming MIDI Clock can step it.
function O.watchdog()
  if O.play and O.last_clock and gmicros()-O.last_clock>750000 then
    O.stop()
    O.clock_lost=true
    O.infod=true
  end
end

-- external MIDI clock: 24 ppqn -> 6 ticks per 16th
function O.rtm(b)
  if b == 248 then
    O.last_clock=gmicros()
    if O.play then
      if O.cc % 6 == 0 then O.advance() end
      O.cc = (O.cc + 1)%6
    end
  elseif b == 250 then O.start()
  elseif b == 251 then O.play = true O.last_clock=nil O.clock_lost=false O.infod = true
  elseif b == 252 then O.stop() end
end

-- ---------- editing ----------
function O.select(t)
  O.sel = t
  O.infod = true
  O.leds()
end

function O.mute(t)
  O.tr[t].mute = not O.tr[t].mute
  if O.tr[t].mute and O.on[t] then gms(O.channel,128,O.on[t],0) O.on[t]=nil end
  O.full, O.infod = true, true
  O.leds()
end

-- 4th small button cycles NOTE -> ROOT -> SCALE
function O.setpar(p)
  if p == 4 and O.par >= 4 then O.par = O.par % 6 + 1 if O.par < 4 then O.par = 4 end
  else O.par = p end
  O.infod = true
end

-- wheel button: press = held; release = play/stop, long hold = randomize all
function O.jpress() O.jd, O.jt = true, false O.infod = true end
function O.jrel(ms)
  O.jd = false
  O.infod = true
  if O.jt then return end
  if ms >= (ORBIT_HOLD_MS or 700) then O.randall() else O.toggle() end
end

-- The host profile keeps its relative +/-1 endless mode.
function O.jog(n)
  if n==0 then return end
  if O.jd then
    O.jt=true
    ORBIT_VELOCITY=clamp((ORBIT_VELOCITY or 100)+n,1,127)
    O.infod=true
    return
  end
  local tr=O.tr[O.sel]
  if O.par==1 then tr.h=clamp(tr.h+n,0,tr.s)
  elseif O.par==2 then tr.s=clamp(tr.s+n,1,16)
  elseif O.par==3 then tr.r=(tr.r+n)%tr.s
  elseif O.par==4 then tr.d=clamp(tr.d+n,0,#Sc[Si]*4-1)
  elseif O.par==5 then R=(R+n)%12 O.infod=true return
  else Si=(Si-1+n)%#Sc+1 O.infod=true return end
  O.calc(O.sel)
  if O.par==4 then O.infod=true else O.full=true end
end

function O.pad(index,pressed,ms)
  if pressed then
    if O.down[index] then return end
    O.down[index]=true
    if index<4 then O.select(index+1) else O.mute(index-3) end
  elseif O.down[index] then
    O.down[index]=false
    if index<4 and ms>=(ORBIT_HOLD_MS or 700) then O.rand(index+1) end
  end
end

function O.wheel(pressed,ms)
  if pressed and not O.jd then O.jpress()
  elseif not pressed and O.jd then O.jrel(ms) end
end

function O.rand(t)
  local tr = O.tr[t]
  tr.s = math.random(5, 16)
  tr.h = math.random(1, tr.s // 2 + 1)
  tr.r = math.random(0, tr.s - 1)
  tr.d = math.random(0, 20)
  O.calc(t)
  O.full, O.infod = true, true
end

function O.randall() for t = 1, 4 do O.rand(t) end end

-- ---------- LEDs ----------
-- buttons 0-3: track select (selected = bright). buttons 4-7: hit flash / mute (red)
O.lv = {}
function O.leds()
  for t = 1, 4 do
    local a, b, c = ele[t - 1], ele[t + 3], COL[t]
    if a then a:glc(1, {{c[1], c[2], c[3], 1}}) a:glp(1, t == O.sel and 255 or 20) end
    if b then
      if O.tr[t].mute then b:glc(1, {{255, 0, 0, 1}}) else b:glc(1, {{c[1], c[2], c[3], 1}}) end
    end
    O.lv[t] = -1
  end
  O.flash()
end

-- per step: only touch LEDs whose brightness actually changes
function O.flash()
  for t = 1, 4 do
    local tr = O.tr[t]
    local v = tr.mute and 40 or ((O.play and tr.hit) and 255 or 15)
    if v ~= O.lv[t] and ele[t + 3] then ele[t + 3]:glp(1, v) O.lv[t] = v end
  end
end

-- ---------- drawing ----------
-- Minimal + fast: dots only, two short text lines, max ~25 screen updates/s.
local GREEN, RED = {40, 220, 120}, {255, 60, 60}
O.last = 0

local function dot(lcd, t, i, cur)
  local tr = O.tr[t]
  local r, c = DOT[t]
  if tr.pat[i] then
    if cur then c = WHITE elseif tr.mute then c = DARK else c = COL[t] end
  else
    c = cur and GREY or DARK
  end
  lcd:ldrrf(tr.x[i] - r, tr.y[i] - r, tr.x[i] + r, tr.y[i] + r, r, c)
end

local function pad(t, n) t = tostring(t) return t .. string.rep(" ", n - #t) end

local function texts(lcd)
  lcd:ldaf(0,0,319,11,BG)
  lcd:ldaf(0,229,95,239,BG)
  lcd:ldaf(264,229,319,239,BG)
  local tr = O.tr[O.sel]
  local v = {tr.h, tr.s, tr.r, O.nname(O.note(O.sel)), NN[R + 1], Sn[Si]}
  local name = ({"HITS", "STEPS", "ROT", "NOTE", "ROOT", "SCALE"})[O.par]
  local left = O.jd and ("VEL " .. (ORBIT_VELOCITY or 100)) or ("T" .. O.sel .. " " .. name .. " " .. v[O.par])
  lcd:ldft(pad(left, 14), 4, 4, 8, O.jd and WHITE or COL[O.sel])
  local right = NN[R + 1] .. " " .. Sn[Si]
  lcd:ldft(right,312-#right*8,4,8,GREY)
  lcd:ldft("CH "..(O.channel+1),4,230,8,GREY)
  local status=O.clock_lost and "LOST" or (O.play and (O.last_clock and "SYNC" or "WAIT") or "PAUSE")
  lcd:ldft(status,312-#status*8,230,8,GREY)
  lcd:ldrrf(CX - 6, CY - 6, CX + 6, CY + 6, 6, O.play and GREEN or RED)
end

function O.draw(lcd)
  if not (O.full or O.stepd or O.infod) then return end
  local now = gmicros()
  if now - O.last < 40000 then return end   -- rate limit
  O.last = now
  if O.full then
    O.full, O.stepd, O.infod = false, false, true
    lcd:ldaf(0, 0, 319, 239, BG)
    for t = 1, 4 do   -- lines first, dots on top
      local tr, xs, ys = O.tr[t], {}, {}
      for i = 0, tr.s - 1 do
        if tr.pat[i] then xs[#xs + 1] = tr.x[i] ys[#ys + 1] = tr.y[i] end
      end
      local lc = dim(COL[t], tr.mute and 0.12 or 0.5)
      if #xs >= 3 then lcd:ldpo(xs, ys, lc) elseif #xs == 2 then lcd:ldl(xs[1], ys[1], xs[2], ys[2], lc) end
    end
    for t = 1, 4 do
      local tr = O.tr[t]
      local cp = O.ctr >= 0 and O.ctr % tr.s or -1
      for i = 0, tr.s - 1 do dot(lcd, t, i, i == cp) end
      tr.drawn=cp>=0 and cp or nil
    end
  elseif O.stepd then
    O.stepd = false
    for t = 1, 4 do
      local tr = O.tr[t]
      local cp = O.ctr % tr.s
      if tr.drawn and tr.drawn~=cp then dot(lcd,t,tr.drawn,false) end
      dot(lcd, t, cp, true)
      tr.drawn=cp
    end
  end
  if O.infod then O.infod = false texts(lcd) end
  lcd:ldsw()
end

return O
