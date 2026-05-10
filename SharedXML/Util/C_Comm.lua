--
-- C_Comm
--
-- Provides rate limiting capabilities and overwrites SendJsonMessage to respect rate limiting
--

C_Comm = CreateFrame("Frame")

local MAX_RATE = 5 -- Maximum messages per second
local MIN_FPS = 30 -- if FPS is below this, drops rate to half

function C_Comm:Setup()
	if not self.Priority then
		self.Priority = {
			["URGENT"] = {},
			["NORMAL"] = {},
			["BULK"] = {},
		}
	end

	if not self.available then
		self.available = ceil(MAX_RATE * 0.5)
		self.elapsed = 0
	end
	
	self:SetScript("OnUpdate", self.OnUpdate)
	self:SetScript("OnEvent", self.OnEvent)
	self:SetScript("OnAttributeChanged", self.OnAttributeChanged)
	self:RegisterEvent("PLAYER_ENTERING_WORLD")
	
	self.LastAvailableUpdate = GetTime()
	self.HardThrottleStart = self.LastAvailableUpdate
end

function C_Comm:OnUpdate()
	self:UpdateAvailable()
	if self:IsEmpty() then return end
	if self.available <= 0 then return end

	local message = tremove(self.Priority.URGENT, 1) or tremove(self.Priority.NORMAL, 1) or tremove(self.Priority.BULK, 1)

	while message do
		self.available = self.available - 1
		_SendJsonMessage(unpack(message))
		if self.available <= 0 then
			break
		end
		message = tremove(self.Priority.URGENT, 1) or tremove(self.Priority.NORMAL, 1) or tremove(self.Priority.BULK, 1)
	end
end

function C_Comm:IsEmpty()
	if #self.Priority.URGENT == 0 and #self.Priority.NORMAL == 0 and #self.Priority.BULK == 0 then
		return true
	end
	
	return false
end

function C_Comm:UpdateAvailable()
	local now = time()
	local elapsed =  now - self.LastAvailableUpdate
	
	self.elapsed = self.elapsed + elapsed

	if self.elapsed >= 1.05 then
		if GetFramerate and GetFramerate() < MIN_FPS then
			self.available = ceil(MAX_RATE * 0.5)
		else
			self.available = MAX_RATE
		end
		self.elapsed = 0
	end

	self.LastAvailableUpdate = now
end

function C_Comm:Enqueue(priority, message)
	tinsert(self.Priority[priority], message)
end

_SendJsonMessage = _SendJsonMessage or SendJsonMessage
function C_Comm:SendJsonMessage(category, json, priority)
	assert(type(category) == "string", "Json Messages must send a string category")
	assert(type(json) == "string", "Json messages must already serialized json strings")

	if not priority or not self.Priority[priority] then
		priority = "NORMAL"
	end

	if self.available <= 0 then
		self:Enqueue(priority, {category, json})
		return
	end

	self.available = self.available - 1
	_SendJsonMessage(category, json)
end

function C_Comm:OnAttributeChanged(name, value)
	if name == "json" then
		C_Comm:SendJsonMessage(self:GetAttribute("category"), value, self:GetAttribute("priority"))
	end
end

function SendJsonMessage(category, json, priority)
	if not issecure() then
		C_Comm:SetAttribute("category", category)
		C_Comm:SetAttribute("priority", priority)
		C_Comm:SetAttribute("json", json)
		return
	end

	C_Comm:SendJsonMessage(category, json, priority)
end

C_Comm:Setup()