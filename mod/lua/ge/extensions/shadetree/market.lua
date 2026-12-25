local M = {}

local SELLERS = {"Dale in Tulsa", "Earl out by Bakersfield", "Ronnie, Macon GA", "Darlene in Joplin",
  "Hank near Amarillo", "Bev in Muncie", "Curtis, Shreveport", "Wade in Fresno", "Lyle outside Billings",
  "Junior in Dothan", "Marty from Toledo", "Rita in Pueblo", "Gus in Lufkin", "Shirley, Terre Haute"}
local SOURCES = {"'78 C10", "'84 Monte Carlo", "'72 Nova", "'81 Suburban", "'86 Camaro", "'77 Caprice",
  "'89 Silverado", "bracket car", "ski boat", "farm truck", "'74 Impala", "wrecked Blazer"}
local TERMS = {"Cash only, no trades.", "Can load with the tractor.", "On a pallet, bring help.",
  "Firm, been listed a while.", "Make an offer before Sunday.", "Comes with the flexplate."}
local FAULTS = {"rings", "bearing", "gasket", "cam", "plug", "spring", "pump"}
local CLUES = {
  rings = {"Uses a little oil between changes, nothing crazy.", "Puff of blue on cold start, clears up warm.",
    "Smokes on decel and the SIDE tailpipe is sooty."},
  bearing = {"Faint knock at hot idle, gone off idle.", "Oil pressure sags some once it's warm.",
    "Deep knock under load, some glitter in the last oil change."},
  gasket = {"Coolant goes down slow, can't find a leak.", "Sweet smell after a long drive.",
    "Milky under the cap, SIDE plugs look steam cleaned."},
  cam = {"Idle got a little lopey last year.", "Feels flat above 3500.",
    "Ticks on the SIDE, lifter noise that never pumps up."},
  plug = {"Small miss at idle, could be the wires.", "Stumbles under load, new cap didn't fix it.",
    "One plug on the SIDE comes out oil-fouled every time."},
  spring = {"Little chatter up high, quiet around town.", "Breaks up over 4500 rpm.",
    "Something floats on the SIDE bank, never had the heads off."},
  pump = {"Oil light flickers at hot idle sometimes.", "Pressure is lazy on cold start.",
    "Gauge falls near zero at hot idle, lifters clatter."},
  healthy = {"Ran fine when pulled, no smoke.", "Good oil pressure, quiet hot or cold.",
    "Have a compression sheet, numbers look even."},
}
local WEAR = {"Clean valve covers, recently freshened.", "Honest driver miles, normal seepage.",
  "Tired and oily, priced as a core."}

local function clamp(v, lo, hi)
  if v < lo then return lo elseif v > hi then return hi end
  return v
end

local function rng(seed, index)
  local p = 2147483647
  local s = (math.floor(tonumber(seed) or 0) % p) * 48271 % p
  s = (s + (math.floor(tonumber(index) or 0) % p) * 69621 + 12345) % p
  if s == 0 then s = 1 end
  local function r(a, b)
    s = s * 16807 % p
    local u = s / p
    if a then return a + math.floor(u * (b - a + 1)) end
    return u
  end
  for _ = 1, 4 do r() end
  return r
end

function M.offer(style, wear, healthy)
  local base = (style == 5 or style == 383) and 3650 or 2200
  local f = 1 - clamp(tonumber(wear) or 0, 0, 75) * 0.0095
  local v = base * f * f * (healthy and 1 or 0.42)
  return math.floor(v / 5 + 0.5) * 5
end

function M.list(seed, index)
  local r = rng(seed, index)
  local pick = function(t) return t[r(1, #t)] end
  local style = r() < 0.62 and 4 or 5
  local miles = r(28, 205) * 1000 + r(0, 999)
  if style == 5 then miles = math.floor(miles * 0.45) end
  local wear = clamp(math.floor(miles / 2900) + r(-8, 10) + (style == 5 and 14 or 0), 0, 75)
  local fault = "healthy"
  if r() > 0.38 - wear * 0.004 then fault = FAULTS[r(1, #FAULTS)] end
  local sev = fault == "healthy" and 0 or clamp(math.floor(wear * 0.7) + r(4, 45), 1, 100)
  local cyl = r(1, 8)
  -- Engine service numbers each bank front-to-back, 1-4 then 5-8.
  local side = cyl <= 4 and "driver" or "passenger"
  local c = CLUES[fault]
  local clue = fault == "healthy" and c[r(1, 3)] or c[sev < 35 and 1 or sev < 65 and 2 or 3]
  clue = (clue:gsub("SIDE", side))
  local ask = M.offer(style, wear, true) * (0.68 + r() * 0.24) - sev * 3 + r(-40, 40)
  local price = clamp(math.floor(ask / 5 + 0.5) * 5, 280, 2350)
  local wt = WEAR[wear < 20 and 1 or wear < 45 and 2 or 3]
  local disp = style == 5 and "383 stroker" or "353"
  return {
    seller = pick(SELLERS),
    title = disp .. " V8 out of a " .. pick(SOURCES),
    ad = string.format("%s %s %s Listing %d.", wt, clue, pick(TERMS), math.floor(tonumber(index) or 0)),
    miles = miles,
    price = price,
    style = style,
    wear = wear,
    fault = fault,
    cylinder = cyl,
    severity = sev,
  }
end

return M
