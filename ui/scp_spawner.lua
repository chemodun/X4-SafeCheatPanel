local ffi = require("ffi")
local C = ffi.C

ffi.cdef [[
	typedef uint64_t UniverseID;

	typedef struct {
		const char* id;
		const char* name;
		int32_t state;
		const char* requiredversion;
		const char* installedversion;
	} InvalidPatchInfo;

	typedef struct {
		const char* id;
		const char* name;
		const char* iconid;
		bool deleteable;
	} UILoadoutInfo;

	typedef struct {
		const char* name;
		const char* id;
		const char* source;
		bool deleteable;
	} UIConstructionPlan;

	typedef struct {
		const char* ammomacroname;
		const char* weaponmode;
	} UILoadoutWeaponSetting;

	typedef struct {
		const char* macro;
		uint32_t amount;
		bool optional;
	} UILoadoutAmmoData;

	typedef struct {
		const char* roleid;
		uint32_t count;
		bool optional;
	} UILoadoutCrewData;

	typedef struct {
		const char* macro;
		const char* path;
		const char* group;
		uint32_t count;
		bool optional;
		UILoadoutWeaponSetting weaponsetting;
	} UILoadoutGroupData2;

	typedef struct {
		const char* macro;
		const char* upgradetypename;
		size_t slot;
		bool optional;
		UILoadoutWeaponSetting weaponsetting;
	} UILoadoutMacroData2;

	typedef struct {
		const char* ware;
	} UILoadoutSoftwareData;

	typedef struct {
		const char* macro;
		bool optional;
	} UILoadoutVirtualMacroData;

	typedef struct {
		uint32_t numweapons;
		uint32_t numturrets;
		uint32_t numshields;
		uint32_t numengines;
		uint32_t numturretgroups;
		uint32_t numshieldgroups;
		uint32_t numammo;
		uint32_t numunits;
		uint32_t numsoftware;
		uint32_t numcrew;
	} UILoadoutCounts2;

	typedef struct {
		UILoadoutMacroData2* weapons;
		uint32_t numweapons;
		UILoadoutMacroData2* turrets;
		uint32_t numturrets;
		UILoadoutMacroData2* shields;
		uint32_t numshields;
		UILoadoutMacroData2* engines;
		uint32_t numengines;
		UILoadoutGroupData2* turretgroups;
		uint32_t numturretgroups;
		UILoadoutGroupData2* shieldgroups;
		uint32_t numshieldgroups;
		UILoadoutAmmoData* ammo;
		uint32_t numammo;
		UILoadoutAmmoData* units;
		uint32_t numunits;
		UILoadoutSoftwareData* software;
		uint32_t numsoftware;
		UILoadoutVirtualMacroData thruster;
		uint32_t numcrew;
		UILoadoutCrewData* crew;
		bool hascrewexperience;
	} UILoadout2;

	uint32_t GetNumWares(const char* tags, bool research, const char* licenceownerid, const char* exclusiontags);
	uint32_t GetWares(const char** result, uint32_t resultlen, const char* tags, bool research, const char* licenceownerid, const char* exclusiontags);
	uint32_t GetNumLoadoutsInfo(UniverseID componentid, const char* macroname);
	uint32_t GetLoadoutsInfo(UILoadoutInfo* result, uint32_t resultlen, UniverseID componentid, const char* macroname);
	bool IsLoadoutValid(UniverseID defensibleid, const char* macroname, const char* loadoutid, uint32_t* numinvalidpatches);
	uint32_t GetLoadoutInvalidPatches(InvalidPatchInfo* result, uint32_t resultlen, UniverseID defensibleid, const char* macroname, const char* loadoutid);
	bool IsLoadoutCompatible(const char* macroname, const char* loadoutid);
	bool HasDefaultLoadout2(const char* macroname, bool allowloadoutoverride);
	void GetLoadout2(UILoadout2* result, UniverseID defensibleid, const char* macroname, const char* loadoutid);
	uint32_t GetLoadoutCounts2(UILoadoutCounts2* result, UniverseID defensibleid, const char* macroname, const char* loadoutid);
	uint32_t GetNumConstructionPlans(void);
	uint32_t GetConstructionPlans(UIConstructionPlan* result, uint32_t resultlen);
	bool IsConstructionPlanValid(const char* constructionplanid, uint32_t* numinvalidpatches);
	bool IsComponentClass(UniverseID componentid, const char* classname);
	const char* GetPlayerName(void);

	typedef struct {
		float x;
		float y;
		float z;
		float yaw;
		float pitch;
		float roll;
	} UIPosRot;

	UniverseID SpawnObjectAtPos2(const char* macroname, UniverseID sectorid, UIPosRot offset, const char* factionid);
	void SetObjectForcedRadarVisible(UniverseID objectid, bool visible);
	UniverseID GetPlayerShipID(void);
	bool TeleportPlayerTo(UniverseID controllableid, bool allowcontrolling, bool instant, bool force);
]]

local scpHelpers    = require("extensions.safe_cheat_panel.ui.scp_helpers")
local scpEquipment  = require("extensions.safe_cheat_panel.ui.scp_equipment")
local scpCrew       = require("extensions.safe_cheat_panel.ui.scp_crew")
local scpIdentify   = require("extensions.safe_cheat_panel.ui.scp_identify")
local scpCrewSize   = require("extensions.safe_cheat_panel.ui.scp_crewsize")
local scpWorkforce  = require("extensions.safe_cheat_panel.ui.scp_workforce")
local scpInstallations = require("extensions.safe_cheat_panel.ui.scp_installations")
local scpCargo      = require("extensions.safe_cheat_panel.ui.scp_cargo")
local scpJobs       = require("extensions.safe_cheat_panel.ui.scp_jobs")

local menu         = Helper.getMenu("MapMenu")
local interactMenu = Helper.getMenu("InteractMenu")

-- *** State ***

local state = {
  factions          = {},
  races             = {},
  ships             = {},
  constructionPlans = {},
  playerPlans       = {},
  mode = {
    id   = "spawnModeShip",
    name = ReadText(1972092427, 7003),
  },
  ships_sel = {
    rows           = 1,
    numPerRow      = 1,
    id             = nil,
    name           = nil,
    owner          = nil,
    ownerId        = nil,
    ownerRace      = nil,
    loadoutFaction = nil,
    assignPurpose  = false,
    -- A default order id, or a game job's option id (scpJobs.jobIdOf).
    purpose        = nil,
    jobBelowQuota  = false,
    jobWing        = false,
    jobWare        = nil,
    jobStation     = nil,
    jobSector      = nil,
  },
  station = {
    first            = true,
    name             = nil,
    plan = nil,
    planType         = "inGame",
    owner            = nil,
    ownerId          = nil,
    addManager       = false,
    addTrader        = false,
    loadout          = "high",
  },
  object = {
    consumableType = "civilian",
    macro          = nil,
    name           = nil,
    ownerId        = "player",
    rows           = 1,
    numPerRow      = 1,
    spacing        = 500,
    layers         = 1,
    height         = 0,
  },
  -- Existing object pulled in through the "Edit Ship"/"Edit Station" interact action. While
  -- `object` is set the tab renders in edit mode and every spawn action is withheld.
  target = {
    object     = nil,
    isStation  = false,
    macro      = nil,
    loadout    = nil, -- identified loadout id, nil when nothing matched
    newLoadout = nil, -- dropdown selection; re-equips only while it differs from `loadout`
    plan       = nil,
    planType   = nil,
    race       = nil, -- crew race id from MD, "scpMixed", or nil until the answer arrives
    addManager = false,
    addTrader  = false,
    -- Another faction's ship: its owner, current game job ({ id, name } or nil) and the job to move it to.
    owner         = nil,
    job           = nil,
    jobAssign     = false,
    jobPick       = nil,
    jobBelowQuota = false,
    jobWing       = false,
    jobWare       = nil,
    jobStation    = nil,
  },
  crew = scpCrew.newState(),
  crewSize = scpCrewSize.newState(),
  workforce = scpWorkforce.newState(),
  -- Spawn cargo; an edited ship keeps its own in state.target.cargo.
  cargo = scpCargo.newState(),
}

-- *** Config (static tables referenced in UI) ***

local spawnModes = {
  { id = "spawnModeShip",    text = ReadText(1001, 6),  active = true, icon = "", displayremoveoption = false },
  { id = "spawnModeStation", text = ReadText(1001, 3),  active = true, icon = "", displayremoveoption = false },
  { id = "spawnModeObject",  text = ReadText(1001, 93), active = true, icon = "", displayremoveoption = false },
}

-- "installation" selects a station macro instead of a plan.
local stationPlanTypes = {
  { id = "inGame",       text = ReadText(1972092427, 7102), active = true, icon = "", displayremoveoption = false },
  { id = "player",       text = ReadText(1972092427, 7103), active = true, icon = "", displayremoveoption = false },
  { id = "installation", text = ReadText(1972092427, 7106), active = true, icon = "", displayremoveoption = false },
}

-- The station editor's module presets (menu_station_configuration.lua getPresetLoadouts).
local stationLoadoutPresets = {
  { id = "empty",  text = ReadText(1001, 7990), level = 0,   active = true, icon = "", displayremoveoption = false },
  { id = "low",    text = ReadText(1001, 7910), level = 0.1, active = true, icon = "", displayremoveoption = false },
  { id = "medium", text = ReadText(1001, 7911), level = 0.5, active = true, icon = "", displayremoveoption = false },
  { id = "high",   text = ReadText(1001, 7912), level = 1.0, active = true, icon = "", displayremoveoption = false },
}

local function stationLoadoutLevel(id)
  for _, preset in ipairs(stationLoadoutPresets) do
    if preset.id == id then return preset.level end
  end
  return nil
end

-- Pre-built installations are an Extended-mode feature; the other two types are always offered.
local function getStationPlanTypes()
  if scpHelpers.isExtendedMode() then return stationPlanTypes end
  local types = {}
  for _, entry in ipairs(stationPlanTypes) do
    if entry.id ~= "installation" then types[#types + 1] = entry end
  end
  return types
end

-- Stands in for spawnModes while a target is loaded: one inactive entry naming the mode.
local editModes = {
  { id = "editMode", text = ReadText(1972092427, 7401), active = false, icon = "", displayremoveoption = false },
}

-- Job (default AI order) offered per ship. "fight" is gated the same way vanilla jobs.xml
-- allocates it (combat-purpose slots only), not by Patrol's own <requires> (which only excludes
-- lasertowers/spacesuits); the rest mirror each order's own <requires> in aiscripts
-- (order.trade.routine / order.mining.routine / order.salvage.routine / order.build.find.task).
-- Text reused from the vanilla Orders page (1041) so labels match the in-game order names.
local shipPurposeOrders = {
  { id = "trade",   orderId = "TradeRoutine",   nameRef = { 1041, 161 } },
  { id = "mine",    orderId = "MiningRoutine",  nameRef = { 1041, 341 } },
  { id = "salvage", orderId = "SalvageRoutine", nameRef = { 1041, 821 } },
  { id = "build",   orderId = "FindBuildTasks", nameRef = { 1041, 491 } },
  { id = "fight",   orderId = "Patrol",         nameRef = { 1041, 391 } },
}

-- *** Data helpers ***

local function sortText(a, b)
  return a.text < b.text
end

---The factions holding the ship's blueprint: short names for the label, full names for the mouseover.
local function shipProducers(owners, factionCache)
  local short, full = {}, {}
  for _, faction in ipairs(owners or {}) do
    if faction ~= "ownerless" then
      local data = factionCache[faction]
      if data == nil then
        local shortName, name = GetFactionData(faction, "shortname", "name")
        data = { short = (shortName ~= nil and shortName ~= "") and shortName or faction, name = name or faction }
        factionCache[faction] = data
      end
      short[#short + 1] = data.short
      full[#full + 1] = data.name
    end
  end
  table.sort(short)
  table.sort(full)
  return table.concat(short, ", "), table.concat(full, "\n")
end

-- Extended mode lists every ship ware, not only the ones the player could ever build, with its producers.
local function getAllShips()
  local ships = {}
  local extended = scpHelpers.isExtendedMode()
  local excludeTags = "noplayerblueprint noblueprint noplayerbuild deprecated missiononly"
  if extended then
    excludeTags = "deprecated"
  end
  local n = C.GetNumWares("ship", false, "", excludeTags)
  scpHelpers.debug("Num ships: " .. n)
  local buf = ffi.new("const char*[?]", n)
  n = C.GetWares(buf, n, "ship", false, "", excludeTags)
  scpHelpers.debug("Num ships after filtering: " .. n)
  for i = 0, n - 1 do
    local ware = ffi.string(buf[i])
    local name, macro, owners = GetWareData(ware, "name", "component", "blueprintsowners")
    local icon = GetMacroData(macro, "icon")
    ships[#ships + 1] = { id = macro, text = name, active = true, icon = icon, displayremoveoption = false, owners = owners }
  end
  table.sort(ships, sortText)
  local factionCache = {}
  for i = 1, #ships do
    local ship = ships[i]
    if ship ~= nil then
      local producers, producerNames = "", ""
      if extended then
        producers, producerNames = shipProducers(ship.owners, factionCache)
      end
      ship.text = string.format("\027[%s] %s", ship.icon, ship.text) .. (producers ~= "" and (" (" .. producers .. ")") or "")
      ship.mouseovertext = producerNames
      ship.icon = ""
      ship.owners = nil
    end
  end
  return ships
end

-- Faction whose equipment suits the ship: its blueprint owner, or the maker race when the
-- ware belongs to nobody.
local function getShipDefaultFaction(macro)
  if not macro then return nil end
  local wareId = GetMacroData(macro, "ware")
  local owners = GetWareData(wareId, "blueprintsowners")
  local owner
  if owners and #owners > 0 then
    owner = owners[1]
  end
  if owner == nil or owner == "ownerless" then
    owners = GetMacroData(macro, "makerraceid")
    if owners and #owners > 0 then
      owner = owners[1]
    end
  end
  return owner
end

-- Jobs applicable to this ship. Auxiliary ships (resupply/service) get none: their real default,
-- SupplyFleet, needs a pre-existing commander/fleet a freshly spawned standalone ship never has,
-- so offering it would just be a no-op. Otherwise: mine/build need the ship's own primarypurpose,
-- salvage needs a tug/compactor shiptype, trade is open to everything else EXCEPT miners (a
-- dedicated miner should not be defaulted to trading). Returns the filtered dropdown list plus
-- the ship's primarypurpose, so the caller can preselect the best match.
local function getShipPurposeOptions(macro)
  if macro == nil then return {}, nil end
  local primaryPurpose, shipType = GetMacroData(macro, "primarypurpose", "shiptype")
  local options = {}
  if primaryPurpose == "auxiliary" then
    return options, primaryPurpose
  end
  for _, entry in ipairs(shipPurposeOrders) do
    local applicable
    if entry.id == "trade" then
      applicable = shipType ~= "lasertower" and primaryPurpose ~= "mine"
    elseif entry.id == "mine" then
      applicable = primaryPurpose == "mine"
    elseif entry.id == "salvage" then
      applicable = shipType == "tug" or shipType == "compactor"
    elseif entry.id == "build" then
      applicable = primaryPurpose == "build"
    elseif entry.id == "fight" then
      applicable = primaryPurpose == "fight"
    end
    if applicable then
      options[#options + 1] = { id = entry.id, text = ReadText(entry.nameRef[1], entry.nameRef[2]), active = true, icon = "", displayremoveoption = false }
    end
  end
  return options, primaryPurpose
end

-- Preselects the option matching the ship's own primarypurpose; falls back to the first
-- (always-applicable) entry, which is "trade" for any normal ship.
local function pickDefaultShipPurpose(options, primaryPurpose)
  for _, option in ipairs(options) do
    if option.id == primaryPurpose then return option.id end
  end
  return options[1] and options[1].id or nil
end

local function getShipPurposeOrderId(purposeId)
  for _, entry in ipairs(shipPurposeOrders) do
    if entry.id == purposeId then return entry.orderId end
  end
  return nil
end

---The game's jobs the hull fits for a non-player owner, a separator, then the default orders;
---also the entry to preselect and whether any game job is listed.
local function getShipJobOptions(macro, ownerId)
  local orders, primaryPurpose = getShipPurposeOptions(macro)
  local options, defaultJob = {}, nil
  if macro ~= nil and ownerId ~= nil and ownerId ~= "player" then
    options, defaultJob = scpJobs.options(macro, ownerId, state.ships_sel.jobBelowQuota)
  end
  if #options == 0 then
    return orders, pickDefaultShipPurpose(orders, primaryPurpose), false
  end
  if #orders > 0 then
    options[#options + 1] = { id = "none", text = "--- " .. ReadText(1001, 8320) .. " ---", icon = "", displayremoveoption = false, active = false }
    for _, entry in ipairs(orders) do
      options[#options + 1] = entry
    end
  end
  return options, defaultJob, true
end

local function isOptionOffered(options, id)
  for _, entry in ipairs(options) do
    if entry.id == id and entry.active then return true end
  end
  return false
end

-- A hull whose equipment is not sold carries its own default loadout; vanilla then offers that
-- alone and no generated preset (menu_ship_configuration.lua).
local function hasDefaultLoadout(macro)
  return macro ~= nil and macro ~= "" and C.HasDefaultLoadout2(macro, true)
end

-- What the loadout dropdown starts on: the fullest entry the hull offers.
local function defaultLoadoutChoice(macro)
  if not hasDefaultLoadout(macro) then return "scpDefaultHigh" end
  return scpIdentify.defaultLoadoutFill(macro).full and "default" or "scpDefaultFull"
end

-- The macro's named loadouts, headed by its default loadout or by the three generated presets.
local function getShipLoadouts(macro)
  local loadouts = {}
  if macro == nil then return loadouts end

  local n = C.GetNumLoadoutsInfo(0, macro)
  local buf = ffi.new("UILoadoutInfo[?]", n)
  n = C.GetLoadoutsInfo(buf, n, 0, macro)
  for i = 0, n - 1 do
    local id = ffi.string(buf[i].id)
    local active = false
    local mouseOverText = ""
    local numInvalidPatches = ffi.new("uint32_t[?]", 1)
    if not C.IsLoadoutValid(0, macro, id, numInvalidPatches) then
      local numPatches = numInvalidPatches[0]
      local patchBuf = ffi.new("InvalidPatchInfo[?]", numPatches)
      numPatches = C.GetLoadoutInvalidPatches(patchBuf, numPatches, 0, macro, id)
      mouseOverText = ReadText(1001, 2685) .. ReadText(1001, 120)
      for j = 0, numPatches - 1 do
        if j > 3 then
          mouseOverText = mouseOverText .. "\n- ..."
          break
        end
        mouseOverText = mouseOverText .. "\n- " .. ffi.string(patchBuf[j].name) .. " (" .. ffi.string(patchBuf[j].id) .. " - " .. ffi.string(patchBuf[j].requiredversion) .. ")"
        if patchBuf[j].state == 2 then
          mouseOverText = mouseOverText .. " " .. ReadText(1001, 2686)
        elseif patchBuf[j].state == 3 then
          mouseOverText = mouseOverText .. " " .. ReadText(1001, 2687)
        elseif patchBuf[j].state == 4 then
          mouseOverText = mouseOverText .. " " .. string.format(ReadText(1001, 2688), ffi.string(patchBuf[j].installedversion))
        end
      end
    elseif not C.IsLoadoutCompatible(macro, id) then
      mouseOverText = ReadText(1026, 8024)
    else
      active = true
    end
    table.insert(loadouts, { id = id, text = ffi.string(buf[i].name), icon = ffi.string(buf[i].iconid), displayremoveoption = false, active = active, mouseovertext = mouseOverText })
  end
  table.sort(loadouts, sortText)
  local heading = 3
  if hasDefaultLoadout(macro) then
    -- Its equipment is default-loadout only: never in a faction pool, so no preset can fit it.
    table.insert(loadouts, 1, { id = "default", text = ReadText(1001, 3231), icon = "", displayremoveoption = false, active = true })
    heading = 1
    -- Most hull defaults leave slots free; this entry takes their equipment out to every slot.
    if not scpIdentify.defaultLoadoutFill(macro).full then
      table.insert(loadouts, 2, { id = "scpDefaultFull", text = ReadText(1001, 3231) .. " (" .. ReadText(1001, 19) .. ")", icon = "", displayremoveoption = false, active = true })
      heading = 2
    end
  else
    table.insert(loadouts, 1, { id = "scpDefaultLow",    text = ReadText(1001, 7910), icon = "", displayremoveoption = false, preset = 0.1, active = true })
    table.insert(loadouts, 2, { id = "scpDefaultMedium", text = ReadText(1001, 7911), icon = "", displayremoveoption = false, preset = 0.5, active = true })
    table.insert(loadouts, 3, { id = "scpDefaultHigh",   text = ReadText(1001, 7912), icon = "", displayremoveoption = false, preset = 1.0, active = true })
  end
  if #loadouts > heading then
    -- Inactive separator between the generated entries and the named loadouts.
    table.insert(loadouts, heading + 1, { id = "none", text = ReadText(1972092427, 7219), icon = "", displayremoveoption = false, active = false })
  end
  return loadouts
end

---Whether a loadout id is still on offer for a macro - named loadouts and the default/preset
---split are both per-hull, so a selection does not survive every ship change.
local function isLoadoutOffered(macro, loadoutId)
  if loadoutId == nil then return false end
  for _, option in ipairs(getShipLoadouts(macro)) do
    if option.id == loadoutId and option.active then
      return true
    end
  end
  return false
end

---The game's own plans never change and cost a validity call each: listed only when asked for.
local function getAllConstructionPlans(withInGame)
  local inGamePlans = {}
  local playerPlans = {}
  -- The id only disambiguates plans for someone editing them; Normal mode shows the name alone.
  local showPlanIds = scpHelpers.isExtendedMode()
  local n = C.GetNumConstructionPlans()
  local buf = ffi.new("UIConstructionPlan[?]", n)
  n = C.GetConstructionPlans(buf, n)
  local numinvalidpatches = ffi.new("uint32_t[?]", 1)
  for i = 0, n - 1 do
    local id     = ffi.string(buf[i].id)
    local name   = ffi.string(buf[i].name)
    local source = ffi.string(buf[i].source)
    if source == "local" then
      playerPlans[#playerPlans + 1] = { id = id, name = name, text = name, active = true, icon = "", displayremoveoption = false }
    elseif withInGame and C.IsConstructionPlanValid(id, numinvalidpatches) then
      -- text is the label; name is what the spawned station is called, so the id never reaches it.
      local text = showPlanIds and (name .. " [" .. id .. "]") or name
      inGamePlans[#inGamePlans + 1] = { id = id, name = name, text = text, active = true, icon = "", displayremoveoption = false }
    end
  end
  table.sort(inGamePlans, sortText)
  table.sort(playerPlans, sortText)
  return inGamePlans, playerPlans
end

-- *** Public module table ***

local scpSpawner = {}

-- Head counts come from the crew sliders; all that is left to read is whether the crew starts out
-- experienced - High and Default Full do, a plain Default only when it leaves no slot free.
function scpSpawner.PresetAndCrewForSpawnShip(macro, loadoutId)
  local preset = -1
  if loadoutId == "scpDefaultLow" then
    preset = 0.1
  elseif loadoutId == "scpDefaultMedium" then
    preset = 0.5
  elseif loadoutId == "scpDefaultHigh" then
    preset = 1
  end
  local crew = { hasCrewExperience = preset == 1 }
  -- Preset stays negative for both hull-default entries: MD takes the loadout whole through
  -- get_loadout, exactly as it does a named one, and must not generate over it.
  if loadoutId == "scpDefaultFull" then
    crew.hasCrewExperience = true
  elseif loadoutId == "default" then
    crew.hasCrewExperience = scpIdentify.defaultLoadoutFill(macro).full
  elseif preset <= 0 then
    local loadout = Helper.getLoadoutHelper2(C.GetLoadout2, C.GetLoadoutCounts2, "UILoadout2", 0, macro, loadoutId)
    local loadoutInfo = Helper.convertLoadout(0, macro, loadout, nil, "UILoadout2")
    crew.hasCrewExperience = loadoutInfo.hascrewexperience
  end
  return preset, crew
end

---One line per equipment plan for the log: how many candidates each loadout flag ended up with.
local function describePlan(plan)
  if plan == nil then return "none" end
  local parts = {}
  for flag, pools in pairs(plan) do
    local candidates = 0
    for _, pool in ipairs(pools) do
      candidates = candidates + #pool
    end
    parts[#parts + 1] = flag .. "=" .. #pools .. "x" .. candidates
  end
  table.sort(parts)
  return #parts > 0 and table.concat(parts, " ") or "empty"
end

---The loadout flags a fill pass may apply, for the log.
local function describeFlags(flags)
  if flags == nil then return "none" end
  local parts = {}
  for flag in pairs(flags) do
    parts[#parts + 1] = flag
  end
  table.sort(parts)
  return #parts > 0 and table.concat(parts, " ") or "empty"
end

---What MD is asked for: the loadout id it fetches and the candidate pool it fills slots from.
---Default Full resolves to the default loadout with a pool attached, not to an id of its own.
local function loadoutRequest(macro, loadoutId, preset, spawnFaction)
  if loadoutId == "scpDefaultFull" then
    local fill = scpIdentify.defaultLoadoutFill(macro)
    scpSpawner.scp.debug("Loadout: " .. tostring(macro) .. " takes its hull default filled out - pool "
      .. describePlan(fill.plan) .. ", applied to " .. describeFlags(fill.free))
    return "default", fill.plan, fill.free
  end
  local plan = scpEquipment.buildLoadoutPlan(macro, preset, spawnFaction)
  scpSpawner.scp.debug("Loadout: " .. tostring(macro) .. " takes " .. tostring(loadoutId)
    .. " (preset " .. tostring(preset) .. ", faction " .. tostring(spawnFaction) .. ") - pool " .. describePlan(plan))
  return loadoutId, plan, nil
end

function scpSpawner.getShipDefaultFaction(macro)
  return getShipDefaultFaction(macro)
end

-- Live reference, not a copy: safe_cheat_panel reads the spawner's selection through it.
function scpSpawner.getState()
  return state
end

-- *** Init / Reset ***

local function getSpawnerFactions(blacklisted)
  if scpHelpers.isExtendedMode() then
    return scpHelpers.getAllFactions(blacklisted)
  end
  local name, primaryrace, icon = GetFactionData("player", "name", "primaryrace", "icon")
  return { { id = "player", ownerrace = primaryrace, name = name, text = string.format("\027[%s] %s", icon, name), active = true, icon = "", displayremoveoption = false } }
end

local blacklistedFactions = nil

function scpSpawner.reset(blacklisted)
  blacklistedFactions = blacklisted
  state.factions = getSpawnerFactions(blacklisted)
  state.constructionPlans = {}
  state.playerPlans = {}
  state.station.plan = nil
  state.station.name = nil
  if state.station.planType == "installation" and not scpHelpers.isExtendedMode() then
    state.station.planType = "inGame"
  end
  -- Cleared so a mode switch cannot leave an owner the rebuilt faction list no longer offers.
  state.station.ownerId = nil
  state.ships = {}
  state.races = {}
  scpJobs.reset()
  -- A mode switch rebuilds the plan lists, so the identification cache and any loaded target go.
  scpIdentify.reset()
  state.target = { object = nil, isStation = false, addManager = false, addTrader = false }
  scpCrew.resetState(state.crew)
  scpCrewSize.resetState(state.crewSize)
  scpWorkforce.resetState(state.workforce)
  scpSpawner.initStations()
  scpSpawner.initShips()
  state.object.ownerId = "player"
end

---The spawned station's name: the label carries the plan or macro id, the name does not.
local function planName(plan)
  return plan.name or plan.text
end

---The list the Plan Type dropdown currently draws from. Installations are macros, not plans, but
---they travel through the same selection field.
local function planListFor(planType)
  if planType == "installation" then return scpInstallations.getAll(scpSpawner.scp) end
  if planType == "player" then return state.playerPlans end
  return state.constructionPlans
end

function scpSpawner.initStations()
  -- A player plan can be saved, changed or deleted at any time, so that list is read on every call.
  if #state.constructionPlans == 0 then
    state.constructionPlans, state.playerPlans = getAllConstructionPlans(true)
  else
    state.playerPlans = select(2, getAllConstructionPlans(false))
  end
  scpIdentify.forgetPlans(state.playerPlans)
  if state.station.planType == "player" and state.station.plan ~= nil then
    local listed = false
    for _, plan in ipairs(state.playerPlans) do
      if plan.id == state.station.plan then
        listed = true
        break
      end
    end
    if not listed then state.station.plan = nil end
  end
  if state.station.plan == nil then
    local planList = planListFor(state.station.planType)
    if #planList > 0 then
      state.station.plan = planList[1].id
      state.station.name = planName(planList[1])
    end
  end
  -- Owner applies to both plan types; getSpawnerFactions puts the player first.
  if state.station.ownerId == nil and #state.factions > 0 then
    state.station.ownerId = state.factions[1].id
  end
end

function scpSpawner.initShips()
  if #state.ships == 0 then
    state.ships = getAllShips()
    if #state.ships > 0 then
      state.ships_sel.id            = state.ships[1].id
      state.ships_sel.loadout       = defaultLoadoutChoice(state.ships[1].id)
      state.ships_sel.name          = state.ships[1].text
      state.ships_sel.ownerId       = #state.factions > 0 and state.factions[1].id or "player"
      state.ships_sel.ownerRace     = #state.factions > 0 and state.factions[1].ownerrace or nil
      state.ships_sel.loadoutFaction = getShipDefaultFaction(state.ships_sel.id)
      state.ships_sel.purpose = select(2, getShipJobOptions(state.ships_sel.id, state.ships_sel.ownerId))
    end
  end
  if #state.races == 0 then
    state.races = scpHelpers.getAllRaces()
  end
  if #state.races == 0 then
    return
  end
  for i = 1, #state.races do
    local race = state.races[i]
    if race ~= nil then
      if race.id == state.ships_sel.ownerRace then
        return
      end
    end
  end
  state.ships_sel.ownerRace = state.races[1].id
end

-- *** Edit mode: an existing object loaded into the tab ***

function scpSpawner.join(scp)
  scpSpawner.scp = scp
end

function scpSpawner.init()
  RegisterEvent("scp_main.objectInspected", scpSpawner.onObjectInspected)
  RegisterEvent("scp_main.objectEdited", scpSpawner.onObjectEdited)
  scpInstallations.start(scpSpawner.scp)
end

local function dropTarget()
  state.target = { object = nil, isStation = false, addManager = false, addTrader = false }
  scpCrew.resetState(state.crew)
  scpCrewSize.resetState(state.crewSize)
  scpWorkforce.resetState(state.workforce)
end

---Drops a target that was destroyed or changed hands while the tab was open. Runs during frame
---setup, so it must never refresh the frame - see the onRowChanged re-entrancy rule.
local function validateTarget()
  local object = state.target.object
  if object == nil then return nil end
  if not IsValidComponent(object) then
    dropTarget()
    return nil
  end
  local isPlayerOwned = GetComponentData(object, "isplayerowned") == true
  if isPlayerOwned ~= state.target.isPlayerOwned or not (isPlayerOwned or scpSpawner.scp.isExtendedMode()) then
    dropTarget()
    return nil
  end
  return object
end

---Shared validity for both edit actions: a player-owned ship or station, while the tab is shown;
---`allowForeign` also takes another faction's object in Extended mode.
---Stays available with a target already loaded, so another object can be picked up directly.
local function isValidEditTarget(className, allowForeign)
  if menu.infoTableMode ~= "safeCheatPanel" or scpSpawner.scp.tableMode ~= "scpObjectSpawn" then
    return false
  end
  local component = interactMenu.componentSlot and interactMenu.componentSlot.component
  if component == nil or component == 0 then
    return false
  end
  if not C.IsComponentClass(component, className) then
    return false
  end
  local converted = ConvertStringTo64Bit(tostring(component))
  if not IsValidComponent(converted) then
    return false
  end
  return GetComponentData(converted, "isplayerowned") == true or (allowForeign and scpSpawner.scp.isExtendedMode())
end

function scpSpawner.isValidEditShip()
  return isValidEditTarget("ship", true)
end

function scpSpawner.isValidEditStation()
  return isValidEditTarget("station", true)
end

---Pulls the right-clicked object's configuration into the tab. Everything Lua can read is
---resolved here; the crew race comes back later through scp_main.objectInspected.
function scpSpawner.startEdit(isStation)
  local object = ConvertStringTo64Bit(tostring(interactMenu.componentSlot.component))
  scpCrew.resetState(state.crew)
  scpCrewSize.resetState(state.crewSize)
  scpWorkforce.resetState(state.workforce)
  state.crew.enabled = true
  state.target = {
    object        = object,
    isStation     = isStation,
    isPlayerOwned = GetComponentData(object, "isplayerowned") == true,
    macro         = GetComponentData(object, "macro"),
    addManager    = false,
    addTrader     = false,
    jobAssign     = false,
  }
  state.target.cargo = scpCargo.newState()
  scpCargo.seed(state.target.cargo, object)
  -- Crew baselines are seeded on every render, not here, so they stay right after an apply.
  if not state.target.isPlayerOwned then
    -- Another faction's object: cargo, and a ship's game job; no plan, loadout or crew race needed.
    state.target.owner = GetComponentData(object, "owner")
    if isStation then
      scpSpawner.scp.debug("Edit: target set to " .. tostring(object) .. " (foreign station, cargo)")
    else
      state.target.job = scpJobs.currentJob(object)
      scpSpawner.scp.debug("Edit: target set to " .. tostring(object) .. " (foreign ship, cargo and job), job "
        .. tostring(state.target.job and state.target.job.id))
    end
    scpHelpers.interactMenuFinishAction()
    menu.refreshInfoFrame()
    return
  end
  if isStation then
    scpSpawner.initStations()
    -- An installation has no modules, so plan matching could only report "unknown".
    if scpInstallations.isInstallation(state.target.macro) then
      state.target.plan, state.target.planType = state.target.macro, "installation"
    else
      state.target.plan, state.target.planType = scpIdentify.stationPlan(object, state.constructionPlans, state.playerPlans)
    end
  else
    state.target.loadout = scpIdentify.shipLoadout(object, state.target.macro, getShipLoadouts(state.target.macro))
    state.target.newLoadout = state.target.loadout
  end
  -- Crew race is not reachable from Lua at all - no GetPersonRace in the FFI export set.
  AddUITriggeredEvent("scp_main", "scp_inspect_object", { object = ConvertStringToLuaID(tostring(object)) })
  scpSpawner.scp.debug("Edit: target set to " .. tostring(object) .. (isStation and " (station)" or " (ship)"))
  scpHelpers.interactMenuFinishAction()
  menu.refreshInfoFrame()
end

function scpSpawner.clearTarget()
  dropTarget()
  menu.refreshInfoFrame()
end

function scpSpawner.cancelEdit()
  scpSpawner.scp.debug("Edit: cancelled")
  scpSpawner.clearTarget()
end

---Reset drops the pending changes but keeps the object loaded; cancel drops the object too.
function scpSpawner.resetEdit()
  scpSpawner.scp.debug("Edit: reset pressed")
  state.crew.targets = {}
  state.crew.allSkills = false
  scpCrewSize.resetState(state.crewSize)
  scpWorkforce.resetState(state.workforce)
  state.target.newLoadout = state.target.loadout
  state.target.addManager = false
  state.target.addTrader = false
  state.target.jobAssign = false
  if state.target.cargo ~= nil then
    scpCargo.revert(state.target.cargo)
  end
  menu.refreshInfoFrame()
end

function scpSpawner.hasEditChanges()
  if scpCrew.hasChanges(state.crew) then return true end
  if state.target.isStation then
    return state.target.addManager or state.target.addTrader or scpWorkforce.hasChanges(state.workforce)
        or scpCargo.hasChanges(state.target.cargo)
  end
  return state.target.newLoadout ~= state.target.loadout or scpCrewSize.hasChanges(state.crewSize)
      or scpCargo.hasChanges(state.target.cargo) or (state.target.jobAssign and state.target.jobPick ~= nil)
end

function scpSpawner.onObjectInspected(_, param)
  if type(param) ~= "string" or state.target.object == nil then return end
  state.target.race = (param ~= "") and param or nil
  scpSpawner.scp.debug("Edit: crew race reported as " .. tostring(state.target.race))
  menu.refreshInfoFrame()
end

function scpSpawner.onObjectEdited()
  scpSpawner.scp.debug("Edit: MD confirmed the changes, refreshing")
  state.crew.targets = {}
  state.crew.allSkills = false
  scpCrewSize.resetState(state.crewSize)
  scpWorkforce.resetState(state.workforce)
  state.target.addManager = false
  state.target.addTrader = false
  if state.target.object ~= nil then
    if not state.target.isStation then
      state.target.loadout = state.target.newLoadout
    end
    if IsValidComponent(state.target.object) then
      scpCargo.seed(state.target.cargo, state.target.object)
      if not state.target.isStation and not state.target.isPlayerOwned then
        state.target.job = scpJobs.currentJob(state.target.object)
        state.target.jobAssign = false
      end
    end
  end
  menu.refreshInfoFrame()
end

---Moves the edited ship of another faction to the picked game job, with its wing, ware and station picks.
local function assignTargetJob(object)
  local target = state.target
  local jobId = scpJobs.jobIdOf(target.jobPick)
  local job = scpJobs.findJob(target.macro, target.owner, jobId)
  if job == nil then
    scpSpawner.scp.warning(string.format("Edit: job %s not offered for %s owned by %s, ship unchanged", tostring(jobId), tostring(target.macro), tostring(target.owner)))
    return
  end
  local options = { wing = (job.wing ~= nil and target.jobWing) or nil }
  local ware = scpJobs.pick(scpJobs.wareOptions(job), target.jobWare)
  if ware ~= nil and ware ~= scpJobs.ALL_WARES then options.ware = ware end
  if job.request == "station" then
    local station = scpJobs.pick(scpJobs.ownerStations(target.owner), target.jobStation)
    if station == nil then
      scpSpawner.scp.warning(string.format("Edit: job %s needs a station of %s, none known, ship unchanged", job.id, tostring(target.owner)))
      return
    end
    options.station = ConvertStringTo64Bit(station)
  end
  scpJobs.assignShip(object, job.id, options)
end

function scpSpawner.applyEdit()
  local object = validateTarget()
  if object == nil then return end
  if not state.target.isStation and not state.target.isPlayerOwned and state.target.jobAssign then
    assignTargetJob(object)
  end
  -- Components crossing AddUITriggeredEvent must be LuaIDs, not the 64-bit ids used locally.
  local data = {
    object    = ConvertStringToLuaID(tostring(object)),
    isStation = state.target.isStation,
    allSkills = state.crew.allSkills,
    skills    = scpCrew.getChanges(state.crew),
  }
  if not state.target.isStation and scpCrewSize.hasChanges(state.crewSize) then
    data.crewSize = scpCrewSize.getChange(state.crewSize, (scpCrewSize.collect(object)))
  end
  if state.target.isStation then
    data.addManager = state.target.addManager
    data.addTrader  = state.target.addTrader
    data.workforce  = scpWorkforce.getChange(state.workforce)
  elseif state.target.newLoadout ~= state.target.loadout then
    -- Only a moved loadout dropdown re-equips; leaving it alone never touches the equipment.
    local preset = scpSpawner.PresetAndCrewForSpawnShip(state.target.macro, state.target.newLoadout)
    local loadoutFaction = getShipDefaultFaction(state.target.macro)
    local mdLoadout, equipment, fillFlags = loadoutRequest(state.target.macro, state.target.newLoadout, preset,
      (preset > 0 and loadoutFaction) or "player")
    -- The equipment libraries read the macro off $spawnData.$ship, so it travels under that name.
    data.ship           = state.target.macro
    data.loadout        = mdLoadout
    data.preset         = preset
    data.loadoutFaction = loadoutFaction
    data.equipment      = equipment
    data.fillFlags      = fillFlags
  end
  data.cargo = scpCargo.getChange(state.target.cargo)
  scpSpawner.scp.debug("Edit: apply pressed, allSkills=" .. tostring(data.allSkills) .. ", loadout=" .. tostring(data.loadout)
    .. ", workforce=" .. tostring(data.workforce)
    .. ", cargo=" .. scpCargo.describe(data.cargo)
    .. ", crew=" .. (data.crewSize and (data.crewSize.marines .. " marines / " .. data.crewSize.service .. " service") or "unchanged"))
  AddUITriggeredEvent("scp_main", "scp_edit_object", data)
end

-- *** Action condition helpers ***

function scpSpawner.showSpawnOption(mode, tableMode, devtools)
  if menu.infoTableMode ~= "safeCheatPanel" then return false end
  if tableMode ~= "scpObjectSpawn" or state.mode.id ~= mode then return false end
  -- Spawning is withheld while an object is loaded for editing; the two share the same rows.
  if state.target.object ~= nil then return false end
  if mode == "spawnModeStation" then
    return state.station.plan ~= nil and state.station.ownerId ~= nil
  elseif mode == "spawnModeShip" then
    return state.ships_sel.id ~= nil and state.ships_sel.ownerId ~= nil
  elseif mode == "spawnModeObject" then
    return true
  end
  return false
end

function scpSpawner.isStationMissingControlEntities()
  if interactMenu.componentSlot.component == nil then return false end
  local object64 = ConvertStringTo64Bit(tostring(interactMenu.componentSlot.component))
  if not C.IsComponentClass(object64, "station") then return false end
  local defencenpc, engineer = GetComponentData(object64, "defencenpc", "engineer")
  return (defencenpc == nil or defencenpc == 0) or (engineer == nil or engineer == 0)
end

-- *** Data mutation callbacks ***

local function isPresetLoadout(loadoutId)
  return loadoutId == "scpDefaultLow" or loadoutId == "scpDefaultMedium" or loadoutId == "scpDefaultHigh"
end

---An installation is a bare macro, so the plan-shaped questions have no answer for one.
local function stationPlanCanEquipShips()
  return state.station.planType ~= "installation" and scpIdentify.planCanEquipShips(state.station.plan)
end

local function stationPlanHasHabitation()
  return state.station.planType ~= "installation" and scpIdentify.planHasHabitation(state.station.plan)
end

---Switching to a plan that builds no pier or build module must drop a pending trader request.
local function clearTraderIfPlanCannotEquip()
  if state.station.addTrader and not stationPlanCanEquipShips() then
    state.station.addTrader = false
    state.crew.targets.trader = nil
  end
end

---Same for the workforce: a plan without a habitation module builds nowhere to put workers.
local function clearWorkforceIfPlanHasNoHabitation()
  if state.workforce.enabled and not stationPlanHasHabitation() then
    scpWorkforce.resetState(state.workforce)
  end
end

function scpSpawner.setStationSpawnData(id, dataType)
  if dataType == "station" then
    state.station.plan = id
    for _, plan in pairs(planListFor(state.station.planType)) do
      if plan.id == id then
        state.station.name = planName(plan)
        break
      end
    end
  elseif dataType == "planType" then
    state.station.planType = id
    -- The three lists are disjoint, so the selected plan never survives a type switch.
    local planList = planListFor(id)
    if #planList > 0 then
      state.station.plan = planList[1].id
      state.station.name = planName(planList[1])
    else
      state.station.plan = nil
      state.station.name = nil
    end
    -- An installation is built from a bare macro, so it has no modules for a manager to run.
    if id == "installation" then
      state.station.addManager = false
      state.crew.targets.manager = nil
    end
  elseif dataType == "addManager" then
    state.station.addManager = id
    if not id then state.crew.targets.manager = nil end
  elseif dataType == "addTrader" then
    state.station.addTrader = id
    if not id then state.crew.targets.trader = nil end
  elseif dataType == "loadout" then
    state.station.loadout = id
  else
    state.station.ownerId = id
  end
  if dataType == "station" or dataType == "planType" then
    clearTraderIfPlanCannotEquip()
    clearWorkforceIfPlanHasNoHabitation()
  end
  menu.refreshInfoFrame()
end

function scpSpawner.setShipSpawnData(id, dataType)
  if dataType == "ship" then
    state.ships_sel.id = id
    -- A loadout the new hull does not offer falls back to its head entry.
    if not isLoadoutOffered(id, state.ships_sel.loadout) then
      state.ships_sel.loadout = defaultLoadoutChoice(id)
    end
  elseif dataType == "loadout" then
    state.ships_sel.loadout = id
  elseif dataType == "faction" then
    state.ships_sel.ownerId = id
    for _, faction in pairs(state.factions) do
      if faction.id == id then
        state.ships_sel.ownerRace = faction.ownerrace
        break
      end
    end
  elseif dataType == "race" then
    state.ships_sel.ownerRace = id
  elseif dataType == "assignPurpose" then
    state.ships_sel.assignPurpose = id
  elseif dataType == "purpose" then
    state.ships_sel.purpose = id
  elseif dataType == "jobBelowQuota" then
    state.ships_sel.jobBelowQuota = id
  elseif dataType == "jobWing" then
    state.ships_sel.jobWing = id
  elseif dataType == "jobWare" then
    state.ships_sel.jobWare = id
  elseif dataType == "jobStation" then
    state.ships_sel.jobStation = id
  elseif dataType == "jobSector" then
    state.ships_sel.jobSector = id
  end
  -- Only a generated preset needs a loadout faction; a named loadout brings its own equipment.
  if dataType == "ship" or dataType == "loadout" then
    if isPresetLoadout(state.ships_sel.loadout) then
      state.ships_sel.loadoutFaction = getShipDefaultFaction(state.ships_sel.id)
    else
      state.ships_sel.loadoutFaction = nil
    end
  end
  -- The job list depends on the hull and, for game jobs, the owner. A ship with no applicable job
  -- forces the checkbox off, so a stale assignPurpose=true can never carry a job into spawnShip.
  if dataType == "ship" or dataType == "faction" or dataType == "jobBelowQuota" then
    local jobOptions, defaultJob = getShipJobOptions(state.ships_sel.id, state.ships_sel.ownerId)
    if dataType == "ship" or not isOptionOffered(jobOptions, state.ships_sel.purpose) then
      state.ships_sel.purpose = defaultJob
    end
    if #jobOptions == 0 then
      state.ships_sel.assignPurpose = false
    end
  end
  menu.refreshInfoFrame()
end

function scpSpawner.setObjectSpawnData(id, dataType, getConsumables)
  if dataType == "type" then
    state.object.consumableType = id
    state.object.macro = nil
    state.object.name  = nil
  elseif dataType == "item" then
    state.object.macro = id
    for _, item in pairs(getConsumables(state.object.consumableType)) do
      if item.id == id then
        state.object.name = item.text
        break
      end
    end
  elseif dataType == "faction" then
    state.object.ownerId = id
  end
  menu.refreshInfoFrame()
end

function scpSpawner.setMode(newmode)
  state.mode.id = newmode
  menu.refreshInfoFrame()
end

-- *** UI section ***

function scpSpawner.createSection(frameTable, numDisplayed, consumableTypes, scp)
  local isV9 = scp.isV9
  -- Rebuilt on every draw: factions and races become known, the player faction gets renamed.
  state.factions = getSpawnerFactions(blacklistedFactions)
  state.races = scpHelpers.getAllRaces()
  scpJobs.refreshOwners()

  local editing = validateTarget() ~= nil

  local title = ReadText(1972092427, editing and 7400 or 7000)
  if scpHelpers.isExtendedMode() then
    title = title .. " (" .. ReadText(1972092427, 90012) .. ")"
  end
  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = title,
    fixed = nil,
  })

  local rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
    active           = not editing,
    dropDownData     = editing and editModes or spawnModes,
    startOption      = editing and "editMode" or state.mode.id,
    text             = ReadText(1972092427, 7008),
    textOverride     = "",
    onConfirmed      = function(_, id) scpSpawner.setMode(id) end,
    textColIndex     = nil,
    dropDownColIndex = 7,
    dropDownSpan     = nil,
    textColor        = nil,
    fixed            = nil,
    isHeader         = nil,
  })

  if editing then
    if state.target.isStation then
      numDisplayed = scpSpawner.createStationEditMenu(frameTable, numDisplayed, scp)
    else
      numDisplayed = scpSpawner.createShipEditMenu(frameTable, numDisplayed, scp)
    end
  elseif state.mode.id == "spawnModeStation" then
    numDisplayed = scpSpawner.createStationMenu(frameTable, numDisplayed, scp)
  elseif state.mode.id == "spawnModeShip" then
    numDisplayed = scpSpawner.createShipMenu(frameTable, numDisplayed, scp)
  elseif state.mode.id == "spawnModeObject" then
    numDisplayed = scpSpawner.createObjectMenu(frameTable, numDisplayed, consumableTypes, scp)
  end

  return numDisplayed
end

function scpSpawner.createStationMenu(frameTable, numDisplayed, scp)
  local isV9 = scp.isV9
  scpSpawner.initStations()

  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7101),
    fixed = nil,
  })
  local rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
    active           = true,
    dropDownData     = getStationPlanTypes(),
    startOption      = state.station.planType,
    text             = nil,
    textOverride     = "",
    onConfirmed      = function(_, id) scpSpawner.setStationSpawnData(id, "planType") end,
    textColIndex     = 1,
    dropDownColIndex = 1,
    dropDownSpan     = 12,
    textColor        = nil,
    fixed            = nil,
    isHeader         = nil,
  })

  -- Either list can come back empty, so each carries a fallback title.
  if state.station.planType == "player" or state.station.planType == "installation" then
    local isInstallation = state.station.planType == "installation"
    local planList = planListFor(state.station.planType)
    numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
      text  = ReadText(1972092427, isInstallation and 7107 or 7104),
      fixed = nil,
    })
    if #planList > 0 then
      rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
      numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
        active           = #planList > 1,
        dropDownData     = planList,
        startOption      = state.station.plan,
        text             = nil,
        textOverride     = "",
        onConfirmed      = function(_, id) scpSpawner.setStationSpawnData(id, "station") end,
        textColIndex     = 1,
        dropDownColIndex = 1,
        dropDownSpan     = 12,
        textColor        = nil,
        fixed            = nil,
        isHeader         = nil,
      })
    else
      numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
        text  = ReadText(1972092427, isInstallation and 7108 or 7105),
        fixed = nil,
      })
    end
  else
    numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
      text  = ReadText(1972092427, 7100),
      fixed = nil,
    })
    rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
    numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
      active           = true,
      dropDownData     = state.constructionPlans,
      startOption      = state.station.plan,
      text             = nil,
      textOverride     = "",
      onConfirmed      = function(_, id) scpSpawner.setStationSpawnData(id, "station") end,
      textColIndex     = 1,
      dropDownColIndex = 1,
      dropDownSpan     = 12,
      textColor        = nil,
      fixed            = nil,
      isHeader         = nil,
    })

    -- Player plans and installations keep the loadout they carry.
    numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
      text  = ReadText(1001, 7905),
      fixed = nil,
    })
    rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
    numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
      active           = true,
      dropDownData     = stationLoadoutPresets,
      startOption      = state.station.loadout,
      text             = nil,
      textOverride     = "",
      onConfirmed      = function(_, id) scpSpawner.setStationSpawnData(id, "loadout") end,
      textColIndex     = 1,
      dropDownColIndex = 1,
      dropDownSpan     = 12,
      textColor        = nil,
      fixed            = nil,
      isHeader         = nil,
    })
  end

  -- Owner applies to either plan type; outside Extended mode the list holds the player alone.
  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7005),
    fixed = nil,
  })
  rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
    active           = #state.factions > 1,
    dropDownData     = state.factions,
    startOption      = state.station.ownerId,
    text             = nil,
    textOverride     = "",
    onConfirmed      = function(_, id) scpSpawner.setStationSpawnData(id, "faction") end,
    textColIndex     = 1,
    dropDownColIndex = 1,
    dropDownSpan     = 12,
    textColor        = nil,
    fixed            = nil,
    isHeader         = nil,
  })

  -- Vanilla only withholds the manager and trader from player-owned stations; an installation has
  -- no modules for either to sit in.
  if state.station.ownerId == "player" then
    if state.station.planType ~= "installation" then
      numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
        text  = ReadText(1972092427, 7420),
        fixed = nil,
      })
      rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
      numDisplayed = scp.menuHelper.createCheckBoxOnLeft(rowGroup, "spawn_add_manager", numDisplayed, {
        active        = true,
        checked       = state.station.addManager,
        text          = ReadText(1972092427, 7421),
        mouseOverText = ReadText(1972092427, 7422),
        textColIndex  = 2,
        onClick       = function(_, checked) scpSpawner.setStationSpawnData(checked, "addManager") end,
      })
      -- A trader has nowhere to stand unless the plan builds a pier or a build module.
      if stationPlanCanEquipShips() then
        numDisplayed = scp.menuHelper.createCheckBoxOnLeft(rowGroup, "spawn_add_trader", numDisplayed, {
          active        = true,
          checked       = state.station.addTrader,
          text          = ReadText(1972092427, 7423),
          mouseOverText = ReadText(1972092427, 7424),
          textColIndex  = 2,
          onClick       = function(_, checked) scpSpawner.setStationSpawnData(checked, "addTrader") end,
        })
      end
    end

    numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
      text  = ReadText(1972092427, 7410),
      fixed = nil,
    })
    rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
    numDisplayed = scpCrew.addEnableRow(rowGroup, numDisplayed, scp, state.crew)
    if state.crew.enabled then
      numDisplayed = scpCrew.addSpawnRows(rowGroup, numDisplayed, scp, state.crew, scpSpawner.getStationSpawnCategories())
      numDisplayed = scpCrew.addAllSkillsRow(rowGroup, numDisplayed, scp, state.crew, true)
    end

    -- A plan with no habitation module builds a station with no workforce capacity.
    if stationPlanHasHabitation() then
      rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
      numDisplayed = scpWorkforce.addRows(rowGroup, numDisplayed, scp, state.workforce, nil)
    end
  end

  return numDisplayed
end

---Posts a spawned player station will have: defence and engineer always, manager and trader on request.
function scpSpawner.getStationSpawnCategories()
  local categories = {}
  if state.station.addManager then categories[#categories + 1] = "manager" end
  if state.station.addTrader then categories[#categories + 1] = "trader" end
  categories[#categories + 1] = "defence"
  categories[#categories + 1] = "engineer"
  return categories
end

---Wing, ware, station and sector rows of a picked game job. ctx: job, owner, picks (holds jobWing, jobWare,
---jobStation, jobSector), active, set(id, field), editing (an edited ship stays where it is: no sector row).
local function addGameJobRows(rowGroup, numDisplayed, scp, ctx)
  local job, picks = ctx.job, ctx.picks
  if job == nil then return numDisplayed end
  if job.wing then
    numDisplayed = scp.menuHelper.createCheckBoxOnLeft(rowGroup, true, numDisplayed, {
      checked       = picks.jobWing,
      active        = ctx.active,
      text          = ReadText(1972092427, 7214),
      mouseOverText = scpJobs.wingText(job),
      textColIndex  = 2,
      checkBoxColIndex = nil,
      textColor     = nil,
      fixed         = nil,
      onClick       = function(_, checked) ctx.set(checked, "jobWing") end,
    })
  end
  local lists = {}
  local wares = scpJobs.wareOptions(job)
  if #wares > 0 then
    picks.jobWare = scpJobs.pick(wares, picks.jobWare)
    lists[#lists + 1] = { data = wares, current = picks.jobWare, field = "jobWare", text = ReadText(1001, 45) }
  end
  if job.request == "station" then
    local stations = scpJobs.ownerStations(ctx.owner)
    picks.jobStation = scpJobs.pick(stations, picks.jobStation)
    lists[#lists + 1] = { data = stations, current = picks.jobStation, field = "jobStation", text = ReadText(1001, 3),
      mouseOverText = ReadText(1972092427, ctx.editing and 7225 or 7218) }
  elseif job.request == "sector" and not ctx.editing then
    local sectors = scpJobs.ownerSectors(ctx.owner)
    picks.jobSector = scpJobs.pick(sectors, picks.jobSector)
    lists[#lists + 1] = { data = sectors, current = picks.jobSector, field = "jobSector", text = ReadText(1001, 11284), mouseOverText = ReadText(1972092427, 7217) }
  end
  for _, list in ipairs(lists) do
    numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
      active           = ctx.active,
      dropDownData     = list.data,
      startOption      = list.current,
      text             = list.text,
      mouseOverText    = list.mouseOverText,
      textOverride     = "",
      onConfirmed      = function(_, id) ctx.set(id, list.field) end,
      textColIndex     = nil,
      dropDownColIndex = 3,
      dropDownSpan     = nil,
      textColor        = nil,
      fixed            = nil,
      isHeader         = nil,
    })
  end
  return numDisplayed
end

function scpSpawner.createShipMenu(frameTable, numDisplayed, scp)
  local isV9 = scp.isV9
  scpSpawner.initShips()

  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7200),
    fixed = nil,
  })
  local rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
    active           = true,
    dropDownData     = state.ships,
    startOption      = state.ships_sel.id,
    text             = nil,
    textOverride     = "",
    onConfirmed      = function(_, id) scpSpawner.setShipSpawnData(id, "ship") end,
    textColIndex     = 1,
    dropDownColIndex = 1,
    dropDownSpan     = 12,
    textColor        = nil,
    fixed            = nil,
    isHeader         = nil,
  })

  local loadoutOptions = getShipLoadouts(state.ships_sel.id)
  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1001, 7905),
    fixed = nil,
  })
  rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
    active           = true,
    dropDownData     = loadoutOptions,
    startOption      = state.ships_sel.loadout,
    text             = nil,
    textOverride     = "",
    onConfirmed      = function(_, id) scpSpawner.setShipSpawnData(id, "loadout") end,
    textColIndex     = 1,
    dropDownColIndex = 1,
    dropDownSpan     = 12,
    textColor        = nil,
    fixed            = nil,
    isHeader         = nil,
  })

  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7005),
    fixed = nil,
  })
  rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
    active           = #state.factions > 1,
    dropDownData     = state.factions,
    startOption      = state.ships_sel.ownerId,
    text             = nil,
    textOverride     = "",
    onConfirmed      = function(_, id) scpSpawner.setShipSpawnData(id, "faction") end,
    textColIndex     = 1,
    dropDownColIndex = 1,
    dropDownSpan     = 12,
    textColor        = nil,
    fixed            = nil,
    isHeader         = nil,
  })

  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7006),
    fixed = nil,
  })
  rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
    active           = state.ships_sel.ownerId == "player",
    dropDownData     = state.races,
    startOption      = state.ships_sel.ownerRace,
    text             = nil,
    textOverride     = "",
    onConfirmed      = function(_, id) scpSpawner.setShipSpawnData(id, "race") end,
    textColIndex     = 1,
    dropDownColIndex = 1,
    dropDownSpan     = 12,
    textColor        = nil,
    fixed            = nil,
    isHeader         = nil,
  })

  -- Auto-assigning a job order only makes sense for NPC-owned spawns; the player flies their
  -- own ships directly. The title+checkbox always show for a non-player owner so the panel
  -- doesn't jump around; a ship with no applicable job (e.g. auxiliary) just shows them disabled.
  if state.ships_sel.ownerId ~= "player" then
    local purposeOptions = getShipJobOptions(state.ships_sel.id, state.ships_sel.ownerId)
    local hasPurposeOptions = #purposeOptions > 0
    -- Unfiltered, so the quota switch stays reachable when it hides every job.
    local hasGameJobs = scpJobs.hasJobs(state.ships_sel.id, state.ships_sel.ownerId)

    numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
      text  = ReadText(1972092427, 7213),
      fixed = nil,
    })
    rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
    numDisplayed = scp.menuHelper.createCheckBoxOnLeft(rowGroup, true, numDisplayed, {
      checked       = hasPurposeOptions and state.ships_sel.assignPurpose,
      active        = hasPurposeOptions,
      text          = ReadText(1972092427, 7210),
      mouseOverText = ReadText(1972092427, hasGameJobs and 7220 or 7211),
      textColIndex  = 2,
      checkBoxColIndex = nil,
      textColor     = nil,
      fixed         = nil,
      onClick       = function(_, checked) scpSpawner.setShipSpawnData(checked, "assignPurpose") end,
    })
    if hasGameJobs then
      numDisplayed = scp.menuHelper.createCheckBoxOnLeft(rowGroup, true, numDisplayed, {
        checked       = state.ships_sel.jobBelowQuota,
        active        = true,
        text          = ReadText(1972092427, 7221),
        mouseOverText = ReadText(1972092427, 7222),
        textColIndex  = 2,
        checkBoxColIndex = nil,
        textColor     = nil,
        fixed         = nil,
        onClick       = function(_, checked) scpSpawner.setShipSpawnData(checked, "jobBelowQuota") end,
      })
    end
    if hasPurposeOptions then
      numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
        active           = state.ships_sel.assignPurpose,
        dropDownData     = purposeOptions,
        startOption      = state.ships_sel.purpose,
        text             = ReadText(1972092427, 7212),
        textOverride     = "",
        onConfirmed      = function(_, id) scpSpawner.setShipSpawnData(id, "purpose") end,
        textColIndex     = nil,
        -- Job labels carry the job id, station labels the sector.
        dropDownColIndex = 3,
        dropDownSpan     = nil,
        textColor        = nil,
        fixed            = nil,
        isHeader         = nil,
      })
      local sel = state.ships_sel
      numDisplayed = addGameJobRows(rowGroup, numDisplayed, scp, {
        job     = scpJobs.findJob(sel.id, sel.ownerId, scpJobs.jobIdOf(sel.purpose)),
        owner   = sel.ownerId,
        picks   = sel,
        active  = sel.assignPurpose,
        set     = scpSpawner.setShipSpawnData,
        editing = false,
      })
    end
  end

  -- Authoritative for a spawn: the ship gets exactly this crew, whatever the loadout would have set.
  local crewCapacity = scpCrewSize.getMacroCapacity(state.ships_sel.id)
  if crewCapacity > 0 then
    rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
    numDisplayed = scpCrewSize.addRows(rowGroup, numDisplayed, scp, state.crewSize, crewCapacity, nil, nil)
  end

  -- Unchecked, the spawned crew keeps the loadout preset's randomised skill ranges.
  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7410),
    fixed = nil,
  })
  rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scpCrew.addEnableRow(rowGroup, numDisplayed, scp, state.crew)
  if state.crew.enabled then
    numDisplayed = scpCrew.addSpawnRows(rowGroup, numDisplayed, scp, state.crew, scpCrew.shipCategories)
    numDisplayed = scpCrew.addAllSkillsRow(rowGroup, numDisplayed, scp, state.crew, true)
  end

  numDisplayed = scpCargo.addRows(frameTable, numDisplayed, scp, state.cargo, scpCargo.macroGroups(state.ships_sel.id))

  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7007),
    fixed = nil,
  })
  rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scp.menuHelper.createSliderRow(rowGroup, nil, numDisplayed, {
    text                = ReadText(1972092427, 7201),
    mouseOverText       = ReadText(1972092427, 7202),
    startValue          = state.ships_sel.numPerRow,
    onSliderChanged     = function(_, value) state.ships_sel.numPerRow = value end,
    onSliderConfirm     = nil,
    onSliderActivated   = nil,
    onSliderDeactivated = nil,
    min                 = nil,
    max                 = nil,
    step                = nil,
    textColIndex        = nil,
    sliderColIndex      = 7,
    sliderSpan          = nil,
    textColor           = nil,
  })
  numDisplayed = scp.menuHelper.createSliderRow(rowGroup, nil, numDisplayed, {
    text                = ReadText(1972092427, 7203),
    mouseOverText       = ReadText(1972092427, 7204),
    startValue          = state.ships_sel.rows,
    onSliderChanged     = function(_, value) state.ships_sel.rows = value end,
    onSliderConfirm     = nil,
    onSliderActivated   = nil,
    onSliderDeactivated = nil,
    min                 = nil,
    max                 = nil,
    step                = nil,
    textColIndex        = nil,
    sliderColIndex      = 7,
    sliderSpan          = nil,
    textColor           = nil,
  })

  return numDisplayed
end

-- *** Edit mode sections ***

local function addTargetInfoRow(rowGroup, numDisplayed, scp, object)
  local name, idcode, icon, sector, owner = GetComponentData(object, "name", "idcode", "icon", "sector", "owner")
  local factionColor = owner and Helper.convertColorToText(GetFactionData(owner, "color")) or ""
  return scp.menuHelper.createIconWithTextRow(rowGroup, "edit_object_info", numDisplayed, {
    icon      = (icon ~= nil and icon ~= "") and icon or "menu_info",
    textLeft  = string.format("%s%s (%s)", factionColor, name, idcode),
    textRight = sector or "",
    fixed     = true,
  })
end

---One-entry dropdown standing in for a control that is display-only in edit mode.
local function fixedOption(id, text)
  return { { id = id, text = text, active = false, icon = "", displayremoveoption = false } }
end

---Label for the read-only Plan Type row in edit mode; nil is a station matching no known plan.
local function planTypeText(planType)
  for _, entry in ipairs(stationPlanTypes) do
    if entry.id == planType then return entry.text end
  end
  return ReadText(1972092427, 7405)
end

local function addEditButtons(frameTable, numDisplayed)
  local row = frameTable:addRow("edit_buttons", { fixed = true, bgColor = Color["row_background_unselectable"] })
  row[1]:setColSpan(4):createButton({ active = true }):setText(ReadText(1001, 64), { halign = "center" }) -- Cancel
  row[1].handlers.onClick = scpSpawner.cancelEdit
  row[5]:setColSpan(4):createButton({ active = function() return scpSpawner.hasEditChanges() end }):setText(ReadText(1001, 3318), { halign = "center" }) -- Reset
  row[5].handlers.onClick = scpSpawner.resetEdit
  row[9]:setColSpan(4):createButton({ active = function() return scpSpawner.hasEditChanges() end }):setText(ReadText(1972092427, 7430), { halign = "center", color = Color["text_positive"] })
  row[9].handlers.onClick = scpSpawner.applyEdit
  return numDisplayed + 1
end

---The crew race the ship carries, display-only: changing it is not offered, so one inactive entry.
local function addRaceRow(rowGroup, numDisplayed, scp)
  local raceId, raceText = state.target.race, nil
  if raceId == nil then
    raceText = ReadText(1972092427, 7405) -- Unknown, until MD answers
  elseif raceId == "scpMixed" then
    raceText = ReadText(1972092427, 7403) -- Mixed
  else
    for _, race in ipairs(state.races) do
      if race.id == raceId then
        raceText = race.text
        break
      end
    end
    raceText = raceText or raceId
  end
  return scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
    active           = false,
    dropDownData     = fixedOption(raceId or "scpUnknown", raceText),
    startOption      = raceId or "scpUnknown",
    text             = nil,
    textOverride     = "",
    onConfirmed      = nil,
    textColIndex     = 1,
    dropDownColIndex = 1,
    dropDownSpan     = 12,
    textColor        = nil,
    fixed            = nil,
    isHeader         = nil,
  })
end

---Another faction's ship: its current game job, and a job to move it to (Extra UI API).
local function addEditJobRows(frameTable, numDisplayed, scp)
  local target = state.target
  if not scpJobs.available() then return numDisplayed end
  local hasJobs = scpJobs.hasJobs(target.macro, target.owner)
  if target.job == nil and not hasJobs then return numDisplayed end

  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7213),
    fixed = nil,
  })
  local rowGroup = scp.isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scp.menuHelper.createDoubleText(rowGroup, nil, numDisplayed, {
    text               = ReadText(1972092427, 7223),
    secondText         = target.job and string.format("%s [%s]", target.job.name, target.job.id) or ReadText(1001, 34),
    secondTextColIndex = 3,
  })
  if not hasJobs then return numDisplayed end

  -- Static defence needs the ship in a sector of its owner; the ship is not moved.
  local sector = GetComponentData(target.object, "sectorid")
  local inOwnSector = sector ~= nil and GetComponentData(ConvertStringTo64Bit(tostring(sector)), "owner") == target.owner
  local options, defaultJob = scpJobs.options(target.macro, target.owner, target.jobBelowQuota, not inOwnSector)
  -- The game refuses a ship its own job, so that one is not offered.
  local current = scpJobs.optionIdOf(target.job and target.job.id)
  for i = #options, 1, -1 do
    if options[i].id == current then table.remove(options, i) end
  end
  if defaultJob == current then defaultJob = options[1] and options[1].id or nil end
  if not isOptionOffered(options, target.jobPick) then target.jobPick = defaultJob end

  numDisplayed = scp.menuHelper.createCheckBoxOnLeft(rowGroup, true, numDisplayed, {
    checked       = target.jobAssign and #options > 0,
    active        = #options > 0,
    text          = ReadText(1972092427, 7210),
    mouseOverText = ReadText(1972092427, 7224),
    textColIndex  = 2,
    checkBoxColIndex = nil,
    textColor     = nil,
    fixed         = nil,
    onClick       = function(_, checked) scpSpawner.setEditData(checked, "jobAssign") end,
  })
  numDisplayed = scp.menuHelper.createCheckBoxOnLeft(rowGroup, true, numDisplayed, {
    checked       = target.jobBelowQuota,
    active        = true,
    text          = ReadText(1972092427, 7221),
    mouseOverText = ReadText(1972092427, 7222),
    textColIndex  = 2,
    checkBoxColIndex = nil,
    textColor     = nil,
    fixed         = nil,
    onClick       = function(_, checked) scpSpawner.setEditData(checked, "jobBelowQuota") end,
  })
  if #options == 0 then return numDisplayed end
  numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
    active           = target.jobAssign,
    dropDownData     = options,
    startOption      = target.jobPick,
    text             = ReadText(1972092427, 7212),
    textOverride     = "",
    onConfirmed      = function(_, id) scpSpawner.setEditData(id, "jobPick") end,
    textColIndex     = nil,
    dropDownColIndex = 3,
    dropDownSpan     = nil,
    textColor        = nil,
    fixed            = nil,
    isHeader         = nil,
  })
  return addGameJobRows(rowGroup, numDisplayed, scp, {
    job     = scpJobs.findJob(target.macro, target.owner, scpJobs.jobIdOf(target.jobPick)),
    owner   = target.owner,
    picks   = target,
    active  = target.jobAssign,
    set     = scpSpawner.setEditData,
    editing = true,
  })
end

function scpSpawner.createShipEditMenu(frameTable, numDisplayed, scp)
  local isV9 = scp.isV9
  local object = state.target.object
  local macro = state.target.macro or ""
  scpSpawner.initShips()

  local rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = addTargetInfoRow(rowGroup, numDisplayed, scp, object)

  if not state.target.isPlayerOwned then
    numDisplayed = addEditJobRows(frameTable, numDisplayed, scp)
    numDisplayed = scpCargo.addRows(frameTable, numDisplayed, scp, state.target.cargo, scpCargo.containerGroups(object))
    if not isV9 then
      frameTable:addEmptyRow(Helper.standardTextHeight / 2, { fixed = true })
    end
    return addEditButtons(frameTable, numDisplayed)
  end

  -- The ship itself is fixed: a target's macro may not even be in the spawnable ware list.
  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7200),
    fixed = nil,
  })
  rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
    active           = false,
    dropDownData     = fixedOption(macro, GetMacroData(macro, "name")),
    startOption      = macro,
    text             = nil,
    textOverride     = "",
    onConfirmed      = nil,
    textColIndex     = 1,
    dropDownColIndex = 1,
    dropDownSpan     = 12,
    textColor        = nil,
    fixed            = nil,
    isHeader         = nil,
  })

  -- Loadout is the one identified control that stays editable: picking another re-equips.
  local loadoutOptions = getShipLoadouts(macro)
  if state.target.loadout == nil then
    table.insert(loadoutOptions, 1, { id = "scpCustom", text = ReadText(1972092427, 7402), icon = "", displayremoveoption = false, active = false })
  end
  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1001, 7905),
    fixed = nil,
  })
  rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
    active           = true,
    dropDownData     = loadoutOptions,
    startOption      = state.target.newLoadout or "scpCustom",
    text             = nil,
    textOverride     = "",
    onConfirmed      = function(_, id) scpSpawner.setEditData(id, "loadout") end,
    textColIndex     = 1,
    dropDownColIndex = 1,
    dropDownSpan     = 12,
    textColor        = nil,
    fixed            = nil,
    isHeader         = nil,
  })

  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7006),
    fixed = nil,
  })
  rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = addRaceRow(rowGroup, numDisplayed, scp)

  -- Seeded on every render, like the crew-skill baselines, so it stays right after an apply.
  local crewCapacity, crewCurrent, crewCurrentMarines = scpCrewSize.seedInitial(state.crewSize, object)
  if crewCapacity > 0 then
    if not isV9 then
      frameTable:addEmptyRow(Helper.standardTextHeight / 2, { fixed = true })
    end
    rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
    numDisplayed = scpCrewSize.addRows(rowGroup, numDisplayed, scp, state.crewSize, crewCapacity, crewCurrent, crewCurrentMarines)
  end

  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7410),
    fixed = nil,
  })
  rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  if not isV9 then
    frameTable:addEmptyRow(Helper.standardTextHeight / 2, { fixed = true })
  end
  local crewData = scpCrew.collectShip(object)
  scpCrew.seedInitial(state.crew, crewData, scpCrew.shipCategories)
  numDisplayed = scpCrew.addShipRows(rowGroup, numDisplayed, scp, state.crew, crewData, true)
  numDisplayed = scpCrew.addAllSkillsRow(rowGroup, numDisplayed, scp, state.crew, true)

  numDisplayed = scpCargo.addRows(frameTable, numDisplayed, scp, state.target.cargo, scpCargo.containerGroups(object))

  if not isV9 then
    frameTable:addEmptyRow(Helper.standardTextHeight / 2, { fixed = true })
  end
  return addEditButtons(frameTable, numDisplayed)
end

---Read per draw: trade wares and storage modules can change while the station is loaded.
local function addStationCargoRows(frameTable, numDisplayed, scp, object)
  return scpCargo.addRows(frameTable, numDisplayed, scp, state.target.cargo, scpCargo.containerGroups(object), {
    wares     = scpCargo.stationWares(object),
    emptyText = ReadText(1001, 8315), -- No station storage
  })
end

function scpSpawner.createStationEditMenu(frameTable, numDisplayed, scp)
  local isV9 = scp.isV9
  local object = state.target.object

  local rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = addTargetInfoRow(rowGroup, numDisplayed, scp, object)

  if not state.target.isPlayerOwned then
    numDisplayed = addStationCargoRows(frameTable, numDisplayed, scp, object)
    if not isV9 then
      frameTable:addEmptyRow(Helper.standardTextHeight / 2, { fixed = true })
    end
    return addEditButtons(frameTable, numDisplayed)
  end
  scpSpawner.initStations()

  -- Modules cannot be rearranged from here, so both plan controls are display-only.
  local planText, planId = ReadText(1972092427, 7405), "scpUnknown"
  if state.target.plan then
    for _, plan in ipairs(planListFor(state.target.planType)) do
      if plan.id == state.target.plan then
        planText, planId = plan.text, plan.id
        break
      end
    end
    -- An installation the sweep did not list still names itself off its macro.
    if planId == "scpUnknown" and state.target.planType == "installation" then
      planText, planId = scpInstallations.getLabel(state.target.plan), state.target.plan
    end
  end
  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7101),
    fixed = nil,
  })
  rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
    active           = false,
    dropDownData     = fixedOption(state.target.planType or "scpUnknown", planTypeText(state.target.planType)),
    startOption      = state.target.planType or "scpUnknown",
    text             = nil,
    textOverride     = "",
    onConfirmed      = nil,
    textColIndex     = 1,
    dropDownColIndex = 1,
    dropDownSpan     = 12,
    textColor        = nil,
    fixed            = nil,
    isHeader         = nil,
  })
  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7100),
    fixed = nil,
  })
  rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
    active           = false,
    dropDownData     = fixedOption(planId, planText),
    startOption      = planId,
    text             = nil,
    textOverride     = "",
    onConfirmed      = nil,
    textColIndex     = 1,
    dropDownColIndex = 1,
    dropDownSpan     = 12,
    textColor        = nil,
    fixed            = nil,
    isHeader         = nil,
  })

  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7420),
    fixed = nil,
  })
  rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  if not isV9 then
    frameTable:addEmptyRow(Helper.standardTextHeight / 2, { fixed = true })
  end
  local crewData = scpCrew.collectStation(object)
  scpCrew.seedInitial(state.crew, crewData, scpCrew.stationCategories)
  numDisplayed = scpSpawner.addStationPostRows(rowGroup, numDisplayed, scp, object, crewData)
  numDisplayed = scpCrew.addStationRows(rowGroup, numDisplayed, scp, state.crew, crewData, true,
    { manager = state.target.addManager, trader = state.target.addTrader })
  numDisplayed = scpCrew.addAllSkillsRow(rowGroup, numDisplayed, scp, state.crew, true)

  rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scpWorkforce.addRows(rowGroup, numDisplayed, scp, state.workforce, object)

  numDisplayed = addStationCargoRows(frameTable, numDisplayed, scp, object)

  if not isV9 then
    frameTable:addEmptyRow(Helper.standardTextHeight / 2, { fixed = true })
  end
  return addEditButtons(frameTable, numDisplayed)
end

---The two "create this post" checkboxes. Each disappears once its post is filled; the trader's
---greys out on the live canequipships, the same gate vanilla's CreateShipDealerEntity applies.
function scpSpawner.addStationPostRows(rowGroup, numDisplayed, scp, object, crewData)
  if not crewData.manager.exists then
    numDisplayed = scp.menuHelper.createCheckBoxOnLeft(rowGroup, "edit_add_manager", numDisplayed, {
      active        = true,
      checked       = state.target.addManager,
      text          = ReadText(1972092427, 7421),
      mouseOverText = ReadText(1972092427, 7422),
      textColIndex  = 2,
      fixed         = true,
      onClick       = function(_, checked) scpSpawner.setEditData(checked, "addManager") end,
    })
  end
  local trader = GetComponentData(object, "shiptrader")
  if trader == nil or trader == 0 then
    local canEquip = GetComponentData(object, "canequipships") == true
    numDisplayed = scp.menuHelper.createCheckBoxOnLeft(rowGroup, "edit_add_trader", numDisplayed, {
      active        = canEquip,
      checked       = canEquip and state.target.addTrader,
      text          = ReadText(1972092427, 7423),
      mouseOverText = ReadText(1972092427, 7424),
      textColIndex  = 2,
      textColor     = canEquip and Color["text_normal"] or Color["text_inactive"],
      fixed         = true,
      onClick       = function(_, checked) scpSpawner.setEditData(checked, "addTrader") end,
    })
  end
  return numDisplayed
end

function scpSpawner.setEditData(id, dataType)
  if dataType == "loadout" then
    state.target.newLoadout = id
  elseif dataType == "addManager" then
    state.target.addManager = id
    -- The slider only writes on change, so a ticked box seeds a value itself.
    state.crew.targets.manager = id and (state.crew.targets.manager or 3) or nil
  elseif dataType == "addTrader" then
    state.target.addTrader = id
    state.crew.targets.trader = id and (state.crew.targets.trader or 3) or nil
  elseif dataType == "jobAssign" or dataType == "jobPick" or dataType == "jobBelowQuota"
      or dataType == "jobWing" or dataType == "jobWare" or dataType == "jobStation" then
    state.target[dataType] = id
  end
  menu.refreshInfoFrame()
end

function scpSpawner.createObjectMenu(frameTable, numDisplayed, consumableTypes, scp)
  local isV9 = scp.isV9
  local getConsumables = scp.helpers.getConsumables
  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7300),
    fixed = nil,
  })

  local rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
    active           = true,
    dropDownData     = consumableTypes,
    startOption      = state.object.consumableType,
    text             = ReadText(1001, 6400),
    textOverride     = "",
    onConfirmed      = function(_, id) scpSpawner.setObjectSpawnData(id, "type", getConsumables) end,
    textColIndex     = nil,
    dropDownColIndex = 7,
    dropDownSpan     = nil,
    textColor        = nil,
    fixed            = nil,
    isHeader         = nil,
  })

  local itemOptions = getConsumables(state.object.consumableType)
  if state.object.macro == nil and #itemOptions > 0 then
    state.object.macro = itemOptions[1].id
    state.object.name  = itemOptions[1].text
  end

  numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
    active           = #itemOptions > 0,
    dropDownData     = itemOptions,
    startOption      = state.object.macro,
    text             = ReadText(1001, 23),
    textOverride     = "",
    onConfirmed      = function(_, id) scpSpawner.setObjectSpawnData(id, "item", getConsumables) end,
    textColIndex     = nil,
    dropDownColIndex = 7,
    dropDownSpan     = nil,
    textColor        = nil,
    fixed            = nil,
    isHeader         = nil,
  })

  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7005),
    fixed = nil,
  })
  rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scp.menuHelper.createDropDown(rowGroup, true, numDisplayed, {
    active           = #state.factions > 1,
    dropDownData     = state.factions,
    startOption      = state.object.ownerId,
    text             = nil,
    textOverride     = "",
    onConfirmed      = function(_, id) scpSpawner.setObjectSpawnData(id, "faction", getConsumables) end,
    textColIndex     = 1,
    dropDownColIndex = 1,
    dropDownSpan     = 12,
    textColor        = nil,
    fixed            = nil,
    isHeader         = nil,
  })

  numDisplayed = scp.menuHelper.createTitle(frameTable, numDisplayed, {
    text  = ReadText(1972092427, 7007),
    fixed = nil,
  })
  rowGroup = isV9 and frameTable:addRowGroup({}) or frameTable
  numDisplayed = scp.menuHelper.createSliderRow(rowGroup, nil, numDisplayed, {
    text                = ReadText(1972092427, 7301),
    mouseOverText       = ReadText(1972092427, 7302),
    startValue          = state.object.numPerRow,
    onSliderChanged     = function(_, value) state.object.numPerRow = value end,
    onSliderConfirm     = nil,
    onSliderActivated   = nil,
    onSliderDeactivated = nil,
    min                 = nil,
    max                 = nil,
    step                = nil,
    textColIndex        = nil,
    sliderColIndex      = 7,
    sliderSpan          = nil,
    textColor           = nil,
  })
  numDisplayed = scp.menuHelper.createSliderRow(rowGroup, nil, numDisplayed, {
    text                = ReadText(1972092427, 7303),
    mouseOverText       = ReadText(1972092427, 7304),
    startValue          = state.object["rows"],
    onSliderChanged     = function(_, value) state.object["rows"] = value end,
    onSliderConfirm     = nil,
    onSliderActivated   = nil,
    onSliderDeactivated = nil,
    min                 = nil,
    max                 = nil,
    step                = nil,
    textColIndex        = nil,
    sliderColIndex      = 7,
    sliderSpan          = nil,
    textColor           = nil,
  })
  numDisplayed = scp.menuHelper.createSliderRow(rowGroup, nil, numDisplayed, {
    text                = ReadText(1972092427, 7305),
    mouseOverText       = ReadText(1972092427, 7306),
    startValue          = state.object["spacing"],
    onSliderChanged     = function(_, value) state.object["spacing"] = value end,
    onSliderConfirm     = nil,
    onSliderActivated   = nil,
    onSliderDeactivated = nil,
    min                 = 100,
    max                 = 100000,
    step                = 100,
    textColIndex        = nil,
    sliderColIndex      = 7,
    sliderSpan          = nil,
    textColor           = nil,
  })
  numDisplayed = scp.menuHelper.createSliderRow(rowGroup, nil, numDisplayed, {
    text                = ReadText(1972092427, 7307),
    mouseOverText       = ReadText(1972092427, 7308),
    startValue          = state.object.layers,
    onSliderChanged     = function(_, value) state.object.layers = value end,
    onSliderConfirm     = nil,
    onSliderActivated   = nil,
    onSliderDeactivated = nil,
    min                 = nil,
    max                 = nil,
    step                = nil,
    textColIndex        = nil,
    sliderColIndex      = 7,
    sliderSpan          = nil,
    textColor           = nil,
  })
  numDisplayed = scp.menuHelper.createSliderRow(rowGroup, nil, numDisplayed, {
    text                = ReadText(1972092427, 7309),
    mouseOverText       = ReadText(1972092427, 7310),
    startValue          = state.object.height,
    onSliderChanged     = function(_, value) state.object.height = value end,
    onSliderConfirm     = nil,
    onSliderActivated   = nil,
    onSliderDeactivated = nil,
    min                 = -50000,
    max                 = 50000,
    step                = 100,
    fromCenter          = true,
    textColIndex        = nil,
    sliderColIndex      = 7,
    sliderSpan          = nil,
    textColor           = nil,
  })

  return numDisplayed
end

scpSpawner.state = state

-- *** Spawn action functions (called from safe_cheat_panel luaActions) ***

---What MD carries for a game job, and the sector to spawn in when it is not the clicked one; nil when it cannot be served.
local function jobRequest(ship, ownerId, jobId)
  local sel = state.ships_sel
  local job = scpJobs.findJob(ship, ownerId, jobId)
  if job == nil then
    scpSpawner.scp.warning(string.format("Spawn: job %s not offered for %s owned by %s, nothing spawned", jobId, tostring(ship), tostring(ownerId)))
    return nil
  end
  local request = { id = job.id, wing = (job.wing ~= nil and sel.jobWing) or nil }
  local ware = scpJobs.pick(scpJobs.wareOptions(job), sel.jobWare)
  if ware ~= nil and ware ~= scpJobs.ALL_WARES then request.ware = ware end
  local sector = nil
  if job.request == "station" then
    local station = scpJobs.pick(scpJobs.ownerStations(ownerId), sel.jobStation)
    if station == nil then
      scpSpawner.scp.warning(string.format("Spawn: job %s needs a station of %s, none left, nothing spawned", job.id, tostring(ownerId)))
      return nil
    end
    request.station = ConvertStringToLuaID(station)
  elseif job.request == "sector" then
    local picked = scpJobs.pick(scpJobs.ownerSectors(ownerId), sel.jobSector)
    if picked == nil then
      scpSpawner.scp.warning(string.format("Spawn: job %s needs a sector of %s, none left, nothing spawned", job.id, tostring(ownerId)))
      return nil
    end
    if ConvertStringTo64Bit(picked) ~= ConvertStringTo64Bit(tostring(interactMenu.offsetcomponent)) then
      sector = ConvertStringToLuaID(picked)
    end
  end
  return request, sector
end

function scpSpawner.spawnShip(ship, loadout, ownerId, ownerRace, rows, numPerRow, loadoutFaction, assignPurpose, purpose)
  local jobId = (ownerId ~= "player" and assignPurpose) and scpJobs.jobIdOf(purpose) or nil
  local job, jobSector = nil, nil
  if jobId ~= nil then
    job, jobSector = jobRequest(ship, ownerId, jobId)
    if job == nil then
      scpHelpers.interactMenuFinishAction()
      return
    end
  end
  -- A laser tower's gun and engine carry no ware, so a preset built from the ware pool leaves it unarmed.
  local isLaserTower = GetMacroData(ship, "shiptype") == "lasertower"
  if isLaserTower and (loadout == "scpDefaultLow" or loadout == "scpDefaultMedium" or loadout == "scpDefaultHigh") then
    scpHelpers.debug(string.format("Spawn: %s is a laser tower, preset %s replaced by its hull default", ship, loadout))
    loadout = "scpDefaultFull"
  end
  local preset, crew = scpSpawner.PresetAndCrewForSpawnShip(ship, loadout)
  -- MD reconciles the ship against these counts instead of adding to what the loadout left.
  -- A macro with no crew berths sends neither key, so MD leaves its crew alone.
  local crewCapacity = scpCrewSize.getMacroCapacity(ship)
  if crewCapacity > 0 then
    crew.marines, crew.service = select(2, scpCrewSize.targets(state.crewSize, crewCapacity))
  end
  -- Must match the faction MD creates the ship under, so both sides judge equipment alike.
  local spawnFaction = (preset > 0 and loadoutFaction) or ownerId
  -- Player-owned ships stay under direct player control; never auto-assign them a job.
  local purposeOrderId = (ownerId ~= "player" and assignPurpose and not isLaserTower) and getShipPurposeOrderId(purpose) or nil
  local mdLoadout, equipment, fillFlags = loadoutRequest(ship, loadout, preset, spawnFaction)
  local data = {
    ship = ship,
    loadout = mdLoadout,
    crew = crew,
    preset = preset,
    -- Candidates for slots the faction pool cannot reach or a hull default left free; nil for a named loadout.
    equipment = equipment,
    -- Which categories the fill pass may apply to; a full one must be left as the default left it.
    fillFlags = fillFlags,
    offsetComponent = ConvertStringToLuaID(tostring(interactMenu.offsetcomponent)),
    ownerId = ownerId,
    ownerRace = ownerRace,
    loadoutFaction = loadoutFaction,
    purposeOrderId = purposeOrderId,
    job = job,
    jobSector = jobSector,
    isLaserTower = isLaserTower or nil,
    -- Absent unless the checkbox is on, so an untouched spawn keeps the preset's ranges.
    crewSkills = state.crew.enabled and scpCrew.pickCategories(state.crew, scpCrew.shipCategories) or nil,
    allSkills = state.crew.enabled and state.crew.allSkills or false,
    position = {
      x = interactMenu.offset.x,
      y = interactMenu.offset.y,
      z = interactMenu.offset.z
    },
    rows = rows,
    numPerRow = numPerRow,
    cargo = scpCargo.getFittedChange(state.cargo, scpCargo.macroGroups(ship)),
  }
  scpSpawner.scp.debug("Spawn: " .. tostring(ship) .. " x" .. tostring(rows * numPerRow)
    .. ", cargo " .. scpCargo.describe(data.cargo)
    .. " for " .. tostring(ownerId) .. "/" .. tostring(ownerRace)
    .. ", loadout " .. tostring(loadout) .. " sent as " .. tostring(mdLoadout)
    .. ", preset " .. tostring(preset)
    .. ", experienced crew " .. tostring(crew.hasCrewExperience)
    .. ", marines " .. tostring(crew.marines) .. ", service " .. tostring(crew.service)
    .. ", equipment " .. describePlan(equipment)
    .. ", fill " .. describeFlags(fillFlags)
    .. ", order " .. tostring(purposeOrderId)
    .. ", game job " .. tostring(jobId)
    .. (job and (", wing " .. tostring(job.wing) .. ", ware " .. tostring(job.ware) .. ", station " .. tostring(job.station)
      .. ", other sector " .. tostring(jobSector)) or ""))
  AddUITriggeredEvent("scp_main", "scp_spawn_ship", data)
  scpHelpers.interactMenuFinishAction()
end

function scpSpawner.spawnStation(stationName, constructionPlan, ownerId)
  -- An installation travels as a macro instead, and MD builds it with no constructionplan.
  local isInstallation = state.station.planType == "installation"
  local isInGamePlan = state.station.planType == "inGame"
  local data = {
    name = stationName,
    offsetComponent = ConvertStringToLuaID(tostring(interactMenu.offsetcomponent)),
    constructionPlan = (not isInstallation) and constructionPlan or nil,
    stationMacro = isInstallation and constructionPlan or nil,
    -- MD matches the entries against the stations library to pick the base macro.
    planMacros = isInGamePlan and scpIdentify.planMacrosInOrder(constructionPlan) or nil,
    loadoutLevel = isInGamePlan and stationLoadoutLevel(state.station.loadout) or nil,
    ownerId = ownerId,
    -- Vanilla withholds both posts from player-owned stations; these two put them back.
    addManager = ownerId == "player" and state.station.addManager or false,
    addTrader = ownerId == "player" and state.station.addTrader or false,
    crewSkills = (ownerId == "player" and state.crew.enabled) and scpCrew.pickCategories(state.crew, scpSpawner.getStationSpawnCategories()) or nil,
    allSkills = (ownerId == "player" and state.crew.enabled) and state.crew.allSkills or false,
    workforce = ownerId == "player" and scpWorkforce.getChange(state.workforce) or nil,
    position = {
      x = interactMenu.offset.x,
      y = interactMenu.offset.y,
      z = interactMenu.offset.z
    }
  }
  AddUITriggeredEvent("scp_main", "scp_spawn_station", data)
  scpHelpers.interactMenuFinishAction()
end

function scpSpawner.fixStation()
  local data = {
    station = ConvertStringToLuaID(tostring(interactMenu.componentSlot.component)),
  }
  AddUITriggeredEvent("scp_main", "scp_fix_station", data)
  scpHelpers.interactMenuFinishAction()
end

function scpSpawner.spawnObject(macro, rows, numPerRow, spacing, ownerId, layers, height)
  macro = macro or "eq_arg_satellite_02_macro"
  rows = rows or 1
  numPerRow = numPerRow or 1
  spacing = spacing or 500
  ownerId = ownerId or "player"
  layers = layers or 1
  height = height or 0
  local baseX = interactMenu.offset.x - (numPerRow - 1) * spacing / 2
  local baseY = interactMenu.offset.y + height - (layers - 1) * spacing / 2
  local baseZ = interactMenu.offset.z + (rows - 1) * spacing / 2
  -- The engine call creates a laser tower with no pilot and no order; MD mans the ones listed here.
  local isLaserTower = IsMacroClass(macro, "ship") and GetMacroData(macro, "shiptype") == "lasertower"
  local towers = {}
  local spawned = 0
  for layer = 0, layers - 1 do
    for row = 0, rows - 1 do
      for col = 0, numPerRow - 1 do
        local pos = ffi.new("UIPosRot", {
          x = baseX + col * spacing,
          y = baseY + layer * spacing,
          z = baseZ - row * spacing,
          yaw = interactMenu.offset.yaw,
          pitch = interactMenu.offset.pitch,
          roll = interactMenu.offset.roll
        })
        local object = C.SpawnObjectAtPos2(macro, interactMenu.offsetcomponent, pos, ownerId)
        if object ~= 0 then
          C.SetObjectForcedRadarVisible(object, true)
          spawned = spawned + 1
          if isLaserTower then
            towers[#towers + 1] = ConvertStringToLuaID(tostring(object))
          end
        end
      end
    end
  end
  if #towers > 0 then
    AddUITriggeredEvent("scp_main", "scp_man_laser_towers", { towers = towers })
  end
  scpSpawner.scp.debug("Spawn object: " .. tostring(macro) .. " x" .. spawned .. " of " .. (rows * numPerRow * layers)
    .. ", grid " .. numPerRow .. "x" .. rows .. "x" .. layers .. ", spacing " .. spacing .. ", height " .. height
    .. ", laser towers sent to MD " .. #towers)
  scpHelpers.interactMenuFinishAction()
end

Register_Require_Response("extensions.safe_cheat_panel.ui.scp_spawner", scpSpawner)
return scpSpawner
