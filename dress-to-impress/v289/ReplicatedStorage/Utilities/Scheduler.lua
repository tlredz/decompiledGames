local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Scheduler = {}
Scheduler.__index = Scheduler

local function GenerateJobId() -- 4 equivalent calls inferred from this helper
	return HttpService:GenerateGUID(false)
end

local function NowUnix() -- 5 equivalent calls inferred from this helper
	return DateTime.now().UnixTimestamp
end

local function AlignedNextUnix(p: number, p2: number, p3: number) -- 2 equivalent calls inferred from this helper
	return p + (math.floor(math.max(0, p3 - p) / p2) + 1) * p2
end

local function NextDailyUTCUnix(dailyHour: number, dailyMinute: number, p: number, p2: number) -- 2 equivalent calls inferred from this helper
	local universalTime = DateTime.fromUnixTimestamp(p2):ToUniversalTime()
	local unixTimestamp = DateTime.fromUniversalTime(
		universalTime.Year,
		universalTime.Month,
		universalTime.Day,
		dailyHour,
		dailyMinute,
		p
	).UnixTimestamp

	if p2 < unixTimestamp then
		return unixTimestamp
	end

	return unixTimestamp + 86400
end

function Scheduler.new(value: number?)
	local self = setmetatable({}, Scheduler)
	self._jobs = {}
	self._running = false
	self._connection = nil
	self._accumulatorSeconds = 0
	self._tickResolutionSeconds = value or 0.25
	return self
end

function Scheduler:_Heartbeat(p: number)
	self._accumulatorSeconds += p

	if self._accumulatorSeconds < self._tickResolutionSeconds then
		return
	end

	self._accumulatorSeconds = 0

	if not self._running then
		return
	end

	local unixTimestamp = NowUnix() -- inferred equivalent call

	for _, job in pairs(self._jobs) do
		if job.cancelled or job.paused or not (job.nextFireUnix <= unixTimestamp) then
			continue
		end

		job.runCount += 1

		if job.intervalSeconds == nil then
			job.cancelled = true
		elseif job.dailyHour == nil then
			if job.isAligned then
				job.nextFireUnix = AlignedNextUnix(job.referenceUnix or 0, job.intervalSeconds, unixTimestamp) -- inferred equivalent call
				print("Next aligned fire at: ", job.nextFireUnix - NowUnix()) -- inferred equivalent call
			else
				job.nextFireUnix = unixTimestamp + job.intervalSeconds
			end
		else
			job.nextFireUnix = NextDailyUTCUnix( -- inferred equivalent call
				job.dailyHour,
				job.dailyMinute or 0,
				job.dailySecond or 0,
				unixTimestamp
			)
		end

		job:callback(unixTimestamp)
	end
end

function Scheduler:Start()
	if self._running then
		return
	end

	self._running = true
	self._connection = RunService.Heartbeat:Connect(function(dt: number)
		self:_Heartbeat(dt)
	end)
end

function Scheduler:Stop()
	if not self._running then
		return
	end

	self._running = false

	if self._connection ~= nil then
		self._connection:Disconnect()
		self._connection = nil
	end
end

function Scheduler:ScheduleEvery(intervalSeconds: number, callback)
	assert(intervalSeconds > 0, "everySeconds must be > 0")
	local jobId = GenerateJobId() -- inferred equivalent call
	local v = {
		jobId = jobId,
		callback = callback,
		runCount = 0,
		nextFireUnix = NowUnix() + intervalSeconds, -- inferred equivalent call
		paused = false,
		cancelled = false,
		intervalSeconds = intervalSeconds,
		isAligned = false,
		referenceUnix = nil,
		dailyHour = nil,
		dailyMinute = nil,
		dailySecond = nil
	}
	self._jobs[jobId] = v
	return jobId
end

function Scheduler:ScheduleAligned(intervalSeconds: number, referenceUnix: number, callback, flag: boolean)
	assert(intervalSeconds > 0, "everySeconds must be > 0")
	local jobId = GenerateJobId() -- inferred equivalent call
	local unixTimestamp = NowUnix() -- inferred equivalent call
	local v = {
		jobId = jobId,
		callback = callback,
		runCount = 0,
		nextFireUnix = AlignedNextUnix(referenceUnix, intervalSeconds, unixTimestamp), -- inferred equivalent call
		paused = false,
		cancelled = false,
		intervalSeconds = intervalSeconds,
		isAligned = true,
		referenceUnix = referenceUnix,
		dailyHour = nil,
		dailyMinute = nil,
		dailySecond = nil
	}
	self._jobs[jobId] = v

	if flag then
		v:callback(unixTimestamp)
	end

	return jobId
end

function Scheduler:ScheduleDailyUTC(dailyHour: number, dailyMinute: number, value: number?, callback)
	local dailySecond = value or 0
	local jobId = GenerateJobId() -- inferred equivalent call
	local v = {
		jobId = jobId,
		callback = callback,
		runCount = 0,
		nextFireUnix = NextDailyUTCUnix(dailyHour, dailyMinute, dailySecond, NowUnix()), -- inferred equivalent call
		paused = false,
		cancelled = false,
		intervalSeconds = 86400,
		isAligned = false,
		referenceUnix = nil,
		dailyHour = dailyHour,
		dailyMinute = dailyMinute,
		dailySecond = dailySecond
	}
	self._jobs[jobId] = v
	return jobId
end

function Scheduler:ScheduleAt(nextFireUnix: number, callback)
	local jobId = GenerateJobId() -- inferred equivalent call
	self._jobs[jobId] = {
		jobId = jobId,
		callback = callback,
		runCount = 0,
		nextFireUnix = nextFireUnix,
		paused = false,
		cancelled = false,
		intervalSeconds = nil,
		isAligned = false,
		referenceUnix = nil,
		dailyHour = nil,
		dailyMinute = nil,
		dailySecond = nil
	}
	return jobId
end

function Scheduler:Pause(p: string)
	local job = self._jobs[p]

	if job ~= nil then
		job.paused = true
	end
end

function Scheduler:Resume(p: string)
	local job = self._jobs[p]

	if job ~= nil then
		job.paused = false
	end
end

function Scheduler:Cancel(p: string)
	local job = self._jobs[p]

	if job ~= nil then
		job.cancelled = true
	end
end

function Scheduler:Get(p: string)
	return self._jobs[p]
end

function Scheduler:GetAll()
	local jobs = {}

	for _, job in pairs(self._jobs) do
		table.insert(jobs, job)
	end

	return jobs
end

return Scheduler