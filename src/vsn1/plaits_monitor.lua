-- Official Mutable Instruments Plaits 1.2 firmware engine order (blue, green, red).
-- CCs are observed PO16 commands, not feedback from the Plaits audio/CV inputs.
local M = {}
local header=require(string.format("/%02X/screen_header",gpc()))
local values, last_root, chord_index = {}, nil, 0
local engines = {
    "VA + VCF", "PHASE DISTORTION", "6-OP FM: BANK 1", "6-OP FM: BANK 2",
    "6-OP FM: BANK 3", "WAVE TERRAIN", "STRING MACHINE", "CHIPTUNE / ARPS",
    "VIRTUAL ANALOG", "WAVESHAPING", "2-OP FM", "GRANULAR FORMANT",
    "HARMONIC OSC", "WAVETABLE", "CHORDS", "SPEECH",
    "GRANULAR SWARM", "FILTERED NOISE", "PARTICLE NOISE", "INHARMONIC STRING",
    "MODAL RESONATOR", "BASS DRUM", "SNARE DRUM", "HI-HAT"
}
local chords = {"OCTAVES", "FIFTH", "sus4", "minor", "m7", "m9", "m11", "6/9", "maj9", "maj7", "major"}
local controls = {
    {71, "MODE"}, {72, "TIMBRE"}, {73, "MORPH"}, {74, "HARMONICS"},
    {7, "ATTACK"}, {1, "DECAY"}, {2, "SUSTAIN"}, {10, "RELEASE"}
}
-- Default: only an estimate assuming CC 0..127 covers the entire parameter.
-- Set calibrated=true ONLY after matching the FH-2 voltage range and Plaits
-- panel offsets/attenuverters. Alternate firmware/chord tables need new data.
M.mapping = {model_low = 0, model_high = 127, harmonics_low = 0, harmonics_high = 127, calibrated = false}

local function clamp(x, lo, hi) return math.max(lo, math.min(hi, x)) end
local function normalized(value, low, high)
    if high == low then return 0 end
    return clamp((value - low) / (high - low), 0, 1)
end

function M.receive(channel, cc, value)
    if channel ~= 2 or type(value) ~= "number" or value < 0 or value > 127 then return false end
    local known = false
    for _, control in ipairs(controls) do if control[1] == cc then known = true break end end
    if not known then return false end
    if values[cc] == math.floor(value) then return false end
    values[cc] = math.floor(value)
    if cc == 74 then
        -- Stock ChordBank: 11 chords, parameter*1.02, hysteresis=0.075.
        local q = normalized(value, M.mapping.harmonics_low, M.mapping.harmonics_high) * 11.22 - 0.5
        local sign = q > chord_index and -1 or 1
        chord_index = clamp(math.floor(q + sign * 0.075 + 0.5), 0, 10)
    end
    return true
end

function M.note(channel, pitch)
    if channel == 2 then last_root = pitch end
end

function M.engine()
    if values[71] == nil then return nil end
    return clamp(math.floor(normalized(values[71], M.mapping.model_low, M.mapping.model_high) * 23 + 0.5) + 1, 1, 24)
end

function M.chord()
    local engine = M.engine()
    if engine ~= 7 and engine ~= 8 and engine ~= 15 then return nil end
    if values[74] == nil then return nil end
    return chords[chord_index + 1]
end

local function point(x) return math.floor(x + 0.5) end

local function knob(self, x, y, cc, label, color)
    local radius, value = 16, values[cc]
    local muted = {65, 70, 78}
    local previous_x, previous_y
    for step = 0, 12 do
        local angle = math.rad(135 + step * 270 / 12)
        local px, py = point(x + math.cos(angle) * radius), point(y + math.sin(angle) * radius)
        if previous_x then self:ldl(previous_x, previous_y, px, py, muted) end
        previous_x, previous_y = px, py
    end
    if value ~= nil then
        local angle = math.rad(135 + value / 127 * 270)
        self:ldl(x, y, point(x + math.cos(angle) * (radius - 3)), point(y + math.sin(angle) * (radius - 3)), color)
    end
    self:ldft(label, x - #label * 4, y - 27, 8, W)
    local text = value == nil and "--" or tostring(value)
    self:ldft(text, x - #text * 4, y + 19, 8, color)
end

local function envelope(self, color, observed)
    local env = observed or values
    local x0, baseline, peak = 18, 211, 151
    local a, d, sustain, r = env[7], env[1], env[2], env[10]
    -- FH-2-style ADSR shape, using relative rather than calibrated times.
    -- Zero time has zero width. Unknown values stay at zero, not an invented 64.
    local aw = (a or 0) / 127 * 75
    local dw = (d or 0) / 127 * 61
    local rw = (r or 0) / 127 * 75
    local level = (sustain or 0) / 127
    local x1 = x0 + aw
    local x2 = x1 + dw
    -- Keep A/D/R widths independent; the sustain hold fills the remaining axis.
    local x4 = 302
    local x3 = x4 - rw
    local sy = baseline - level * 60
    local muted = {45, 50, 58}
    self:ldl(x0, baseline, 302, baseline, muted)
    if aw == 0 and dw == 0 and level == 0 then
        -- Collapsed zero-duration A/D stages have no visible peak.
        self:ldl(x0, baseline, 302, baseline, color)
    else
        self:ldl(x0, baseline, point(x1), peak, color)
        self:ldl(point(x1), peak, point(x2), point(sy), color)
        self:ldl(point(x2), point(sy), point(x3), point(sy), color)
        self:ldl(point(x3), point(sy), point(x4), baseline, color)
    end
    for i, control in ipairs({{7,"A"},{1,"D"},{2,"S"},{10,"R"}}) do
        local value = env[control[1]]
        self:ldft(control[2] .. " " .. (value == nil and "--" or value), 10 + (i - 1) * 77, 225, 8, W)
    end
end

M.envelope = envelope

function M.draw(self)
    local color = Colors[3]
    self:ldaf(0, 0, 319, 239, B)
    header.draw(self,"PLAITS  CH 3",color)
    local engine = M.engine()
    local prefix = M.mapping.calibrated and "" or "EST "
    local title = engine and (prefix .. engine .. "/24 " .. engines[engine]) or "MODEL --/24"
    self:ldft(title, 8, 18, 8, W)
    knob(self, 160, 60, 74, "HARMONICS", color)
    knob(self, 65, 88, 72, "TIMBRE", color)
    knob(self, 255, 88, 73, "MORPH", color)
    local chord = M.chord()
    if chord then
        local text = prefix .. chord
        self:ldft(text, 160 - #text * 4, 105, 8, color)
    end
    self:ldl(8, 121, 311, 121, {65, 70, 78})
    self:ldft("FH-2 ADSR", 8, 130, 8, color)
    local root_text = "--"
    if last_root then
        root_text = Rn[last_root % 12 + 1] .. (math.floor(last_root / 12) - 1)
    end
    self:ldft(root_text, 144, 130, 8, W)
    envelope(self, color)
    self:ldsw()
end

return M
