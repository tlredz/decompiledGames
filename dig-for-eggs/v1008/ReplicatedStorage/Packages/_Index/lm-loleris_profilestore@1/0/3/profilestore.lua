local v = 300
local v2 = 10
local v3 = 5
local v4 = 40
local v5 = 630
local v6 = 120
local v7 = 5
local v8 = 120
local v9 = 120
local v10 = 1000
local thread = nil

local function AcquireRunnerThreadAndCallEventHandler(callback, ...)
	local v11 = thread
	thread = nil
	callback(...)
	thread = v11
end

local function RunEventHandlerInFreeThread(...)
	AcquireRunnerThreadAndCallEventHandler(...)

	while true do
		AcquireRunnerThreadAndCallEventHandler(coroutine.yield())
	end
end

local class = {}
class.__index = class
local class2 = {}
class2.__index = class2

function class:Disconnect()
	if self.is_connected == false then
		return
	end

	local signal = self.signal
	self.is_connected = false
	signal.listener_count -= 1

	if signal.head == self then
		signal.head = self.next
		return
	end

	local head = signal.head

	while head ~= nil and head.next ~= self do
		head = head.next
	end

	if head ~= nil then
		head.next = self.next
	end
end

function class2.New()
	local v11 = { head = nil, listener_count = 0 }
	setmetatable(v11, class2)
	return v11
end

function class2:Connect(listener)
	if type(listener) ~= "function" then
		error(`[{script.Name}]: "listener" must be a function; Received {typeof(listener)}`)
	end

	local head = { listener = listener, signal = self, next = self.head, is_connected = true }
	setmetatable(head, class)
	self.head = head
	self.listener_count += 1
	return head
end

function class2.GetListenerCount(p)
	return p.listener_count
end

function class2:Fire(...)
	local head = self.head

	while head ~= nil do
		if head.is_connected == true then
			if not thread then
				thread = coroutine.create(RunEventHandlerInFreeThread)
			end

			task.spawn(thread, head.listener, ...)
		end

		head = head.next
	end
end

function class2:Wait()
	local thread2 = coroutine.running()
	local connection = nil
	connection = self:Connect(function(...)
		connection:Disconnect()
		task.spawn(thread2, ...)
	end)
	return coroutine.yield()
end

local frozen = table.freeze({ New = class2.New })
local activeSessionCheck = {}
local autoSaveList = {}
local nows = {}
local DataStoreService = game:GetService("DataStoreService")
local MessagingService = game:GetService("MessagingService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local PlaceId = game.PlaceId
local JobId = game.JobId
local v11 = 1
local now = os.clock()
local count = 0
local activeProfileLoadJobs = 0
local activeProfileSaveJobs = 0
local now2 = 0
local isStudio = RunService:IsStudio()
local v12 = "NotReady"
local mockStore = {}
local userMockStore = {}
local v13 = false
local onError = frozen.New()
local onOverwrite = frozen.New()
local updateQueue = {}

local function WaitInUpdateQueue(p)
	local v14

	if updateQueue[p] == nil then
		updateQueue[p] = {}
		v14 = true
	else
		v14 = false
	end

	local threads = updateQueue[p]

	if v14 == false then
		table.insert(threads, coroutine.running())
		coroutine.yield()
	end

	return function()
		local v15 = table.remove(threads, 1)

		if v15 == nil then
			updateQueue[p] = nil
		else
			coroutine.resume(v15)
		end
	end
end

local function SessionToken(name, p, p2) -- 4 equivalent calls inferred from this helper
	return (p2 == true and "U_" or v12 ~= "Access" and "M_" or "L_") .. name .. "\0" .. p
end

local function DeepCopyTable(items)
	local result = {}

	for k, item in pairs(items) do
		if type(item) == "table" then
			result[k] = DeepCopyTable(item)
		else
			result[k] = item
		end
	end

	return result
end

local function ReconcileTable(data, template)
	for k, item in pairs(template) do
		if type(k) ~= "string" then
			continue
		end

		if data[k] == nil then
			if type(item) == "table" then
				data[k] = DeepCopyTable(item)
			else
				data[k] = item
			end
		elseif type(data[k]) == "table" and type(item) == "table" then
			ReconcileTable(data[k], item)
		end
	end
end

local function RegisterError(p, name, p2) -- 1 equivalent call inferred from this helper
	warn(`[{script.Name}]: DataStore API error (STORE:{name}; KEY:{p2}) - {tostring(p)}`)
	table.insert(nows, os.clock())
	onError:Fire(tostring(p), name, p2)
end

local function RegisterOverwrite(name, p) -- 1 equivalent call inferred from this helper
	warn(`[{script.Name}]: Invalid profile was overwritten (STORE:{name}; KEY:{p})`)
	onOverwrite:Fire(name, p)
end

local function NewMockDataStoreKeyInfo(data)
	local versionId = tostring(data.VersionId or 0)
	local metaData = data.MetaData or {}
	local userIds = data.UserIds or {}
	return {
		CreatedTime = data.CreatedTime,
		UpdatedTime = data.UpdatedTime,
		Version = string.rep("0", 16) .. "." .. string.rep("0", 10 - string.len(versionId)) .. versionId .. "." .. string.rep("0", 16) .. ".01",
		GetMetadata = function()
			return (DeepCopyTable(metaData))
		end,
		GetUserIds = function()
			return (DeepCopyTable(userIds))
		end
	}
end

local function MockUpdateAsync(p, name, p2, fn, p3)
	local v14 = p[name]

	if v14 == nil then
		v14 = {}
		p[name] = v14
	end

	local v15 = math.floor(os.time() * 1000)
	local v16 = v14[p2]
	local v17

	if v16 == nil then
		v17 = true

		if p3 ~= true then
			v16 = {
				Data = nil,
				CreatedTime = v15,
				UpdatedTime = v15,
				VersionId = 0,
				UserIds = {},
				MetaData = {}
			}
			v14[p2] = v16
		end
	else
		v17 = false
	end

	local v18

	if v17 == false then
		v18 = NewMockDataStoreKeyInfo(v16) or nil
	end

	local v19, v20, v21 = fn(v16 and v16.Data, v18)

	if v19 == nil then
		return nil
	end

	if v16 ~= nil and p3 ~= true then
		v16.Data = DeepCopyTable(v19)
		v16.UserIds = DeepCopyTable(v20 or {})
		v16.MetaData = DeepCopyTable(v21 or {})
		v16.VersionId += 1
		v16.UpdatedTime = v15
	end

	local deepCopyTable = DeepCopyTable(v19)
	local v22

	if v16 ~= nil then
		v22 = NewMockDataStoreKeyInfo(v16) or nil
	end

	return deepCopyTable, v22
end

local function UpdateAsync(p, p2, data, p3, p4, p5)
	local async = nil
	local v14 = nil
	local waitInUpdateQueue = WaitInUpdateQueue(SessionToken(p.Name, p2, p3)) -- inferred equivalent call
	local success, result = pcall(function()
		local function fn(async2)
			local v15 = false
			local v16 = false
			local globalUpdates = { 0, {} }

			if async2 == nil then
				v15 = true
			elseif type(async2) == "table" then
				if
					type(async2.Data) == "table"
					and type(async2.MetaData) == "table"
					and type(async2.GlobalUpdates) == "table"
				then
					async2.WasOverwritten = false
					globalUpdates = async2.GlobalUpdates

					if data.ExistingProfileHandle ~= nil then
						data.ExistingProfileHandle(async2)
					end
				elseif async2.Data == nil and async2.MetaData == nil and type(async2.GlobalUpdates) == "table" then
					async2.WasOverwritten = false
					globalUpdates = async2.GlobalUpdates or globalUpdates
					v15 = true
				else
					v15 = true
					v16 = true
				end
			else
				v15 = true
				v16 = true
			end

			if v15 == true then
				async2 = { GlobalUpdates = globalUpdates }

				if data.MissingProfileHandle ~= nil then
					data.MissingProfileHandle(async2)
				end
			end

			if data.EditProfile ~= nil then
				data.EditProfile(async2)
			end

			if v16 == true then
				async2.WasOverwritten = true
			end

			return async2, async2.UserIds, async2.RobloxMetaData
		end

		if p3 == true then
			async, v14 = MockUpdateAsync(userMockStore, p.Name, p2, fn, p4)
			task.wait()
		elseif v12 == "Access" then
			if p4 == true then
				if p5 == nil then
					async, v14 = p.data_store:GetAsync(p2)
				else
					local success, result = pcall(function()
						async, v14 = p.data_store:GetVersionAsync(p2, p5)
					end)

					if success == false and type(result) == "string" and string.find(result, "not valid") ~= nil then
						warn(`[{script.Name}]: Passed version argument is not valid; Traceback:\n` .. debug.traceback())
					end
				end

				async = fn(async)
			else
				async, v14 = p.data_store:UpdateAsync(p2, fn)
			end
		else
			async, v14 = MockUpdateAsync(mockStore, p.Name, p2, fn, p4)
			task.wait()
		end
	end)
	waitInUpdateQueue()

	if success == true and type(async) == "table" then
		if async.WasOverwritten == true and p4 ~= true then
			RegisterOverwrite(p.Name, p2) -- inferred equivalent call
		end

		return async, v14
	else
		RegisterError(result or "Undefined error", p.Name, p2) -- inferred equivalent call
		return nil
	end
end

local function IsThisSession(list) -- 8 equivalent calls inferred from this helper
	return list[1] == PlaceId and list[2] == JobId
end

local function ReadMockFlag() -- 5 equivalent calls inferred from this helper
	local v14 = v13
	v13 = false
	return v14
end

local function WaitForStoreReady(p) -- 5 equivalent calls inferred from this helper
	while p.is_ready == false do
		task.wait()
	end
end

local function AddProfileToAutoSave(p)
	activeSessionCheck[p.session_token] = p
	table.insert(autoSaveList, v11, p)

	if #autoSaveList > 1 then
		v11 += 1
	elseif #autoSaveList == 1 then
		now = os.clock()
	end
end

local function RemoveProfileFromAutoSave(object) -- 3 equivalent calls inferred from this helper
	activeSessionCheck[object.session_token] = nil
	local index = table.find(autoSaveList, object)

	if index ~= nil then
		table.remove(autoSaveList, index)

		if index < v11 then
			v11 -= 1
		end

		if autoSaveList[v11] == nil then
			v11 = 1
		end
	end
end

local function SaveProfileAsync(object, p, p2, value)
	if type(object.Data) ~= "table" then
		error(`[{script.Name}]: Developer code likely set "Profile.Data" to a non-table value! (STORE:{object.ProfileStore.Name}; KEY:{object.Key})`)
	end

	object.OnSave:Fire()

	if p == true then
		object.OnLastSave:Fire(value or "Manual")
	end

	if p == true and p2 ~= true then
		if object.roblox_message_subscription ~= nil then
			object.roblox_message_subscription:Disconnect()
		end

		RemoveProfileFromAutoSave(object) -- inferred equivalent call
		object.OnSessionEnd:Fire()
	end

	activeProfileSaveJobs += 1
	local v14 = true
	local v15 = 1

	while v14 == true do
		if p ~= true then
			v14 = false
		end

		local v16, keyInfo = UpdateAsync(object.ProfileStore, object.Key, {
			ExistingProfileHandle = nil,
			MissingProfileHandle = nil,
			EditProfile = function(state)
				local v16 = false

				if p2 == true then
					v16 = true
				else
					local activeSession = state.MetaData.ActiveSession
					local sessionLoadCount = state.MetaData.SessionLoadCount

					if type(activeSession) == "table" then
						v16 = IsThisSession(activeSession) and sessionLoadCount == object.load_index -- inferred equivalent call
					end
				end

				if v16 == true then
					local locked_global_updates = object.locked_global_updates
					local globalUpdate = state.GlobalUpdates[2]

					if next(locked_global_updates) ~= nil then
						local v17 = 1

						while v17 <= #globalUpdate do
							if locked_global_updates[globalUpdate[v17][1]] == true then
								table.remove(globalUpdate, v17)
							else
								v17 += 1
							end
						end
					end

					state.Data = object.Data
					state.RobloxMetaData = object.RobloxMetaData
					state.UserIds = object.UserIds

					if p2 == true then
						state.MetaData.ActiveSession = nil
						state.MetaData.ForceLoadSession = nil
					else
						state.MetaData.LastUpdate = os.time()

						if p == true then
							state.MetaData.ActiveSession = nil
						end
					end
				end
			end
		}, object.is_mock)

		if v16 == nil or keyInfo == nil then
			if v14 == true then
				task.wait(v15)
				v15 = math.min(value == "Shutdown" and 8 or 20, v15 * 2)
			end
		else
			if p2 == true then
				break
			end

			v14 = false
			local activeSession = v16.MetaData.ActiveSession
			local sessionLoadCount = v16.MetaData.SessionLoadCount
			local v17

			if type(activeSession) == "table" then
				v17 = IsThisSession(activeSession) and sessionLoadCount == object.load_index -- inferred equivalent call
			else
				v17 = false
			end

			local forceLoadSession = v16.MetaData.ForceLoadSession
			local v18

			if type(forceLoadSession) == "table" then
				v18 = not IsThisSession(forceLoadSession) -- inferred equivalent call
			else
				v18 = false
			end

			local isActive = object:IsActive()

			if v18 == true and v17 == true then
				if isActive ~= true then
					break
				end

				SaveProfileAsync(object, true, false, "External")
				break
			else
				local locked_global_updates = object.locked_global_updates
				local received_global_updates = object.received_global_updates
				local globalUpdate = v16.GlobalUpdates[2]
				local v19 = {}
				local v20 = {}

				for _, v21 in ipairs(globalUpdate) do
					if locked_global_updates[v21[1]] == true then
						v20[v21[1]] = true
					elseif received_global_updates[v21[1]] ~= true then
						received_global_updates[v21[1]] = true
						table.insert(v19, v21)
					end
				end

				for k in pairs(locked_global_updates) do
					if v20[k] ~= true then
						locked_global_updates[k] = nil
					end
				end

				object.KeyInfo = keyInfo
				object.LastSavedData = v16.Data
				object.global_updates = v16.GlobalUpdates and v16.GlobalUpdates[2] or {}

				if v17 == true then
					if isActive == true and p ~= true then
						for _, v21 in ipairs(v19) do
							local v22 = v21[1]
							local v23 = v21[#v21]

							for _, callback in ipairs(object.message_handlers) do
								local v24 = false

								local function fn()
									v24 = true
									locked_global_updates[v22] = true
								end

								local deepCopyTable = DeepCopyTable(v23)
								task.spawn(callback, deepCopyTable, fn)

								if v24 == true then
									break
								end
							end
						end
					end
				else
					if object.roblox_message_subscription ~= nil then
						object.roblox_message_subscription:Disconnect()
					end

					if isActive == true then
						RemoveProfileFromAutoSave(object) -- inferred equivalent call
						object.OnSessionEnd:Fire()
					end
				end

				object.OnAfterSave:Fire(object.LastSavedData)
			end
		end
	end

	activeProfileSaveJobs -= 1
end

local class3 = {}
class3.__index = class3

function class3.New(data, keyInfo, profileStore, p, is_mock, value)
	local data2 = data.Data or {}
	local activeSession

	if data.MetaData then
		activeSession = data.MetaData.ActiveSession or nil
	end

	local global_updates = not data.GlobalUpdates and {} or data.GlobalUpdates[2] or {}
	local received_global_updates = {}

	for _, v14 in ipairs(global_updates) do
		received_global_updates[v14[1]] = true
	end

	local v14 = {
		Data = data2,
		LastSavedData = DeepCopyTable(data2),
		FirstSessionTime = not data.MetaData and 0 or data.MetaData.ProfileCreateTime or 0,
		SessionLoadCount = not data.MetaData and 0 or data.MetaData.SessionLoadCount or 0,
		Session = activeSession and { PlaceId = activeSession[1], JobId = activeSession[2] },
		RobloxMetaData = data.RobloxMetaData or {},
		UserIds = data.UserIds or {},
		KeyInfo = keyInfo,
		OnAfterSave = frozen.New(),
		OnSave = frozen.New(),
		OnLastSave = frozen.New(),
		OnSessionEnd = frozen.New(),
		ProfileStore = profileStore,
		Key = p,
		load_timestamp = os.clock(),
		is_mock = is_mock,
		session_token = value or "",
		load_index = data.MetaData and data.MetaData.SessionLoadCount or 0,
		locked_global_updates = {},
		received_global_updates = received_global_updates,
		message_handlers = {},
		global_updates = global_updates
	}
	setmetatable(v14, class3)
	return v14
end

function class3:IsActive()
	return activeSessionCheck[self.session_token] == self
end

function class3.Reconcile(p)
	ReconcileTable(p.Data, p.ProfileStore.template)
end

function class3:EndSession()
	if self:IsActive() == true then
		task.spawn(SaveProfileAsync, self, true, nil, "Manual")
	end
end

function class3.AddUserId(p, value)
	if type(value) ~= "number" or value % 1 ~= 0 then
		warn(`[{script.Name}]: Invalid UserId argument for :AddUserId() ({tostring(value)}); Traceback:\n` .. debug.traceback())
		return
	end

	if value < 0 and p.is_mock ~= true and v12 == "Access" then
		return
	end

	if table.find(p.UserIds, value) == nil then
		table.insert(p.UserIds, value)
	end
end

function class3.RemoveUserId(p, value)
	if type(value) ~= "number" or value % 1 ~= 0 then
		warn(`[{script.Name}]: Invalid UserId argument for :RemoveUserId() ({tostring(value)}); Traceback:\n` .. debug.traceback())
		return
	end

	local index = table.find(p.UserIds, value)

	if index ~= nil then
		table.remove(p.UserIds, index)
	end
end

function class3:SetAsync()
	if self.view_mode ~= true then
		error(`[{script.Name}]: :SetAsync() can only be used in view mode`)
	end

	SaveProfileAsync(self, nil, true)
end

function class3:MessageHandler(callback)
	if type(callback) ~= "function" then
		error(`[{script.Name}]: fn argument is not a function`)
	end

	if self.view_mode ~= true and self:IsActive() ~= true then
		return
	end

	local locked_global_updates = self.locked_global_updates
	table.insert(self.message_handlers, callback)

	for _, global_update in ipairs(self.global_updates) do
		local v14 = global_update[1]
		local v15 = global_update[#global_update]

		if locked_global_updates[v14] == true then
			continue
		end

		local deepCopyTable = DeepCopyTable(v15)
		task.spawn(callback, deepCopyTable, function()
			locked_global_updates[v14] = true
		end)
	end
end

function class3:Save()
	if self.view_mode == true then
		error(`[{script.Name}]: Can't save profile in view mode; Should you be calling :SetAsync() instead?`)
	end

	if self:IsActive() == false then
		warn(`[{script.Name}]: Attempted saving an inactive profile (STORE:{self.ProfileStore.Name}; KEY:{self.Key});` .. " Traceback:\n" .. debug.traceback())
		return
	end

	RemoveProfileFromAutoSave(self) -- inferred equivalent call
	activeSessionCheck[self.session_token] = self
	table.insert(autoSaveList, v11, self)

	if #autoSaveList > 1 then
		v11 += 1
	elseif #autoSaveList == 1 then
		now = os.clock()
	end

	task.spawn(SaveProfileAsync, self)
end

local Profilestore = {
	IsClosing = false,
	IsCriticalState = false,
	OnError = onError,
	OnOverwrite = onOverwrite,
	OnCriticalToggle = frozen.New(),
	DataStoreState = "NotReady"
}
Profilestore.__index = Profilestore

function Profilestore.SetConstant(p, value)
	if type(value) ~= "number" then
		error(`[{script.Name}]: Invalid value type`)
	end

	if p == "AUTO_SAVE_PERIOD" then
		v = value
	elseif p == "LOAD_REPEAT_PERIOD" then
		v2 = value
	elseif p == "FIRST_LOAD_REPEAT" then
		v3 = value
	elseif p == "SESSION_STEAL" then
		v4 = value
	elseif p == "ASSUME_DEAD" then
		v5 = value
	elseif p == "START_SESSION_TIMEOUT" then
		v6 = value
	elseif p == "CRITICAL_STATE_ERROR_COUNT" then
		v7 = value
	elseif p == "CRITICAL_STATE_ERROR_EXPIRE" then
		v8 = value
	elseif p == "CRITICAL_STATE_EXPIRE" then
		v9 = value
	elseif p == "MAX_MESSAGE_QUEUE" then
		v10 = value
	else
		error(`[{script.Name}]: Invalid constant name was provided`)
	end
end

function Profilestore.Test()
	return {
		ActiveSessionCheck = activeSessionCheck,
		AutoSaveList = autoSaveList,
		ActiveProfileLoadJobs = activeProfileLoadJobs,
		ActiveProfileSaveJobs = activeProfileSaveJobs,
		MockStore = mockStore,
		UserMockStore = userMockStore,
		UpdateQueue = updateQueue
	}
end

function Profilestore.New(name, options)
	local template = options or {}

	if type(name) == "string" then
		if string.len(name) == 0 then
			error(`[{script.Name}]: store_name cannot be an empty string`)
		elseif string.len(name) > 50 then
			error(`[{script.Name}]: store_name is too long`)
		end
	else
		error(`[{script.Name}]: Invalid or missing "store_name"`)
	end

	if type(template) ~= "table" then
		error(`[{script.Name}]: Invalid template argument`)
	end

	local v14 = nil
	v14 = {
		Mock = {
			Name = name,
			StartSessionAsync = function(self, p)
				v13 = true
				return v14:StartSessionAsync(p)
			end,
			MessageAsync = function(self, p, p2)
				v13 = true
				return v14:MessageAsync(p, p2)
			end,
			GetAsync = function(self, p, p2)
				v13 = true
				return v14:GetAsync(p, p2)
			end,
			VersionQuery = function(self, p, p2, p3, p4)
				v13 = true
				return v14:VersionQuery(p, p2, p3, p4)
			end,
			RemoveAsync = function(self, p)
				v13 = true
				return v14:RemoveAsync(p)
			end
		},
		Name = name,
		template = template,
		data_store = nil,
		load_jobs = {},
		mock_load_jobs = {},
		is_ready = true
	}
	setmetatable(v14, Profilestore)
	local dataStoreOptions = Instance.new("DataStoreOptions")
	dataStoreOptions:SetExperimentalFeatures({ v2 = true })

	if v12 == "NotReady" then
		v14.is_ready = false
		task.spawn(function()
			repeat
				task.wait()
			until v12 ~= "NotReady"

			if v12 == "Access" then
				v14.data_store = DataStoreService:GetDataStore(name, nil, dataStoreOptions)
			end

			v14.is_ready = true
		end)
	elseif v12 == "Access" then
		v14.data_store = DataStoreService:GetDataStore(name, nil, dataStoreOptions)
	end

	return v14
end

local function RobloxMessageSubscription(object, p)
	local now3 = 0
	local connection = MessagingService:SubscribeAsync("PS_" .. p, function(p2)
		if type(p2.Data) == "table" and p2.Data.LoadCount == object.SessionLoadCount and os.clock() - now3 > 6 then
			now3 = os.clock()

			if object:IsActive() == true then
				if p2.Data.EndSession == true then
					SaveProfileAsync(object, true, false, "External")
				else
					object:Save()
				end
			end
		end
	end)

	if object:IsActive() == true then
		object.roblox_message_subscription = connection
	else
		connection:Disconnect()
	end
end

function Profilestore:StartSessionAsync(value, options)
	local readMockFlag = ReadMockFlag() -- inferred equivalent call

	if type(value) == "string" then
		if string.len(value) == 0 then
			error(`[{script.Name}]: Invalid profile_key`)
		elseif string.len(value) > 50 then
			error(`[{script.Name}]: profile_key is too long`)
		end
	else
		error(`[{script.Name}]: profile_key must be a string`)
	end

	if options ~= nil and type(options) ~= "table" then
		error(`[{script.Name}]: Invalid params`)
	end

	if Profilestore.IsClosing == true then
		return nil
	end

	local v14 = options or {}
	WaitForStoreReady(self) -- inferred equivalent call
	local sessionToken = SessionToken(self.Name, value, readMockFlag) -- inferred equivalent call

	if activeSessionCheck[sessionToken] ~= nil then
		error(`[{script.Name}]: Profile (STORE:{self.Name}; KEY:{value}) is already loaded in this session`)
	end

	activeProfileLoadJobs += 1
	local v15 = false

	local function cancel_condition() -- 7 equivalent calls inferred from this helper
		if v15 ~= false then
			return true
		end

		if v14.Cancel ~= nil then
			v15 = v14.Cancel() == true
		end

		return v15
	end

	local steal = v14.Steal == true
	local lastTime = os.clock()
	local v16 = false
	local v17 = true
	local v18 = 1
	local count2 = 0

	while Profilestore.IsClosing == false do
		if cancel_condition() ~= false then -- inferred equivalent call
			break
		end

		count += 1
		local v19 = count
		local mock_load_jobs = readMockFlag == true and self.mock_load_jobs or self.load_jobs
		local mock_load_job = mock_load_jobs[value]
		local guid = HttpService:GenerateGUID(false)
		local v20, v21

		if mock_load_job == nil then
			local v22 = { v19, nil }
			mock_load_jobs[value] = v22
			v22[2] = table.pack(UpdateAsync(self, value, {
				ExistingProfileHandle = function(p)
					if Profilestore.IsClosing ~= true and cancel_condition() ~= true then -- inferred equivalent call
						local activeSession = p.MetaData.ActiveSession
						local forceLoadSession = p.MetaData.ForceLoadSession

						if activeSession == nil then
							p.MetaData.ActiveSession = { PlaceId, JobId, guid }
							p.MetaData.ForceLoadSession = nil
						elseif type(activeSession) == "table" then
							if IsThisSession(activeSession) == false then -- inferred equivalent call
								local lastUpdate = p.MetaData.LastUpdate

								if lastUpdate ~= nil then
									local v23 = os.time() - lastUpdate

									if v5 < v23 then
										p.MetaData.ActiveSession = { PlaceId, JobId, guid }
										p.MetaData.ForceLoadSession = nil
										return
									end
								end

								if v16 == true or steal == true then
									local v23

									if forceLoadSession == nil then
										v23 = true
									else
										v23 = not IsThisSession(forceLoadSession) -- inferred equivalent call
									end

									if v23 == false or steal == true then
										p.MetaData.ActiveSession = { PlaceId, JobId, guid }
										p.MetaData.ForceLoadSession = nil
									end
								elseif v17 == true then
									p.MetaData.ForceLoadSession = { PlaceId, JobId }
								end
							else
								p.MetaData.ForceLoadSession = nil
							end
						end
					end
				end,
				MissingProfileHandle = function(p)
					local v23

					if Profilestore.IsClosing == true then
						v23 = true
					else
						v23 = cancel_condition() == true -- inferred equivalent call
					end

					p.Data = DeepCopyTable(self.template)
					p.MetaData = {
						ProfileCreateTime = os.time(),
						SessionLoadCount = 0,
						ActiveSession = v23 == false and { PlaceId, JobId, guid } or nil,
						ForceLoadSession = nil,
						MetaTags = {}
					}
				end,
				EditProfile = function(p)
					if Profilestore.IsClosing ~= true and cancel_condition() ~= true then -- inferred equivalent call
						local activeSession = p.MetaData.ActiveSession

						if activeSession ~= nil and IsThisSession(activeSession) == true then -- inferred equivalent call
							p.MetaData.SessionLoadCount = p.MetaData.SessionLoadCount + 1
							p.MetaData.LastUpdate = os.time()
						end
					end
				end
			}, readMockFlag))

			if v22[1] == v19 then
				v20, v21 = table.unpack(v22[2])
				mock_load_jobs[value] = nil
			else
				activeProfileLoadJobs -= 1
				return nil
			end
		else
			mock_load_job[1] = v19

			while mock_load_job[2] == nil do
				task.wait()
			end

			if mock_load_job[1] == v19 then
				v20, v21 = table.unpack(mock_load_job[2])
				mock_load_jobs[value] = nil
			else
				activeProfileLoadJobs -= 1
				return nil
			end
		end

		if v20 == nil or v21 == nil then
			local v22

			if v14.Cancel == nil then
				local v23 = os.clock() - lastTime
				v22 = v6 <= v23
			else
				v22 = false
			end

			if v22 ~= true and Profilestore.IsClosing ~= true and cancel_condition() ~= true then -- inferred equivalent call
				task.wait(v18)
				v18 = math.min(20, v18 * 2)
				continue
			end

			activeProfileLoadJobs -= 1
			return nil
		else
			local activeSession = v20.MetaData.ActiveSession

			if type(activeSession) ~= "table" then
				activeProfileLoadJobs -= 1
				return nil
			end

			if IsThisSession(activeSession) == true then -- inferred equivalent call
				local v22 = class3.New(v20, v21, self, value, readMockFlag, sessionToken)
				activeSessionCheck[v22.session_token] = v22
				table.insert(autoSaveList, v11, v22)

				if #autoSaveList > 1 then
					v11 += 1
				elseif #autoSaveList == 1 then
					now = os.clock()
				end

				if readMockFlag ~= true and v12 == "Access" then
					task.spawn(RobloxMessageSubscription, v22, guid)
				end

				if Profilestore.IsClosing == true then
					SaveProfileAsync(v22, true)
					v22 = nil
				elseif cancel_condition() == true then -- inferred equivalent call
					SaveProfileAsync(v22, true)
					v22 = nil
				end

				activeProfileLoadJobs -= 1
				return v22
			else
				if Profilestore.IsClosing ~= true and cancel_condition() ~= true then -- inferred equivalent call
					local forceLoadSession = v20.MetaData.ForceLoadSession
					local v22

					if forceLoadSession == nil then
						v22 = true
					else
						v22 = not IsThisSession(forceLoadSession) -- inferred equivalent call
					end

					if v22 ~= false then
						activeProfileLoadJobs -= 1
						return nil
					end

					if v17 == false then
						count2 += 1

						if math.ceil(v4 / v2) <= count2 then
							v16 = true
						end
					end

					if type(activeSession[3]) == "string" then
						local sessionLoadCount = v20.MetaData.SessionLoadCount or 0
						task.spawn(MessagingService.PublishAsync, MessagingService, "PS_" .. activeSession[3], {
							LoadCount = sessionLoadCount,
							EndSession = true
						})
					end

					local now3 = os.clock()
					local v23

					if v17 == true then
						v23 = v3
					else
						v23 = v2
					end

					local v24 = now3 + v23

					repeat
						task.wait()
					until v24 <= os.clock() or Profilestore.IsClosing == true

					v17 = false
					continue
				end

				activeProfileLoadJobs -= 1
				return nil
			end
		end
	end

	activeProfileLoadJobs -= 1
	return nil
end

function Profilestore:MessageAsync(value, p)
	local readMockFlag = ReadMockFlag() -- inferred equivalent call

	if type(value) == "string" then
		if string.len(value) == 0 then
			error(`[{script.Name}]: Invalid profile_key`)
		elseif string.len(value) > 50 then
			error(`[{script.Name}]: profile_key is too long`)
		end
	else
		error(`[{script.Name}]: profile_key must be a string`)
	end

	if type(p) ~= "table" then
		error(`[{script.Name}]: message must be a table`)
	end

	if Profilestore.IsClosing == true then
		return false
	end

	WaitForStoreReady(self) -- inferred equivalent call
	local v14 = 1

	while Profilestore.IsClosing == false do
		local updateAsync = UpdateAsync(self, value, {
			ExistingProfileHandle = nil,
			MissingProfileHandle = nil,
			EditProfile = function(p2)
				local globalUpdates = p2.GlobalUpdates
				local globalUpdate = globalUpdates[2]
				globalUpdates[1] += 1
				table.insert(globalUpdate, { globalUpdates[1], p })

				while true do
					local v15 = #globalUpdate

					if not (v10 < v15) then
						break
					end

					table.remove(globalUpdate, 1)
				end
			end
		}, readMockFlag)

		if updateAsync == nil then
			task.wait(v14)
			v14 = math.min(20, v14 * 2)
		else
			local v15 = activeSessionCheck[SessionToken(self.Name, value, readMockFlag)] -- inferred equivalent call

			if v15 == nil then
				local metaData = updateAsync.MetaData or {}
				local activeSession = metaData.ActiveSession
				local sessionLoadCount = metaData.SessionLoadCount or 0

				if type(activeSession) == "table" and type(activeSession[3]) == "string" then
					task.spawn(MessagingService.PublishAsync, MessagingService, "PS_" .. activeSession[3], {
						LoadCount = sessionLoadCount
					})
				end
			else
				v15:Save()
			end

			return true
		end
	end

	return false
end

function Profilestore:GetAsync(value, p)
	local readMockFlag = ReadMockFlag() -- inferred equivalent call

	if type(value) == "string" then
		if string.len(value) == 0 then
			error(`[{script.Name}]: Invalid profile_key`)
		elseif string.len(value) > 50 then
			error(`[{script.Name}]: profile_key is too long`)
		end
	else
		error(`[{script.Name}]: profile_key must be a string`)
	end

	if Profilestore.IsClosing == true then
		return nil
	end

	WaitForStoreReady(self) -- inferred equivalent call

	if p ~= nil and (readMockFlag or v12 ~= "Access") then
		return nil
	end

	local v14 = 1

	while Profilestore.IsClosing == false do
		local v15, v16 = UpdateAsync(self, value, {
			ExistingProfileHandle = nil,
			MissingProfileHandle = function(p2)
				p2.Data = DeepCopyTable(self.template)
				p2.MetaData = {
					ProfileCreateTime = os.time(),
					SessionLoadCount = 0,
					ActiveSession = nil,
					ForceLoadSession = nil,
					MetaTags = {}
				}
			end,
			EditProfile = nil
		}, readMockFlag, true, p)

		if v15 == nil then
			task.wait(v14)
			v14 = math.min(20, v14 * 2)
		else
			if v16 == nil then
				return nil
			end

			local result = class3.New(v15, v16, self, value, readMockFlag)
			result.view_mode = true
			return result
		end
	end

	return nil
end

function Profilestore:RemoveAsync(value)
	local readMockFlag = ReadMockFlag() -- inferred equivalent call

	if type(value) ~= "string" or string.len(value) == 0 then
		error(`[{script.Name}]: Invalid profile_key`)
	end

	if Profilestore.IsClosing == true then
		return false
	end

	WaitForStoreReady(self) -- inferred equivalent call
	local waitInUpdateQueue = WaitInUpdateQueue(SessionToken(self.Name, value, readMockFlag)) -- inferred equivalent call
	local v14

	if readMockFlag == true then
		local v15 = userMockStore[self.Name]

		if v15 ~= nil then
			v15[value] = nil

			if next(v15) == nil then
				userMockStore[self.Name] = nil
			end
		end

		task.wait()
		v14 = true
	elseif v12 == "Access" then
		v14 = pcall(function()
			self.data_store:RemoveAsync(value)
		end)
	else
		local v15 = mockStore[self.Name]

		if v15 ~= nil then
			v15[value] = nil

			if next(v15) == nil then
				mockStore[self.Name] = nil
			end
		end

		task.wait()
		v14 = true
	end

	waitInUpdateQueue()
	return v14
end

local class4 = {}
class4.__index = class4

function class4.New(profile_store, profile_key, sort_direction, min_date, max_date, is_mock)
	local v14 = {
		profile_store = profile_store,
		profile_key = profile_key,
		sort_direction = sort_direction,
		min_date = min_date,
		max_date = max_date,
		query_pages = nil,
		query_index = 0,
		query_failure = false,
		is_query_yielded = false,
		query_queue = {},
		is_mock = is_mock
	}
	setmetatable(v14, class4)
	return v14
end

function MoveVersionQueryQueue(p)
	while #p.query_queue > 0 do
		local v14 = table.remove(p.query_queue, 1)
		task.spawn(v14)

		if p.is_query_yielded == true then
			break
		end
	end
end

local v14 = false
local v15 = false

function class4:NextAsync()
	local v16 = v14 == true
	v14 = false
	WaitForStoreReady(self.profile_store) -- inferred equivalent call

	if Profilestore.IsClosing == true then
		return nil
	end

	if self.is_mock == true or v12 ~= "Access" then
		if isStudio == true and v15 == false then
			v15 = true
			warn(`[{script.Name}]: :VersionQuery() is not supported in mock mode!`)
		end

		return nil
	else
		local async = nil
		local v17 = false

		local function query_job()
			if self.query_failure == true then
				v17 = true
			elseif self.query_pages == nil then
				self.is_query_yielded = true
				task.spawn(function()
					v14 = true
					async = self:NextAsync()
					v17 = true
				end)
				local success, result = pcall(function()
					self.query_pages = self.profile_store.data_store:ListVersionsAsync(
						self.profile_key,
						self.sort_direction,
						self.min_date,
						self.max_date
					)
					self.query_index = 0
				end)

				if success == false or self.query_pages == nil then
					warn(`[{script.Name}]: Version query fail - {tostring(result)}`)
					self.query_failure = true
				end

				self.is_query_yielded = false
				MoveVersionQueryQueue(self)
			else
				local v18 = self.query_pages:GetCurrentPage()[self.query_index + 1]

				if self.query_pages.IsFinished == true and v18 == nil then
					v17 = true
				elseif v18 == nil then
					self.is_query_yielded = true
					task.spawn(function()
						v14 = true
						async = self:NextAsync()
						v17 = true
					end)
					local success, _ = pcall(function()
						self.query_pages:AdvanceToNextPageAsync()
						self.query_index = 0
					end)

					if success == false or #self.query_pages:GetCurrentPage() == 0 then
						self.query_failure = true
					end

					self.is_query_yielded = false
					MoveVersionQueryQueue(self)
				else
					self.query_index += 1
					async = self.profile_store:GetAsync(self.profile_key, v18.Version)
					v17 = true
				end
			end
		end

		if self.is_query_yielded == false then
			query_job()
		elseif v16 == true then
			table.insert(self.query_queue, 1, query_job)
		else
			table.insert(self.query_queue, query_job)
		end

		while v17 == false do
			task.wait()
		end

		return async
	end
end

function Profilestore:VersionQuery(value, p, unixTimestampMillis, unixTimestampMillis2)
	local readMockFlag = ReadMockFlag() -- inferred equivalent call

	if type(value) ~= "string" or string.len(value) == 0 then
		error(`[{script.Name}]: Invalid profile_key`)
	end

	if p ~= nil and (typeof(p) ~= "EnumItem" or p.EnumType ~= Enum.SortDirection) then
		error(`[{script.Name}]: Invalid sort_direction ({tostring(p)})`)
	end

	if
		unixTimestampMillis ~= nil
		and typeof(unixTimestampMillis) ~= "DateTime"
		and typeof(unixTimestampMillis) ~= "number"
	then
		error(`[{script.Name}]: Invalid min_date ({tostring(unixTimestampMillis)})`)
	end

	if
		unixTimestampMillis2 ~= nil
		and typeof(unixTimestampMillis2) ~= "DateTime"
		and typeof(unixTimestampMillis2) ~= "number"
	then
		error(`[{script.Name}]: Invalid max_date ({tostring(unixTimestampMillis2)})`)
	end

	if typeof(unixTimestampMillis) == "DateTime" then
		unixTimestampMillis = unixTimestampMillis.UnixTimestampMillis or unixTimestampMillis
	end

	if typeof(unixTimestampMillis2) == "DateTime" then
		unixTimestampMillis2 = unixTimestampMillis2.UnixTimestampMillis or unixTimestampMillis2
	end

	return class4.New(self, value, p, unixTimestampMillis, unixTimestampMillis2, readMockFlag)
end

if isStudio == true then
	task.spawn(function()
		local success, result = pcall(function()
			DataStoreService:GetDataStore("____PS"):SetAsync("____PS", os.time())
		end)
		local v16

		if success == false then
			v16 = string.find(result, "ConnectFail", 1, true) ~= nil
		else
			v16 = false
		end

		if v16 == true then
			warn(`[{script.Name}]: No internet access - check your network connection`)
		end

		local dataStoreState

		if
			success == false
			and (string.find(result, "403", 1, true) ~= nil or string.find(result, "must publish", 1, true) ~= nil or v16 == true)
		then
			dataStoreState = v16 == true and "NoInternet" or "NoAccess"
			print(`[{script.Name}]: Roblox API services unavailable - data will not be saved`)
		else
			print(`[{script.Name}]: Roblox API services available - data will be saved`)
			dataStoreState = "Access"
		end

		v12 = dataStoreState
		Profilestore.DataStoreState = dataStoreState
	end)
else
	v12 = "Access"
	Profilestore.DataStoreState = "Access"
end

RunService.Heartbeat:Connect(function()
	local count2 = #autoSaveList

	if count2 > 0 then
		local v16 = v / count2
		local now3 = os.clock()

		while v16 < now3 - now do
			now += v16
			local v17 = autoSaveList[v11]

			if now3 - v17.load_timestamp < v / 2 then
				v17 = nil

				for _ = 1, count2 - 1 do
					v11 += 1

					if count2 < v11 then
						v11 = 1
					end

					v17 = autoSaveList[v11]
					local v18 = now3 - v17.load_timestamp

					if v / 2 <= v18 then
						break
					else
						v17 = nil
					end
				end
			end

			v11 += 1

			if count2 < v11 then
				v11 = 1
			end

			if v17 ~= nil then
				task.spawn(SaveProfileAsync, v17)
			end
		end
	end

	if Profilestore.IsCriticalState == false then
		local v16 = #nows

		if v7 <= v16 then
			Profilestore.IsCriticalState = true
			Profilestore.OnCriticalToggle:Fire(true)
			now2 = os.clock()
			warn(`[{script.Name}]: Entered critical state`)
		end
	else
		local v16 = #nows

		if v7 <= v16 then
			now2 = os.clock()
		else
			local v17 = os.clock() - now2

			if v9 < v17 then
				Profilestore.IsCriticalState = false
				Profilestore.OnCriticalToggle:Fire(false)
				warn(`[{script.Name}]: Critical state ended`)
			end
		end
	end

	while true do
		local v16 = nows[1]

		if v16 == nil then
			break
		end

		local v17 = os.clock() - v16

		if v8 < v17 then
			table.remove(nows, 1)
		else
			break
		end
	end
end)
task.spawn(function()
	while v12 == "NotReady" do
		task.wait()
	end

	if v12 == "Access" then
		game:BindToClose(function()
			Profilestore.IsClosing = true
			local v16 = {}
			local v17 = 0

			for i, v18 in ipairs(autoSaveList) do
				v16[i] = v18
			end

			for _, v18 in ipairs(v16) do
				if v18:IsActive() ~= true then
					continue
				end

				v17 += 1
				local v19 = v18
				task.spawn(function()
					SaveProfileAsync(v19, true, nil, "Shutdown")
					v17 -= 1
				end)
			end

			while v17 > 0 or activeProfileLoadJobs > 0 or activeProfileSaveJobs > 0 do
				task.wait()
			end
		end)
	else
		game:BindToClose(function()
			Profilestore.IsClosing = true
			task.wait()
		end)
	end
end)
return Profilestore