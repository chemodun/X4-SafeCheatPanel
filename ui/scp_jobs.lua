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
      local name, idcode, realclassid, sector, isDefence = GetComponentData(id, "name", "idcode", "realclassid", "sectorid", "isdefencestation")
      -- A defence platform neither trades nor takes mined wares.
      if Helper.isComponentClass(realclassid, "station") and not isDefence then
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
        list[#list + 1] = option(tostring(id), tostring(GetComponentData(id, "name")))
      end
    end
    table.sort(list, sortText)
    data.sectors = list
  end
  return data.sectors
end

---The jobs the hull fits for the owner that the panel can fill: request-only jobs need a station or sector of the owner.
local function jobsFor(macro, owner)
  if not scpJobs.available() then return {} end
  local key = tostring(macro) .. "|" .. tostring(owner)
  if jobCache.key == key then return jobCache.jobs end
  local list, reason = ExtraUI.GetShipJobs(macro, owner)
  if list == nil then
    scpJobs.scp.debug("Jobs: none listed for " .. tostring(macro) .. " owned by " .. tostring(owner) .. ": " .. tostring(reason))
    return {}
  end
  local jobs = {}
  for _, job in ipairs(list) do
    -- A job without a text name (EUA then answers its id) is not offered.
    local named = job.name ~= nil and job.name ~= "" and job.name ~= job.id
    local offered = job.request == nil
    if job.request == "station" then
      offered = #scpJobs.ownerStations(owner) > 0
    elseif job.request == "sector" then
      offered = #scpJobs.ownerSectors(owner) > 0
    end
    if named and offered then jobs[#jobs + 1] = job end
  end
  scpJobs.scp.trace(string.format("Jobs: %d of %d listed for %s owned by %s", #jobs, #list, tostring(macro), tostring(owner)))
  jobCache = { key = key, jobs = jobs }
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
  if job.active == false then
    lines[#lines + 1] = ReadText(1001, 12208)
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
function scpJobs.options(macro, owner, belowQuota)
  local options = {}
  local best, bestQuota = nil, 0
  for _, job in ipairs(jobsFor(macro, owner)) do
    if not belowQuota or job.request ~= nil or (job.ships or 0) < (job.quota or 0) then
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
