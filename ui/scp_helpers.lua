local ffi = require("ffi")
local C = ffi.C

ffi.cdef [[
	typedef uint64_t UniverseID;

	typedef struct {
		const char* id;
		const char* name;
		const char* shortname;
		const char* description;
		const char* icon;
	} RaceInfo;

	uint32_t GetAllFactions(const char** result, uint32_t resultlen, bool includehidden);
	uint32_t GetAllRaces(RaceInfo* result, uint32_t resultlen);
	uint32_t GetNumAllFactions(bool includehidden);
	uint32_t GetNumAllRaces(void);
	uint32_t GetNumWares(const char* tags, bool research, const char* licenceownerid, const char* exclusiontags);
	uint32_t GetWares(const char** result, uint32_t resultlen, const char* tags, bool research, const char* licenceownerid, const char* exclusiontags);
	bool HasResearched(const char* wareid);
]]

local scp = {}

local _playerId  = nil
local _configId  = nil
local debugLevel = "none"   -- "none" | "debug" | "trace"

--- Called by safe_cheat_panel during init to provide the player ID and config key.
function scp.init(playerId, configId)
  _playerId = playerId
  _configId = configId
  -- Sync debug level from persisted config (handles Lua env reloads).
  local cfg = GetNPCBlackboard(_playerId, _configId)
  if cfg and cfg.debugMode then
    debugLevel = cfg.debugMode
    scp.debug("Initialized debug level from config: " .. debugLevel)
  end
end

function scp.getConfig()
  if _playerId == nil then return nil end
  return GetNPCBlackboard(_playerId, _configId)
end

function scp.isExtendedMode()
  if _playerId == nil then return false end
  local cfg = GetNPCBlackboard(_playerId, _configId)
  return cfg ~= nil and cfg.mode == "extended"
end

function scp.isDeveloperMode()
  if _playerId == nil then return false end
  local cfg = GetNPCBlackboard(_playerId, _configId)
  return cfg ~= nil and cfg.mode == "developer"
end

function scp.info(msg)
  UIInfo("SafeCheatPanel: " .. msg)
end

function scp.warning(msg)
  UIWarning("SafeCheatPanel: " .. msg)
end

function scp.debug(msg)
  if debugLevel ~= "none" then
    UIDebug("SafeCheatPanel: " .. msg)
  end
end

function scp.trace(msg)
  if debugLevel == "trace" then
    UITrace("SafeCheatPanel: " .. msg)
  end
end

local interactMenu = Helper.getMenu("InteractMenu")

local config = {
  consumableDefinitions = {
    { id = "satellite",     type = "civilian" },
    { id = "navbeacon",     type = "civilian" },
    { id = "resourceprobe", type = "civilian" },
    { id = "lasertower",    type = "military" },
    { id = "mine",          type = "military" },
  }
}

function scp.getAllFactions(blacklisted)
  local playerFaction = {}
  local factions = {}
  local n = C.GetNumAllFactions(false)
  local buf = ffi.new("const char*[?]", n)
  n = C.GetAllFactions(buf, n, false)
  for i = 0, n - 1 do
    local id = ffi.string(buf[i])
    local name, primaryRace, icon = GetFactionData(id, "name", "primaryrace", "icon")
    if id == "player" then
      playerFaction[#playerFaction + 1] = { id = id, ownerrace = primaryRace, name = name, text = string.format("\027[%s] %s", icon, name), active = true, icon = "", displayremoveoption = false }
    else
      if not blacklisted or not blacklisted[id] then
        factions[#factions + 1] = { id = id, ownerrace = primaryRace, name = name, text = string.format("\027[%s] %s", icon, name), active = true, icon = "", displayremoveoption = false }
      end
    end
  end
  table.sort(factions, Helper.sortName)
  table.insert(factions, 1, playerFaction[1])
  return factions
end

function scp.getAllRaces()
  local races = {}
  if scp.isExtendedMode() then
    local n = C.GetNumAllRaces()
    local buf = ffi.new("RaceInfo[?]", n)
    n = C.GetAllRaces(buf, n)
    for i = 0, n - 1 do
      local name = ffi.string(buf[i].name)
      local icon = ffi.string(buf[i].icon)
      races[#races + 1] = { id = ffi.string(buf[i].id), name = name, text = name, active = true, icon = icon, displayremoveoption = false }
    end
    table.sort(races, Helper.sortName)
  else
    local libRaces = GetLibrary("races")
    table.sort(libRaces, Helper.sortName)
    for i = 1, #libRaces do
      races[#races + 1] = { id = libRaces[i].id, name = libRaces[i].name, text = libRaces[i].name, active = true, icon = libRaces[i].icon, displayremoveoption = false }
    end
  end
  for i = 1, #races do
    local race = races[i]
    race.text = string.format("\027[%s] %s", race.icon, race.text)
    race.icon = ""
  end
  return races
end

function scp.getAllResearch()
  local isAllUnlocked = true
  local numResearch = C.GetNumWares("", true, "", "hidden")
  local buf = ffi.new("const char*[?]", numResearch)
  local researchItems = {}
  numResearch = C.GetWares(buf, numResearch, "", true, "", "hidden")
  for i = 0, numResearch - 1 do
    local ware = ffi.string(buf[i])
    local name, description, sortOrder, precursors = GetWareData(ware, "name", "description", "sortorder", "researchprecursors")
    local completed = C.HasResearched(ware)
    if not completed then
      isAllUnlocked = false
    end
    researchItems[#researchItems + 1] = { id = ware, name = name, description = description, sortOrder = sortOrder, precursors = precursors, completed = completed }
  end
  return scp.orderResearchTree(researchItems), isAllUnlocked
end

function scp.isAllResearchUnlocked(researchWares)
  for i = 1, #researchWares do
    if not C.HasResearched(researchWares[i]) then
      return false
    end
  end

  return true
end

function scp.getConsumables(consumableType)
  local result = {}
  for _, consumableDef in ipairs(config.consumableDefinitions) do
    if consumableDef.type == consumableType then
      local n = C.GetNumWares(consumableDef.id, false, "", "deprecated")
      if n > 0 then
        local buf = ffi.new("const char*[?]", n)
        n = C.GetWares(buf, n, consumableDef.id, false, "", "deprecated")
        for i = 0, n - 1 do
          local ware = ffi.string(buf[i])
          local name, macro = GetWareData(ware, "name", "component")
          if macro and macro ~= "" then
            table.insert(result, {
              id = macro,
              text = name,
              active = true,
              icon = "",
              displayremoveoption = false
            })
          end
        end
      end
    end
  end
  table.sort(result, scp.sortText)
  return result
end

function scp.sortText(a, b)
  return a.text < b.text
end

function scp.sortResearch(a, b)
  if a.sortOrder ~= b.sortOrder then
    return a.sortOrder < b.sortOrder
  end
  return a.name < b.name
end

-- Each item is listed under one precursor (its deepest listed one) with its whole subtree; sets depth and precursorNames.
function scp.orderResearchTree(items)
  local itemById = {}
  for i = 1, #items do
    local item = items[i]
    itemById[item.id] = item
    item.children = {}
    item.precursorNames = {}
    for j = 1, #item.precursors do
      item.precursorNames[j] = GetWareData(item.precursors[j], "name") or item.precursors[j]
    end
  end

  local chainDepth = {}
  local function getChainDepth(item, visiting)
    if chainDepth[item.id] then
      return chainDepth[item.id]
    end
    visiting = visiting or {}
    if visiting[item.id] then
      return 0
    end
    visiting[item.id] = true
    local depth = 0
    for j = 1, #item.precursors do
      local precursor = itemById[item.precursors[j]]
      if precursor then
        depth = math.max(depth, getChainDepth(precursor, visiting) + 1)
      end
    end
    chainDepth[item.id] = depth
    return depth
  end

  local roots = {}
  for i = 1, #items do
    local item = items[i]
    local parent = nil
    for j = 1, #item.precursors do
      local precursor = itemById[item.precursors[j]]
      if precursor and precursor ~= item then
        local depth, parentDepth = getChainDepth(precursor), parent and getChainDepth(parent)
        if parent == nil or depth > parentDepth or (depth == parentDepth and scp.sortResearch(parent, precursor)) then
          parent = precursor
        end
      end
    end
    if parent then
      parent.children[#parent.children + 1] = item
    else
      roots[#roots + 1] = item
    end
  end

  local ordered, placed = {}, {}
  local function place(item, depth)
    if placed[item] then
      return
    end
    placed[item] = true
    item.depth = depth
    ordered[#ordered + 1] = item
    table.sort(item.children, scp.sortResearch)
    for j = 1, #item.children do
      place(item.children[j], depth + 1)
    end
  end

  table.sort(roots, scp.sortResearch)
  for i = 1, #roots do
    place(roots[i], 0)
  end
  -- Items caught in a precursor cycle have no root above them.
  local leftovers = {}
  for i = 1, #items do
    if not placed[items[i]] then
      leftovers[#leftovers + 1] = items[i]
    end
  end
  table.sort(leftovers, scp.sortResearch)
  for i = 1, #leftovers do
    place(leftovers[i], 0)
  end
  return ordered
end

-- Closes the interact menu, or tears its frame down by hand when it is already gone; closeMap closes the map too.
function scp.interactMenuFinishAction(closeMap)
  if interactMenu.shown then
    interactMenu.onCloseElement("close")
  else
    Helper.resetUpdateHandler()
    local _config = interactMenu.uix_getConfig()
    Helper.clearFrame(interactMenu, _config.layer)
    Helper.returnFromInteractMenu(interactMenu.currentOverTable, closeMap and "close" or "refresh")
    interactMenu.cleanup()
  end
end

function scp.setDebug()
  scp.debug("Updating debug level. Current level: " .. debugLevel)
  if _playerId == nil then return false end
  local cfg = GetNPCBlackboard(_playerId, _configId)
  scp.trace("Fetched value from blackboard: " .. (cfg and tostring(cfg.debugMode) or "nil"))
  if cfg ~= nil and cfg.debugMode then
    debugLevel = cfg.debugMode or "none"
    scp.debug("Updated debug level to: " .. debugLevel)
  end
end

Register_Require_Response("extensions.safe_cheat_panel.ui.scp_helpers", scp)
return scp
