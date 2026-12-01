local ffi = require("ffi")
local C = ffi.C

-- Signatures as vanilla declares them in ego_detailmonitor/menu_mapeditor.lua:79,85.
ffi.cdef [[
    uint32_t GetMacrosStartingWith(const char** result, uint32_t resultlen, const char* partialmacroname);
    uint32_t GetNumMacrosStartingWith(const char* partialmacroname);
]]

-- Pre-built installations: station macros flagged isfixedstation. They carry no construction plan,
-- so they spawn from the macro alone.
local scpInstallations = {}

-- The engine answers 0 to an empty prefix, so the sweep goes character by character.
local PREFIX_CHARS = "abcdefghijklmnopqrstuvwxyz0123456789_"

-- Families with no stationtypes macro. Skipped unread: reading a macro the first time is the cost.
local SKIP_PREFIXES = {
  "cluster", "sector", "zone", "region", "test", "tzonecluster_", "tcluster_", "highway", "superhighway",
  "planet_", "env_",
  "engine_", "thruster_", "shield_", "weapon_", "turret_", "bullet_", "missile_",
  "ship_", "prop_", "props_", "ware_", "shw_", "effect_", "scs_",
  "storage_", "prod_", "struct_", "dockarea_", "buildmodule_", "pier_", "hab_", "defence_",
  "character_", "room_", "interiors_", "cockpit_", "bridge_", "dockingbay_", "cargobay_", "shipstorage_",
  "muzzle_", "impact_", "explosion_", "dmgfx_", "fog_", "scfx_", "fx_", "cutscenecore_", "startmenu_",
}

local function isSkippedFamily(macro)
  for i = 1, #SKIP_PREFIXES do
    local prefix = SKIP_PREFIXES[i]
    if macro:sub(1, #prefix) == prefix then return true end
  end
  return false
end

---@type table? dropdown rows, sorted by label
local entries = nil

---Macro names for one prefix. Returns nil when the engine refuses the prefix outright.
local function macrosFor(prefix)
  local n = tonumber(C.GetNumMacrosStartingWith(prefix))
  if n == nil or n <= 0 then return nil end
  local buf = ffi.new("const char*[?]", n)
  n = tonumber(C.GetMacrosStartingWith(buf, n, prefix))
  local out = {}
  for i = 0, n - 1 do out[#out + 1] = ffi.string(buf[i]) end
  return out
end

---Display name, or nil when there is none: the engine then returns the macro id, not an empty string.
local function macroName(macro)
  local name = GetMacroData(macro, "name")
  if name == nil or name == "" then return nil end
  if name == macro or macro == name .. "_macro" then return nil end
  return name
end

---Label carrying the id, so macros sharing a name stay distinguishable.
function scpInstallations.formatLabel(name, macro)
  return name .. " [" .. macro .. "]"
end

---Is this macro a pre-built installation rather than a plan-built base?
function scpInstallations.isInstallation(macro)
  if macro == nil or macro == "" then return false end
  return GetMacroData(macro, "isfixedstation") == true
end

-- No list of installations in the code: the library, isfixedstation and a display name decide, the
-- last of which drops unnamed scenario-map placements.
local function sweep(scp, how)
  local rows, swept, skipped, ignored = {}, 0, 0, 0
  for i = 1, #PREFIX_CHARS do
    for _, macro in ipairs(macrosFor(PREFIX_CHARS:sub(i, i)) or {}) do
      swept = swept + 1
      if isSkippedFamily(macro) then
        ignored = ignored + 1
      else
        local library, isFixed = GetMacroData(macro, "infolibrary", "isfixedstation")
        if library == "stationtypes" and isFixed == true then
          local name = macroName(macro)
          if name == nil then
            skipped = skipped + 1
          else
            -- text is the label; name is what the spawned station is called, so the id never reaches it.
            rows[#rows + 1] = {
              id = macro, name = name, text = scpInstallations.formatLabel(name, macro),
              active = true, icon = "", displayremoveoption = false,
            }
          end
        end
      end
    end
  end
  table.sort(rows, function(a, b) return a.text < b.text end)
  entries = rows

  if scp then
    scp.debug(string.format(
      "Installations: %d named of %d fixed stations; swept %d macros, %d skipped by family (%s)",
      #entries, #entries + skipped, swept, ignored, how))
    for _, entry in ipairs(entries) do
      scp.trace("Installations: " .. entry.id .. " = " .. entry.text)
    end
  end
end

---Sweeps on the first update, still inside the load: macros first read inside the load's Lua init
---leave the game slow for the whole process.
function scpInstallations.start(scp)
  Helper.addDelayedOneTimeCallbackOnUpdate(function()
    if entries == nil then sweep(scp, "at load") end
  end, false, getElapsedTime())
end

---Dropdown rows for every pre-built installation; sweeps at once when that has not run yet.
---@return table
function scpInstallations.getAll(scp)
  if entries == nil then sweep(scp, "on demand") end
  return entries or {}
end

---Label for a macro that is not in the swept list, for an installation loaded into edit mode.
function scpInstallations.getLabel(macro)
  local name = macroName(macro)
  return name and scpInstallations.formatLabel(name, macro) or macro
end

Register_Require_Response("extensions.safe_cheat_panel.ui.scp_installations", scpInstallations)
return scpInstallations
