-- "NVIM" inside a fire: a milli.nvim splash baked at load time from a DOOM-style fire
-- simulation, with the word drawn as solid letters in the middle of the flames.
-- Used by plugins/snacks.lua. Tune the constants below.
local common = require "milli.shaders.common"

local FONT = { -- 7 rows; each font pixel is drawn 2 cells wide (terminal cells are ~1:2)
  N = { "#...#", "##..#", "##..#", "#.#.#", "#..##", "#..##", "#...#" },
  V = { "#...#", "#...#", "#...#", "#...#", ".#.#.", ".#.#.", "..#.." },
  I = { "###", ".#.", ".#.", ".#.", ".#.", ".#.", "###" },
  M = { "#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#" },
}
local WORD = "NVIM"
local FLAME_ROWS = 8 -- fire above the word
local MARGIN = 4 -- fire columns left/right of the word
local COOLING = 0.9 -- chance per row that a flame cools by 1; higher = shorter fire
local EDGE_DROP = 7 -- floor heat lost at the far edges, gives the fire a peaked shape
local FIRE_MAX = 15 -- hottest colour the fire may reach (15 = last stop, gold in rose-pine)
local FRAMES, DELAY = 48, 60

-- Colours come from the active colorscheme, resolved on first paint (after it loads).
-- rose-pine: fire runs through its palette overlay -> iris -> love -> rose -> gold,
-- letters are its text colour. Other themes: the same ramp built from highlight groups.
-- Cells store palette indices: 1..15 fire heat, 16 letters.
local function rgb(c)
  if type(c) == "table" then return c end -- already converted (hl() fallback path)
  if type(c) == "string" then
    return { tonumber(c:sub(2, 3), 16), tonumber(c:sub(4, 5), 16), tonumber(c:sub(6, 7), 16) }
  end
  return c and { math.floor(c / 65536), math.floor(c / 256) % 256, c % 256 }
end
local function hl(name, attr) return rgb(vim.api.nvim_get_hl(0, { name = name, link = false })[attr]) end
local function mix(a, b, t) return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t } end
local function hex(c) return string.format("#%02x%02x%02x", c[1] + 0.5, c[2] + 0.5, c[3] + 0.5) end
local function theme_colors()
  local ok, rp = pcall(require, "rose-pine.palette")
  if ok and (vim.g.colors_name or ""):find "rose%-pine" then
    return { rp.overlay, rp.iris, rp.love, rp.rose, rp.gold }, rp.text
  end
  local fallback = { 255, 255, 255 }
  return {
    hl("Normal", "bg") or { 0, 0, 0 },
    hl("DiagnosticHint", "fg") or fallback,
    hl("DiagnosticError", "fg") or fallback,
    hl("DiagnosticWarn", "fg") or fallback,
  },
    hl("Normal", "fg") or fallback
end
local function theme_palette()
  local stops, letters = theme_colors()
  for i, c in ipairs(stops) do
    stops[i] = rgb(c)
  end
  local p = {}
  for i = 1, 15 do -- spread heat 1..15 evenly across the colour stops
    local t = (i - 1) / 14 * (#stops - 1)
    local k = math.min(#stops - 2, math.floor(t))
    p[i] = hex(mix(stops[k + 1], stops[k + 2], t - k))
  end
  p[16] = hex(rgb(letters))
  return p
end

local GLYPHS =
  { "░", "░", "░", "░", "▒", "▒", "▒", "▒", "▓", "▓", "▓", "▓", "▓", "▓", "▓" } -- by heat

-- word bitmap: letters joined by two blank font columns
local text, H = {}, #FONT.N
for r = 1, H do
  local parts = {}
  for ch in WORD:gmatch "." do
    parts[#parts + 1] = FONT[ch][r]
  end
  text[r] = table.concat(parts, "..")
end
local cols = #text[1] * 2 + MARGIN * 2
local rows = FLAME_ROWS + H + 2 -- + 2 burning rows under the word (simulated, not drawn)
local DRAWN = FLAME_ROWS + H -- the picture ends at the bottom of the letters

local mask = {}
for y = 1, rows do
  mask[y] = {}
  local line = text[y - FLAME_ROWS]
  for x = 1, cols do
    local tx = math.floor((x - MARGIN - 1) / 2) + 1
    mask[y][x] = line ~= nil and x > MARGIN and line:sub(tx, tx) == "#"
  end
end
local function outline(y, x) -- dark cell right next to a letter, keeps the word readable
  return not mask[y][x] and (mask[y][x - 1] or mask[y][x + 1]) or false
end

local rng = common.lcg(1337)
local heat, floor = {}, {}
for x = 1, cols do
  local d = math.abs(x - (cols + 1) / 2) / (cols / 2) -- 0 centre .. 1 edge
  floor[x] = 15 - math.floor(EDGE_DROP * d * d + 0.5)
end
for y = 1, rows do
  heat[y] = {}
  for x = 1, cols do
    heat[y][x] = 0
  end
end

-- classic DOOM fire: burning floor, heat rises with sideways jitter and random cooling
local function step()
  for x = 1, cols do
    heat[rows][x] = floor[x] - (rng() < 0.3 and 1 or 0)
  end
  for y = 1, rows - 1 do
    for x = 1, cols do
      local sx = math.min(cols, math.max(1, x + math.floor(rng() * 3) - 1))
      heat[y][x] = math.max(0, heat[y + 1][sx] - (rng() < COOLING and 1 or 0))
    end
  end
end

local M, indexed = { cols = cols, rows = DRAWN, delays = {}, frames = {} }, {}
for _ = 1, rows * 2 do
  step()
end -- warm up so frame 1 is already burning
for f = 1, FRAMES do
  step()
  local cells = {}
  for y = 1, DRAWN do
    cells[y] = {}
    for x = 1, cols do
      local h = heat[y][x]
      if mask[y][x] then
        cells[y][x] = { "█", 16 }
      elseif h == 0 or outline(y, x) then
        cells[y][x] = { " " }
      else
        cells[y][x] = { GLYPHS[h], math.min(h, FIRE_MAX) }
      end
    end
  end
  local frame = common.to_frame(cells) -- colour runs hold palette indices for now
  M.frames[f], indexed[f], M.delays[f] = frame.lines, frame.colors, DELAY
end

-- milli reads data.colors while painting, so resolving here picks up the loaded theme
return setmetatable(M, {
  __index = function(t, k)
    if k ~= "colors" then return nil end
    local p, colors = theme_palette(), {}
    for f, frame in ipairs(indexed) do
      colors[f] = {}
      for r, runs in ipairs(frame) do
        colors[f][r] = {}
        for i, run in ipairs(runs) do
          colors[f][r][i] = { run[1], run[2], p[run[3]], run[4] }
        end
      end
    end
    rawset(t, "colors", colors)
    return colors
  end,
})
