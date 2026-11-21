-- ORBIT v1 - 4-voice polymetric Euclidean sequencer for Intech Grid VSN1
-- Sends MIDI notes (e.g. to an Ableton Drum Rack). Loaded from System Setup.

O = {}
local O = O

local COL = {{255, 120, 0}, {0, 200, 255}, {255, 0, 170}, {170, 255, 0}}
local BG, GREY, DARK, WHITE, ACC = {0, 0, 0}, {120, 120, 120}, {38, 38, 46}, {255, 255, 255}, {255, 140, 0}
local function clamp(v, a, b) if v < a then return a elseif v > b then return b end return v end
local CX, CY = 160, 124
local RAD, DOT = {106, 82, 58, 34}, {6, 5, 4, 3}
local PNAME = {"HITS", "STEPS", "ROT", "NOTE"}
local NN = {"C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"}
local SCALES = {{n = "MAJ", s = {0, 2, 4, 5, 7, 9, 11}}, {n = "MIN", s = {0, 2, 3, 5, 7, 8, 10}}}
local BASE = 36   -- degree 0 = root in octave 2

O.root, O.scale = 0, 2

-- track note = scale degree (0..27 = 4 octaves), always inside the key
function O.note(t)
  local d = O.tr[t].d
  local sc = SCALES[O.scale].s
  return clamp(BASE + O.root + 12 * (d // 7) + sc[d % 7 + 1], 0, 127)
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

function O.init(si)
  O.si = si
  local d = {{4, 16, 0}, {2, 16, 4}, {7, 16, 0}, {3, 5, 0}}
  for i, v in ipairs(NN) do if v == ROOT then O.root = i - 1 end end
  O.scale = SCALE == "MAJOR" and 1 or 2
  for t = 1, 4 do
    O.tr[t] = {h = d[t][1], s = d[t][2], r = d[t][3], d = DEGREES[t] or 0, mute = false}
    O.calc(t)
  end
  math.randomseed(gmicros() % 100000)
  if EXT_CLOCK then
    -- MIDI realtime (clock/start/stop) is NOT forwarded from USB by default.
    -- Turn on forward + handling on every module, so the clock reaches the VSN1
    -- whichever module is plugged into the computer.
    pcall(grxm, 2, 7)
    pcall(gis, nil, nil, "grxm(2,7)")
  elseif AUTOPLAY then
    O.start()
  end
end

-- ---------- transport ----------
local function notesoff()
  for t = 1, 4 do
    if O.on[t] then gms(MIDI_CH - 1, 128, O.on[t], 0) O.on[t] = nil end
  end
end

function O.start()
  O.play, O.ctr, O.cc = true, -1, 0
  if not EXT_CLOCK then O.due = gmicros() gtt(O.si, 1) end
  O.infod = true
end

function O.stop()
  O.play = false
  notesoff()
  O.ctr = -1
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
      gms(MIDI_CH - 1, 144, n, VELOCITY)
      O.on[t] = n
    end
  end
  O.stepd = true
  O.flash()
end

-- internal clock: one-shot timer re-armed every step, corrected with micros()
function O.tick()
  if not O.play or EXT_CLOCK then return end
  O.advance()
  local us = 15000000 // BPM          -- one 16th note
  local now = gmicros()
  O.due = O.due + us
  if O.due < now then O.due = now + us end
  gtt(O.si, math.floor(clamp((O.due - now) // 1000, 1, 2000)))
end

-- external MIDI clock: 24 ppqn -> 6 ticks per 16th
function O.rtm(b)
  if b == 248 then
    if O.play then
      if O.cc % 6 == 0 then O.advance() end
      O.cc = O.cc + 1
    end
  elseif b == 250 then O.start()
  elseif b == 251 then O.play = true O.infod = true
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
  if ms >= HOLD_MS then O.randall() else O.toggle() end
end

-- raw wheel delta -> whole steps (JOG_DIV raw units per step)
function O.jog(d)
  O.acc = O.acc + d
  local n = 0
  if O.acc >= JOG_DIV then n = O.acc // JOG_DIV
  elseif O.acc <= -JOG_DIV then n = -((-O.acc) // JOG_DIV) end
  if n == 0 then return end
  O.acc = O.acc - n * JOG_DIV
  if O.jd then
    O.jt = true
    BPM = clamp(BPM + n, 40, 240)
    O.infod = true
    return
  end
  local tr = O.tr[O.sel]
  if O.par == 1 then tr.h = clamp(tr.h + n, 0, tr.s)
  elseif O.par == 2 then tr.s = clamp(tr.s + n, 1, 16)
  elseif O.par == 3 then tr.r = (tr.r + n) % tr.s
  elseif O.par == 4 then tr.d = clamp(tr.d + n, 0, 27)
  elseif O.par == 5 then O.root = (O.root + n) % 12 O.infod = true return
  else O.scale = (O.scale - 1 + n) % #SCALES + 1 O.infod = true return end
  O.calc(O.sel)
  if O.par == 4 then O.infod = true else O.full = true end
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
  local tr = O.tr[O.sel]
  local v = {tr.h, tr.s, tr.r, O.nname(O.note(O.sel)), NN[O.root + 1], SCALES[O.scale].n}
  local name = ({"HITS", "STEPS", "ROT", "NOTE", "ROOT", "SCALE"})[O.par]
  local left = O.jd and ("BPM " .. BPM) or ("T" .. O.sel .. " " .. name .. " " .. v[O.par])
  lcd:ldft(pad(left, 14), 4, 4, 8, O.jd and WHITE or COL[O.sel])
  local right = NN[O.root + 1] .. " " .. SCALES[O.scale].n
  lcd:ldft(pad(right, 6), 268, 4, 8, GREY)
  lcd:ldrrf(CX - 6, CY - 6, CX + 6, CY + 6, 6, O.play and GREEN or RED)
end

function O.draw(lcd)
  if not (O.full or O.stepd or O.infod) then return end
  local now = gmicros()
  if now - O.last < 40000 then return end   -- rate limit
  O.last = now
  if O.full then
    O.full, O.stepd, O.infod = false, false, true
    lcd:ldaf(0, 0, 320, 240, BG)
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
    end
  elseif O.stepd then
    O.stepd = false
    for t = 1, 4 do
      local tr = O.tr[t]
      local cp = O.ctr % tr.s
      dot(lcd, t, (cp - 1) % tr.s, false)
      dot(lcd, t, cp, true)
    end
  end
  if O.infod then O.infod = false texts(lcd) end
  lcd:ldsw()
end

return O
