local ffi = require("ffi")
local C = ffi.C

ffi.cdef [[
	typedef uint64_t UniverseID;
	uint32_t GetNumSectorsByOwner(const char* factionid);
	uint32_t GetSectorsByOwner(UniverseID* result, uint32_t resultlen, const char* factionid);
]]

-- Game jobs for spawned ships, through the optional Extra UI API.
local scpJobs = {}

local OPTION_PREFIX = "scpJob:"
scpJobs.ALL_WARES = "scpAllWares"

local jobCache = {}
local ownerCache = {}
-- The batch MD is reporting: begin, station, ships, end arrive in this order.
---@type table|nil
local batch = nil

function scpJobs.join(scp)
  scpJobs.scp = scp
end

local function sortText(a, b)
  return a.text < b.text
end

local function option(id, text, mouseOverText)
  return { id = id, text = text, active = true, icon = "", displayremoveoption = false, mouseovertext = mouseOverText or "" }
end

function scpJobs.available()
  local eua = ExtraUI
  if type(eua) ~= "table" or type(eua.GetShipJobs) ~= "function" or type(eua.AssignShipJob) ~= "function" then
    return false
  end
  return select(12, eua.Available()) == true
end

function scpJobs.reset()
  jobCache = {}
  ownerCache = {}
end

function scpJobs.optionIdOf(jobId)
  return jobId and (OPTION_PREFIX .. jobId) or nil
end

function scpJobs.jobIdOf(optionId)
  if type(optionId) ~= "string" or optionId:sub(1, #OPTION_PREFIX) ~= OPTION_PREFIX then return nil end
  return optionId:sub(#OPTION_PREFIX + 1)
end

local function ownerData(owner)
  if ownerCache.owner ~= owner then
    ownerCache = { owner = owner }
  end
  return ownerCache
end

function scpJobs.ownerStations(owner)
  local data = ownerData(owner)
  if data.stations == nil then
    local list = {}
    for _, station in ipairs(GetContainedStationsByOwner(owner) or {}) do
      local id = ConvertStringTo64Bit(tostring(station))
      local name, idcode, realclassid, sector, isDefence, isKnown = GetComponentData(id, "name", "idcode", "realclassid", "sectorid", "isdefencestation", "isknown")
      -- A defence platform neither trades nor takes mined wares.
      if isKnown and Helper.isComponentClass(realclassid, "station") and not isDefence then
        local sectorName = sector and GetComponentData(ConvertStringTo64Bit(tostring(sector)), "name") or ""
        list[#list + 1] = option(tostring(id), string.format("%s (%s) - %s", tostring(name), tostring(idcode), tostring(sectorName)))
      end
    end
    table.sort(list, sortText)
    data.stations = list
  end
  return data.stations
end

function scpJobs.ownerSectors(owner)
  local data = ownerData(owner)
  if data.sectors == nil then
    local list = {}
    local n = tonumber(C.GetNumSectorsByOwner(owner))
    if n > 0 then
      local buf = ffi.new("UniverseID[?]", n)
      n = tonumber(C.GetSectorsByOwner(buf, n, owner))
      for i = 0, n - 1 do
        local id = ConvertStringTo64Bit(tostring(buf[i]))
        local name, isKnown = GetComponentData(id, "name", "isknown")
        if isKnown then
          list[#list + 1] = option(tostring(id), tostring(name))
        end
      end
    end
    table.sort(list, sortText)
    data.sectors = list
  end
  return data.sectors
end

---Known stations and sectors change at any time: the spawner calls this once per draw.
function scpJobs.refreshOwners()
  ownerCache = {}
end

---The jobs the hull fits for the owner that the panel can fill: request-only jobs need a known station or sector of the owner.
local function jobsFor(macro, owner)
  if not scpJobs.available() then return {} end
  local key = tostring(macro) .. "|" .. tostring(owner)
  if jobCache.key ~= key then
    local list, reason = ExtraUI.GetShipJobs(macro, owner)
    if list == nil then
      scpJobs.scp.debug("Jobs: none listed for " .. tostring(macro) .. " owned by " .. tostring(owner) .. ": " .. tostring(reason))
      return {}
    end
    local running = {}
    for _, job in ipairs(list) do
      -- Not offered: a job without a text name (EUA then answers its id) or one the game is not running.
      local named = job.name ~= nil and job.name ~= "" and job.name ~= job.id
      if named and job.active ~= false then running[#running + 1] = job end
    end
    scpJobs.scp.trace(string.format("Jobs: %d of %d listed for %s owned by %s", #running, #list, tostring(macro), tostring(owner)))
    jobCache = { key = key, jobs = running }
  end
  -- The job list is kept; what the player knows is asked again on every call.
  local jobs = {}
  for _, job in ipairs(jobCache.jobs) do
    local offered = true
    if job.request == "station" then
      offered = #scpJobs.ownerStations(owner) > 0
    elseif job.request == "sector" then
      offered = #scpJobs.ownerSectors(owner) > 0
    end
    if offered then jobs[#jobs + 1] = job end
  end
  return jobs
end

function scpJobs.findJob(macro, owner, jobId)
  if jobId == nil then return nil end
  for _, job in ipairs(jobsFor(macro, owner)) do
    if job.id == jobId then return job end
  end
  return nil
end

local function wingLines(job)
  local lines = { ReadText(1001, 1503) .. ReadText(1001, 120) }
  for _, entry in ipairs(job.wing or {}) do
    lines[#lines + 1] = string.format("%d x %s", entry.amount or 0, tostring(entry.name or entry.job))
  end
  return table.concat(lines, "\n")
end

function scpJobs.wingText(job)
  return (job and job.wing) and wingLines(job) or ""
end

local function describeJob(job)
  local lines = {}
  if job.request == nil then
    lines[1] = string.format(ReadText(1972092427, 7215), job.ships or 0, job.quota or 0, job.maxquota or 0)
  else
    lines[1] = string.format(ReadText(1972092427, 7216), job.ships or 0)
  end
  if job.wing then
    lines[#lines + 1] = wingLines(job)
  end
  return table.concat(lines, "\n")
end

function scpJobs.hasJobs(macro, owner)
  return #jobsFor(macro, owner) > 0
end

---Dropdown entries for the jobs, and the one to preselect: the largest quota the game fills itself.
---belowQuota keeps the quota jobs with fewer ships than their quota; request-only jobs have none and stay.
---noSectorJobs drops the static defence jobs, for a ship outside its owner's sectors.
function scpJobs.options(macro, owner, belowQuota, noSectorJobs)
  local options = {}
  local best, bestQuota = nil, 0
  for _, job in ipairs(jobsFor(macro, owner)) do
    local fits = not (noSectorJobs and job.request == "sector")
    if fits and (not belowQuota or job.request ~= nil or (job.ships or 0) < (job.quota or 0)) then
      local entry = option(OPTION_PREFIX .. job.id, string.format("%s [%s]", job.name, job.id), describeJob(job))
      options[#options + 1] = entry
      if job.request == nil and (job.quota or 0) > bestQuota then
        best, bestQuota = entry, job.quota
      end
    end
  end
  table.sort(options, sortText)
  best = best or options[1]
  return options, best and best.id or nil
end

function scpJobs.wareOptions(job)
  local options = {}
  if job == nil or job.wares == nil or #job.wares < 2 then return options end
  for _, ware in ipairs(job.wares) do
    options[#options + 1] = option(ware, tostring(GetWareData(ware, "name") or ware))
  end
  table.sort(options, sortText)
  table.insert(options, 1, option(scpJobs.ALL_WARES, ReadText(1001, 2963)))
  return options
end

---The stored pick when the list still offers it, else the list's first entry.
function scpJobs.pick(options, current)
  for _, entry in ipairs(options) do
    if entry.id == current then return current end
  end
  return options[1] and options[1].id or nil
end

-- *** MD reports the spawned ships; each is made a ship of the job ***

local function shipName(ship)
  local name, idcode = GetComponentData(ship, "name", "idcode")
  return string.format("%s (%s)", tostring(name), tostring(idcode))
end

---The job a ship works for, read from its script properties: { id, name }, or nil.
function scpJobs.currentJob(ship)
  if not scpJobs.available() or type(ExtraUI.RunScriptAction) ~= "function" then return nil end
  local R, object = ExtraUI.ScriptResult, ExtraUI.ScriptObject(ship)
  local ok, result = ExtraUI.RunScriptAction("set_value", { name = R, exact = { "if %1.isjobship then %1.job else ''", object } })
  local id = ok and result and result.name or nil
  if type(id) ~= "string" or id == "" then return nil end
  local okName, named = ExtraUI.RunScriptAction("set_value", { name = R, exact = { "%1.jobname", object } })
  local name = okName and named and named.name or nil
  return { id = id, name = (type(name) == "string" and name ~= "") and name or id }
end

---Moves an existing ship to a job; true when the game took it.
function scpJobs.assignShip(ship, jobId, options)
  if not scpJobs.available() then return false end
  local name = shipName(ship)
  local done, wing, warnings = ExtraUI.AssignShipJob(ship, jobId, options)
  jobCache = {}
  if not done then
    scpJobs.scp.warning(string.format("Job %s refused for %s: %s", jobId, name, tostring(wing)))
    return false
  end
  scpJobs.scp.debug(string.format("Job %s: %s bound, wing %d, ware %s, station %s",
    jobId, name, #(wing or {}), tostring(options and options.ware), tostring(options and options.station)))
  for _, warning in ipairs(warnings or {}) do
    scpJobs.scp.warning(string.format("Job %s: %s: %s", jobId, name, tostring(warning)))
  end
  return true
end

function scpJobs.onBegin(_, param)
  local jobId, wing, ware = tostring(param):match("^([%w_]+);([01]);([%w_]*)$")
  batch = { job = jobId, wing = wing == "1", ware = (ware ~= nil and ware ~= "") and ware or nil, ships = {} }
end

function scpJobs.onStation(_, station)
  if batch ~= nil then batch.station = station end
end

function scpJobs.onShip(_, ship)
  if batch ~= nil then batch.ships[#batch.ships + 1] = ship end
end

function scpJobs.onEnd()
  local run = batch
  batch = nil
  if run == nil then return end
  -- The job's ship counts change.
  jobCache = {}
  if run.job == nil then
    scpJobs.scp.warning("Job: MD reported ships without a readable job")
    return
  end
  if not scpJobs.available() then
    scpJobs.scp.warning(string.format("Job %s: Extra UI API job ships unavailable, %d ships stay as spawned", run.job, #run.ships))
    return
  end
  local options = { wing = run.wing or nil, ware = run.ware, station = run.station }
  local bound, escorts = 0, 0
  for _, ship in ipairs(run.ships) do
    local name = shipName(ship)
    local done, wing, warnings = ExtraUI.AssignShipJob(ship, run.job, options)
    if done then
      bound = bound + 1
      escorts = escorts + #(wing or {})
      scpJobs.scp.debug(string.format("Job %s: %s bound, wing %d", run.job, name, #(wing or {})))
      for _, warning in ipairs(warnings or {}) do
        scpJobs.scp.warning(string.format("Job %s: %s: %s", run.job, name, tostring(warning)))
      end
    else
      scpJobs.scp.warning(string.format("Job %s refused for %s: %s", run.job, name, tostring(wing)))
    end
  end
  scpJobs.scp.debug(string.format("Job %s: %d of %d ships bound, %d wing ships, wing %s, ware %s, station %s",
    run.job, bound, #run.ships, escorts, tostring(run.wing), tostring(run.ware), tostring(run.station)))
end

function scpJobs.init()
  RegisterEvent("scp_main.jobShipsBegin", scpJobs.onBegin)
  RegisterEvent("scp_main.jobShipsStation", scpJobs.onStation)
  RegisterEvent("scp_main.jobShip", scpJobs.onShip)
  RegisterEvent("scp_main.jobShipsEnd", scpJobs.onEnd)
end

Register_Require_Response("extensions.safe_cheat_panel.ui.scp_jobs", scpJobs)
return scpJobs
