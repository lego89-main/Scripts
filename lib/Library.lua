local function GetService(Name)
	if cloneref then
		return cloneref(game:GetService(Name))
	end
	return game:GetService(Name)
end
local Services = {
	UserService = GetService("UserService"),
	TestService = GetService("TestService"),
	RunService = GetService("RunService"),
	HttpService = GetService("HttpService"),
	TeleportService = GetService("TeleportService"),
	TextChatService = GetService("TextChatService"),
	SoundService = GetService("SoundService"),
	TweenService = GetService("TweenService"),
	Players = GetService("Players"),
	ChatService = GetService("Chat"),
	CoreGui = GetService("CoreGui"),
	Debris = GetService("Debris"),
	StatsService = GetService("Stats"),
	StarterGui = GetService("StarterGui"),
	Lighting = GetService("Lighting"),
	VirtualUser = GetService("VirtualUser"),
	NetworkClient = GetService("NetworkClient"),
	ReplicatedStorage = GetService("ReplicatedStorage"),
	AvatarEditorService = GetService("AvatarEditorService"),
	MarketplaceService = GetService("MarketplaceService"),
	ContentProvider = GetService("ContentProvider"),
	UserInputService = GetService("UserInputService"),
	AssetService = GetService("AssetService"),
	EncodingService = GetService("EncodingService"),
	ReflectionService = GetService("ReflectionService"),
}

local Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local plr = Services.Players.LocalPlayer
local RequestFunction = request or http_request or HttpRequest or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request) or (krnl and krnl.request) or (getgenv and getgenv().request) or (getgenv and getgenv().http_request) or (getgenv and getgenv().HttpRequest) or (getfenv and getfenv().request) or (getfenv and getfenv().http_request) or (getfenv and getfenv().HttpRequest)
local NotifyScreen, Holder
local LastWrap
local IsWritingFile = false
local lib = {}
local CommunicatorServer = "://communicatorserver.api-project-net.workers.dev"
local APIDump
local InstanceClasses = {}

local PoseEasingStyles = {
    [Enum.PoseEasingStyle.Linear] = Enum.EasingStyle.Linear,
    [Enum.PoseEasingStyle.Elastic] = Enum.EasingStyle.Elastic,
    [Enum.PoseEasingStyle.Cubic] = Enum.EasingStyle.Cubic,
    [Enum.PoseEasingStyle.CubicV2] = Enum.EasingStyle.Cubic,
    [Enum.PoseEasingStyle.Bounce] = Enum.EasingStyle.Bounce
}
local AllowedMethods = {
    GetService = true,
    GetChildren = true,
    GetDescendants = true,
    FindFirstChild = true,
    FindFirstChildOfClass = true,
    FindFirstChildWhichIsA = true,
    FindFirstAncestor = true,
    FindFirstAncestorOfClass = true,
    FindFirstAncestorWhichIsA = true,
    FindFirstDescendant = true,
    WaitForChild = true,
}

lib.Escape = {}
lib.Decode = {}
lib.Encode = {}
lib.Base64 = {}
lib.Hex = {}

lib.LoadAnimation = function(self, Settings)
	if self ~= lib then Settings = self end
	local Model, KeyFrameSequence, SpeedMult, Time, Loop = Settings.Model or Settings[1], Settings.KeyFrameSequence or Settings[2], Settings.Speed or Settings[3], Settings.Timeout or Settings[4], Settings.Loop or Settings[5]
    local Lib = {}
    local Frames, Motors, MotorMap = {}, {}, {}
    local Current = {}
    local ShouldStop = false
    local Connection
    local Speed = math.max(0, tonumber(SpeedMult) or 1)
    function Lib:Stop()
        ShouldStop = true
        if Connection then
            Connection:Disconnect()
            Connection = nil
        end
    end
    function Lib:ChangeSpeed(Value)
        Value = tonumber(Value)
        if Value and Value >= 0 then
            Speed = Value
        end
    end
    function Lib:IsPlaying()
    	return not ShouldStop
    end
    for _, Descendant in ipairs(Model:GetDescendants()) do
        if Descendant:IsA("Motor6D") and Descendant.Part0 and Descendant.Part1 then
            local ParentMotors = MotorMap[Descendant.Part0.Name]
            if not ParentMotors then
                ParentMotors = {}
                MotorMap[Descendant.Part0.Name] = ParentMotors
            end
            ParentMotors[Descendant.Part1.Name] = Descendant
        end
    end
    local Keyframes = KeyFrameSequence:GetKeyframes()
    table.sort(Keyframes, function(a, b)
        return a.Time < b.Time
    end)
    for _, Keyframe in ipairs(Keyframes) do
        for _, Pose in ipairs(Keyframe:GetDescendants()) do
            if Pose:IsA("Pose") and Pose.Weight > 0 and Pose.Parent then
                local ParentMotors = MotorMap[Pose.Parent.Name]
                local Motor = ParentMotors and ParentMotors[Pose.Name]

                if Motor then
                    Motors[Pose.Name] = Motor
                    Current[Pose.Name] = {
                        Motor = Motor,
                        CFrame = Pose.CFrame,
                        EasingStyle = Pose.EasingStyle,
                        EasingDirection = Pose.EasingDirection
                    }
                end
            end
        end
        Frames[#Frames+1] = {
            Time = Keyframe.Time,
            Poses = table.clone(Current)
        }
    end
    if #Frames == 0 then
        ShouldStop = true
        return Lib
    end
    for _, Data in pairs(Frames[1].Poses) do
        Data.Motor.Transform = Data.CFrame
    end
    if #Frames < 2 then
        ShouldStop = true
        return Lib
    end
    local FirstTime = Frames[1].Time
    local LastTime = Frames[#Frames].Time
    local Duration = LastTime - FirstTime
    local PlaybackTime = FirstTime
    local Elapsed = 0
    local Segment = 1
    local function ApplyFrame(Frame)
        for _, Data in pairs(Frame.Poses) do
            Data.Motor.Transform = Data.CFrame
        end
    end
    Connection = Services.RunService.Heartbeat:Connect(function(DeltaTime)
        if ShouldStop then return end
        Elapsed = Elapsed + DeltaTime
        if Time and Elapsed >= Time then
            Lib:Stop()
            return
        end
        PlaybackTime = PlaybackTime + (DeltaTime * Speed)
        if PlaybackTime >= LastTime then
            if Loop and Duration > 0 then
                PlaybackTime = FirstTime + ((PlaybackTime - FirstTime) % Duration)
                Segment = 1
            else
                ApplyFrame(Frames[#Frames])
                Lib:Stop()
                return
            end
        end
        while Segment < #Frames - 1 and PlaybackTime >= Frames[Segment+1].Time do
            Segment = Segment + 1
        end
        local Frame1, Frame2 = Frames[Segment], Frames[Segment+1]
        local Interval = Frame2.Time - Frame1.Time
        local Alpha = Interval > 0 and math.clamp((PlaybackTime - Frame1.Time) / Interval, 0, 1) or 1
        for Name, Motor in pairs(Motors) do
            local Start = Frame1.Poses[Name]
            local Finish = Frame2.Poses[Name]

            if Start or Finish then
                Start = Start or Finish
                Finish = Finish or Start
				local EasedAlpha
				if Start.EasingStyle == Enum.PoseEasingStyle.Constant then
				    EasedAlpha = Alpha >= 1 and 1 or 0
				else
				    EasedAlpha = Services.TweenService:GetValue(
				        Alpha,
				        PoseEasingStyles[Start.EasingStyle] or Enum.EasingStyle.Linear,
				        Enum.EasingDirection[Start.EasingDirection.Name]
				    )
				end
                Motor.Transform = Start.CFrame:Lerp(Finish.CFrame, EasedAlpha)
            end
        end
    end)
    function Lib:GetTime()
    	return PlaybackTime
    end
    return Lib
end
lib.LoadAccessory = function(self, Accessories, Character)
	if self ~= lib then Accessories = self end
	if type(Accessories) ~= "table" then return end
	if not Character and not plr.Character then return end
	task.spawn(function()
		local Group = {}
		local MaxLength = 200
		local function FireGroup()
			if #Group > 0 then
				Services.ReplicatedStorage["01_server"]:FireServer(
					"cmd",
					"-gh "..table.concat(Group, " ")
				)
				table.clear(Group)
				task.wait(2)
			end
		end
		for i = 1, #Accessories do
			local id = tostring(Accessories[i])
			local current = "-gh "..table.concat(Group, " ")
			local test = #Group > 0 and current.." "..id or "-gh "..id
			if #test > MaxLength then
				FireGroup()
			end
			Group[#Group+1] = id
		end
		FireGroup()
	end)
end
lib.WaitForAccessory = function(self, Settings)
	if self ~= lib then Settings = self end
	Settings = Settings or {}
	Settings.Parent = Settings.Parent or Settings[1]
	Settings.Count = Settings.Count or Settings[2]
	Settings.Timeout = Settings.Timeout or Settings[3]
	Settings.Callback = Settings.Callback or Settings[4]
	if not Settings.Parent then return end
	local results = {}
	local conn
	conn = Settings.Parent.ChildAdded:Connect(function(Child)
		if Child:IsA("Accessory") then
			results[#results+1] = Child
			if Settings.Callback then
				Settings.Callback(Child)
			end
	        if #results >= (Settings.Count or 1) then
	        	conn:Disconnect()
	        end
	    end
	end)
	local start = os.clock()
    while #results < (Settings.Count or 1) and os.clock() - start < (Settings.Timeout or 1) do
        task.wait()
    end
	return results
end
lib.CreateBody = function(self, Object, Position)
	if self ~= lib then Object = self Position = Object end
	if typeof(Object) ~= "Instance" or typeof(Position) ~= "Vector3" then return end
	workspace.FallenPartsDestroyHeight = 0/0
	if Object:FindFirstChild("SmoothBody", true) then return end
	if Object:IsA("BasePart") then
		local BodyPosition = Instance.new("BodyPosition", Object)
		BodyPosition.Position = Position
		BodyPosition.Name = "SmoothBody"
		BodyPosition.MaxForce = Vector3.new(40000000, 40000000, 4000000)
	elseif Object:IsA("Accessory") then
		if not Object:WaitForChild("Handle", 0.15) then return end
		local BodyPosition = Instance.new("BodyPosition", Object.Handle)
		BodyPosition.Position = Position
		BodyPosition.Name = "SmoothBody"
		BodyPosition.MaxForce = Vector3.new(40000000, 40000000, 4000000)
		task.spawn(function()
			while Object.Parent do
				local Handle = Object:FindFirstChild("Handle")
				if Handle then
					local AccessoryWeld = Handle:FindFirstChild("AccessoryWeld")
					if AccessoryWeld then
						AccessoryWeld:Destroy()
					end
				end
				task.wait()
			end
		end)
	elseif Object:IsA("Tool") then
		if not Object:WaitForChild("Handle", 0.15) then return end
		local BodyPosition = Instance.new("BodyPosition", Object.Handle)
		BodyPosition.Position = Position
		BodyPosition.Name = "SmoothBody"
		BodyPosition.MaxForce = Vector3.new(40000000, 40000000, 4000000)
	end
end
lib.GetCFrame = function(self, Object)
	if self ~= lib then Object = self end
	if typeof(Object) ~= "Instance" then return end
	if Object:IsA("BasePart") then
		return Object.CFrame
	elseif Object:IsA("Accessory") then
		local Handle = Object:FindFirstChild("Handle")
		if Handle and Handle:IsA("BasePart") then
			return Handle.CFrame
		else
			local BasePart = Object:FindFirstChildWhichIsA("BasePart", true)
			if BasePart then
				return BasePart.CFrame
			end
		end
	elseif Object:IsA("Tool") then
		local Handle = Object:FindFirstChild("Handle")
		if Handle and Handle:IsA("BasePart") then
			return Handle.CFrame
		else
			local BasePart = Object:FindFirstChildWhichIsA("BasePart", true)
			if BasePart then
				return BasePart.CFrame
			end
		end
	elseif Object:IsA("Model") then
		return Object:GetPivot()
	else
		local BasePart = Object:FindFirstChildWhichIsA("BasePart", true)
		if BasePart then
			return BasePart.CFrame
		end
	end
end
lib.SetCFrame = function(self, Object, _CFrame, RepRoot)
	if self ~= lib then Object = self _CFrame = Object RepRoot = _CFrame end
	if typeof(Object) ~= "Instance" or typeof(_CFrame) ~= "CFrame" then return end
	if Object:IsA("BasePart") then
		Object.CFrame = _CFrame
		local SmoothBody = Object:FindFirstChild("SmoothBody")
		if SmoothBody then
			SmoothBody.Position = _CFrame.Position
		end
		Object.Velocity = Vector3.new(0, 0.14, 0)
		if RepRoot and sethiddenproperty then
			sethiddenproperty(Object, "PhysicsRepRootPart", RepRoot)
		end
	elseif Object:IsA("Accessory") then
		local Handle = Object:FindFirstChild("Handle")
		if Handle and Handle:IsA("BasePart") then
			Handle.CFrame = _CFrame
			local SmoothBody = Handle:FindFirstChild("SmoothBody")
			if SmoothBody then
				SmoothBody.Position = _CFrame.Position
			end
			Handle.Velocity = Vector3.new(0, 0.14, 0)
			if RepRoot and sethiddenproperty then
				sethiddenproperty(Handle, "PhysicsRepRootPart", RepRoot)
			end
		end
	elseif Object:IsA("Tool") then
		local Handle = Object:FindFirstChild("Handle")
		if Handle and Handle:IsA("BasePart") then
			Handle.CFrame = _CFrame
			local SmoothBody = Handle:FindFirstChild("SmoothBody")
			if SmoothBody then
				SmoothBody.Position = _CFrame.Position
			end
			Handle.Velocity = Vector3.new(0, 0.14, 0)
			if RepRoot and sethiddenproperty then
				sethiddenproperty(Handle, "PhysicsRepRootPart", RepRoot)
			end
		end
	end
end
lib.GetSize = function(self, Object)
	if self ~= lib then Object = self end
	if typeof(Object) ~= "Instance" then return end
	if Object:IsA("BasePart") then
		return Object.Size
	elseif Object:IsA("Model") then
		return Object:GetExtentsSize()
	elseif Object:IsA("Accessory") then
		local Handle = Object:FindFirstChild("Handle")
		if Handle and Handle:IsA("BasePart") then
			return Handle.Size
		else
			local BasePart = Object:FindFirstChildWhichIsA("BasePart", true)
			if BasePart then
				return BasePart.Size
			end
		end
	elseif Object:IsA("Tool") then
		local Handle = Object:FindFirstChild("Handle")
		if Handle and Handle:IsA("BasePart") then
			return Handle.Size
		else
			local BasePart = Object:FindFirstChildWhichIsA("BasePart", true)
			if BasePart then
				return BasePart.Size
			end
		end
	else
		local BasePart = Object:FindFirstChildWhichIsA("BasePart", true)
		if BasePart then
			return BasePart.Size
		end
	end
end
lib.ReanimateAccessory = function(self, Accessories, Character)
	if self ~= lib then Accessories = self end
	if type(Accessories) ~= "table" then return end
	if not plr.Character and not Character then return end
	local Ids = {}
	local Indexes = {}
	local Count = 0
	
	for Index, Value in pairs(Accessories) do
		if Value ~= 0 then
			Count = Count + 1
			Ids[Count] = Value
			Indexes[Count] = Index
		end
	end
	lib:LoadAccessory(Ids)
	local Loaded = lib:WaitForAccessory({Parent = Character or plr.Character, Count = Count, Timeout = Count, Callback = function(Child)
		if Child:IsA("Accessory") then
			lib:CreateBody(Child, Child:FindFirstChild("Handle") and Child.Handle.Position or Vector3.new())
		end
	end})
	local Accessorys = {}
	for Index, Value in pairs(Loaded) do
		Accessorys[Indexes[Index]] = Value or false
	end
	task.spawn(function()
		task.wait(1.5)
		Services.ReplicatedStorage["01_server"]:FireServer("cmd", "-net")
	end)
	task.wait(0.05)
	return Accessorys
end
lib.ReanimateCharacter = function(self, Character)
	if self ~= lib then Character = self end
	if not Character or not plr.Character then return end
	local char = plr.Character
	local hum = char and char:FindFirstChildWhichIsA("Humanoid")
	local Thum = Character and Character:FindFirstChildWhichIsA("Humanoid")
	if not hum or hum.Health <= 0 or not Thum or Thum.Health <= 0 then return end
	local Reanimation = {}
	local ReplicateObject = {}
	for Index1, Value1 in pairs(Character:GetChildren()) do
		if Value1:IsA("BasePart") or Value1:IsA("Accessory") then
			for Index1, Value2 in pairs(char:GetChildren()) do
				if Value2:IsA("BasePart") or Value2:IsA("Accessory") and not ReplicateObject[Value2] then
					if lib:IsInstanceEqual(Value1, Value2) then
						ReplicateObject[Value2] = {Value1, Value2}
					end
				end
			end
		end
	end
	for Index, Value in pairs(char:GetChildren()) do
		if Value:IsA("BasePart") or Value:IsA("Accessory") then
			lib:CreateBody(Value, lib:GetCFrame(Value).Position)
		end
	end
	for Index, Value in pairs(hum:GetChildren()) do
		if Value.Name ~= "mFolder" and Value.Name ~= "Animator" then
			Value:Destroy()
		end
	end
	for Index, Value in pairs(Thum:GetChildren()) do
		if Value.Name ~= "mFolder" and Value.Name ~= "Animator" then
			Value:Destroy()
		end
	end
	workspace.CurrentCamera.CameraSubject = Character
	plr.Character = Character
	Humanoid.Health = 0
	local Connection = lib:FastestLoop(function()
		for Index, Value in pairs(ReplicateObject) do
			if Value[1] and Value[2] then
				lib:SetCFrame(Value[2], lib:GetCFrame(Value[1]))
				if Value[1]:IsA("BasePart") and Value[2]:IsA("BasePart") then
					Value[2].CanCollide = false
					Value[2].AssemblyAngularVelocity = Vector3.zero
				end
				if Value[2]:IsA("Accessory") then
					local Handle = Value[2]:FindFirstChild("Handle")
					if Handle then
						Handle.CanCollide = false
						Handle.AssemblyAngularVelocity = Vector3.zero
					end
				end
			end
		end
	end)
	function Reanimation:Disconnect()
		if Connection then Connection:Disconnect() end
	end
	return Reanimation
end
lib.FastestLoop = function(self, Function)
	if self ~= lib then Function = self end
	if type(Function) ~= "function" then return end
	local Settings = {}
	local Connections = {}
	Connections[#Connections+1] = Services.RunService.RenderStepped:Connect(Function)
	Connections[#Connections+1] = Services.RunService.PostSimulation:Connect(Function)
	Connections[#Connections+1] = Services.RunService.PreSimulation:Connect(Function)
	Connections[#Connections+1] = Services.RunService.Heartbeat:Connect(Function)
	Connections[#Connections+1] = Services.RunService.PreRender:Connect(Function)
	Connections[#Connections+1] = Services.RunService.PreAnimation:Connect(Function)
	function Settings:Disconnect()
		for Index, Value in ipairs(Connections) do
			Value:Disconnect()
		end
	end
	return Settings
end
lib.GetHumanoidRootPart = function(self, Player)
	if self ~= lib then Player = self end
	if typeof(Player) ~= "Instance" or not Player:IsA("Player") then return end
	return Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
end
lib.GetHumanoid = function(self, Player)
	if self ~= lib then Player = self end
	if typeof(Player) ~= "Instance" or not Player:IsA("Player") then return end
	return Player.Character and Player.Character:FindFirstChildWhichIsA("Humanoid")
end
lib.GetCharacter = function(self, Player)
	if self ~= lib then Player = self end
	if not Player or typeof(Player) ~= "Instance" or not Player:IsA("Player") then return end
	return Player.Character
end
lib.FindPlayer = function(self, Name, SearchDisplayName, If)
	if self ~= lib then Name = self SearchDisplayName = Name If = SearchDisplayName end
	if type(Name) ~= "string" then return end
	for Index, Value in ipairs(Services.Players:GetPlayers()) do
		if Value.Name:lower():find(Name:lower()) or (SearchDisplayName and Value.DisplayName:lower():find(Name:lower())) then
			if typeof(If) ~= "table" or (not If.Humanoid or lib.GetHumanoid(Value)) and (not If.HumanoidRootPart or lib.GetHumanoidRootPart(Value)) then
				return Value
			end
		end
	end
end
lib.ReplaceMotor6DWithWeld = function(self, Object)
	if self ~= lib then Object = self end
	if typeof(Object) ~= "Instance" then return end
	if not Object:IsA("Motor6D") then return end
	local Weld = Instance.new("Weld", Object.Parent)
	Weld.Name = Object.Name
	Weld.C0 = Object.C0
	Weld.C1 = Object.C1
	Weld.Part0 = Object.Part0
	Weld.Part1 = Object.Part1
	Weld.Enabled = Object.Enabled
	Object:Destroy()
	return Weld
end
lib.ReplaceWeldWithMotor6D = function(self, Object)
	if self ~= lib then Object = self end
	if typeof(Object) ~= "Instance" then return end
	if not Object:IsA("Weld") and not Object:IsA("WeldConstraint") then return end
	local Motor6D = Instance.new("Motor6D", Object.Parent)
	Motor6D.Name = Object.Name
	Motor6D.C0 = Object.C0
	Motor6D.C1 = Object.C1
	Motor6D.Part0 = Object.Part0
	Motor6D.Part1 = Object.Part1
	Motor6D.Enabled = Object.Enabled
	Object:Destroy()
	return Motor6D
end
lib.Weld = function(self, Object1, Object2)
    if self ~= lib then Object1 = self Object2 = Object1 end
    if typeof(Object1) ~= "Instance" or typeof(Object2) ~= "Instance" then return end
    local BasePart1, BasePart2
    if Object1:IsA("BasePart") then
        BasePart1 = Object1
    elseif Object1:IsA("Accessory") then
        BasePart1 = Object1:FindFirstChild("Handle")
        if not BasePart1 then
            BasePart1 = Object1:FindFirstChildWhichIsA("BasePart", true)
        end
    elseif Object1:IsA("Tool") then
        BasePart1 = Object1:FindFirstChild("Handle")
        if not BasePart1 then
            BasePart1 = Object1:FindFirstChildWhichIsA("BasePart", true)
        end
    else
        BasePart1 = Object1:FindFirstChildWhichIsA("BasePart", true)
    end
    if Object2:IsA("BasePart") then
        BasePart2 = Object2
    elseif Object2:IsA("Accessory") then
        BasePart2 = Object2:FindFirstChild("Handle")
        if not BasePart2 then
            BasePart2 = Object2:FindFirstChildWhichIsA("BasePart", true)
        end
    elseif Object2:IsA("Tool") then
        BasePart2 = Object2:FindFirstChild("Handle")
        if not BasePart2 then
            BasePart2 = Object2:FindFirstChildWhichIsA("BasePart", true)
        end
    else
        BasePart2 = Object2:FindFirstChildWhichIsA("BasePart", true)
    end
    local Weld = Instance.new("Weld")
    Weld.Part0 = BasePart1
    Weld.Part1 = BasePart2
    return Weld
end
lib.Clone = function(self, Object)
	if self ~= lib then Object = self end
	if typeof(Object) ~= "Instance" then return end
	if Object.Archivable then
		return Object:Clone()
	else
		Object.Archivable = true
		local Clone = Object:Clone()
		Object.Archivable = false
		return Clone
	end
end
lib.RandomString = function(self, Length, PossibleText)
	if self ~= lib then Length = self PossibleText = Length end
	Length = tonumber(Length) or 0
	PossibleText = type(PossibleText) == "string" and PossibleText or "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
    local Result = ""
    for i = 1, Length do
        local Index = math.random(1, #PossibleText)
        Result = Result..PossibleText:sub(Index, Index)
    end
    return Result
end
lib.IsInstanceEqual = function(self, Object1, Object2)
	if self ~= lib then Object1 = self Object2 = Object1 end
	if typeof(Object1) ~= "Instance" or typeof(Object2) ~= "Instance" then return false end
	if Object1.ClassName ~= Object2.ClassName then return false end
	if Object1.Name ~= Object2.Name then return false end
	if Object1:IsA("BasePart") then
		if Object1.Size ~= Object2.Size then return false end
		if Object1.Color ~= Object2.Color then return false end
		if Object1:IsA("MeshPart") then
			if Object1.MeshId ~= Object2.MeshId then return false end
			if Object1.TextureID ~= Object2.TextureID then return false end
		end
		for Index, Mesh1 in Object1:GetChildren() do
            if Mesh1:IsA("SpecialMesh") then
                local Mesh2 = Object2:FindFirstChildOfClass("SpecialMesh")
                if not Mesh2 then return false end
                if Mesh1.MeshId ~= Mesh2.MeshId then return false end
                if Mesh1.TextureId ~= Mesh2.TextureId then return false end
                if Mesh1.VertexColor ~= Mesh2.VertexColor then return false end
                if Mesh1.Scale ~= Mesh2.Scale then return false end
                if Mesh1.Offset ~= Mesh2.Offset then return false end
            end
        end
	elseif Object1:IsA("Accessory") then
		local Handle1 = Object1:FindFirstChild("Handle")
		local Handle2 = Object2:FindFirstChild("Handle")
		if (Handle1 and true or false) ~= (Handle2 and true or false) then return false end
		if Handle1 and Handle2 and Handle1:IsA("BasePart") and Handle2:IsA("BasePart") then
			if Handle1.Size ~= Handle2.Size then return false end
			if Handle1.Color ~= Handle2.Color then return false end
			if Handle1:IsA("MeshPart") then
				if Handle1.MeshId ~= Handle2.MeshId then return false end
				if Handle1.TextureID ~= Handle2.TextureID then return false end
			end
			for Index, Mesh1 in Handle1:GetChildren() do
	            if Mesh1:IsA("SpecialMesh") then
	                local Mesh2 = Handle2:FindFirstChildOfClass("SpecialMesh")
	                if not Mesh2 then return false end
	                if Mesh1.MeshId ~= Mesh2.MeshId then return false end
	                if Mesh1.TextureId ~= Mesh2.TextureId then return false end
	                if Mesh1.VertexColor ~= Mesh2.VertexColor then return false end
	                if Mesh1.Scale ~= Mesh2.Scale then return false end
	                if Mesh1.Offset ~= Mesh2.Offset then return false end
	            end
	        end
		end
	elseif Object1:IsA("Tool") then
		local Handle1 = Object1:FindFirstChild("Handle")
		local Handle2 = Object2:FindFirstChild("Handle")
		if (Handle1 and true or false) ~= (Handle2 and true or false) then return false end
		if Handle1 and Handle2 and Handle1:IsA("BasePart") and Handle2:IsA("BasePart") then
			if Handle1.Size ~= Handle2.Size then return false end
			if Handle1.Color ~= Handle2.Color then return false end
			if Handle1:IsA("MeshPart") then
				if Handle1.MeshId ~= Handle2.MeshId then return false end
				if Handle1.TextureID ~= Handle2.TextureID then return false end
			end
			for Index, Mesh1 in Handle1:GetChildren() do
	            if Mesh1:IsA("SpecialMesh") then
	                local Mesh2 = Handle2:FindFirstChildOfClass("SpecialMesh")
	                if not Mesh2 then return false end
	                if Mesh1.MeshId ~= Mesh2.MeshId then return false end
	                if Mesh1.TextureId ~= Mesh2.TextureId then return false end
	                if Mesh1.VertexColor ~= Mesh2.VertexColor then return false end
	                if Mesh1.Scale ~= Mesh2.Scale then return false end
	                if Mesh1.Offset ~= Mesh2.Offset then return false end
	            end
	        end
		end
	end
	return true
end
lib.Request = function(self, Options)
	if self ~= lib then Options = self end
	Options = Options or {}
	Options.Url = Options.Url or Options.URL
	Options.URL = nil
	Options.Method = Options.Method or "GET"
	Options.Headers = Options.Headers or {}
	if typeof(Options.Body) == "table" then
		Options.Body = Services.HttpService:JSONEncode(Options.Body)
		Options.Headers["Content-Type"] = "application/json"
	end
	local Success, response = pcall(RequestFunction, Options)
	local Result = {
		Success = false,
		StatusCode = 0,
		Body = "",
		Json = nil,
		Headers = {},
		JsonSuccess = false
	}
	if not Success or type(response) ~= "table" then
		Result.Body = tostring(response)
		return Result
	end
	Result.Body = response.Body or response.body or ""
	Result.StatusCode = response.StatusCode or response.Status or response.status or 0
	Result.Headers = response.Headers or response.headers or {}
	Result.Success = Result.StatusCode >= 200 and Result.StatusCode < 300
	local ok, decoded = pcall(function()
		return Services.HttpService:JSONDecode(Result.Body)
	end)
	if ok and type(decoded) == "table" then
		Result.Json = decoded
		Result.JsonSuccess = true
	end
	return Result
end
lib.PathToObject = function(self, Path)
	if self ~= lib then Path = self end
    if type(Path) ~= "string" then return end
    local Success, Result = pcall(function()
        local Position = 1
        local Length = #Path
        local function Peek()
            return Path:sub(Position, Position)
        end
        local function SkipSpace()
            while Position <= Length and Peek():match("%s") do
                Position = Position + 1
            end
        end
        local function ReadString()
            local Quote = Peek()
            Position = Position + 1
            local Buffer = {}
            while true do
                if Position > Length then
                    error("Unterminated string")
                end
                local Char = Peek()
                if Char == "\\" then
                    Position = Position + 1
                    local Next = Peek()
                    if Next == "n" then Next = "\n"
                    elseif Next == "t" then Next = "\t"
                    elseif Next == "r" then Next = "\r" end
                    Buffer[#Buffer+1] = Next
                elseif Char == Quote then
                    Position = Position + 1
                    break
                else
                    Buffer[#Buffer+1] = Char
                end
                Position = Position + 1
            end
            return table.concat(Buffer)
        end
        local function ReadNumber()
            local Text = Path:match("^-?%d+%.?%d*", Position)
            if not Text then
                error("Invalid number")
            end
            Position = Position + #Text
            return tonumber(Text)
        end
        local function ReadBracket()
            Position = Position + 1
            SkipSpace()
            local Value
            local Char = Peek()
            if Char == '"' or Char == "'" then
                Value = ReadString()
            else
                Value = ReadNumber()
            end
            SkipSpace()
            if Peek() ~= "]" then
                error("Expected ']'")
            end
            Position = Position + 1
            return Value
        end
        local function ReadDotName()
            local Start = Position
            while Position <= Length do
                local Char = Peek()
                if Char == "." or Char == ":" or Char == "[" or Char == "(" then
                    break
                end
                Position = Position + 1
            end
            local Name = Path:sub(Start, Position - 1):match("^%s*(.-)%s*$")
            if Name == "" then
                error("Empty name")
            end
            return Name
        end
        local function ReadArguments()
            SkipSpace()
            if Peek() ~= "(" then
                error("Expected '('")
            end
            Position = Position + 1
            local Args, Count = {}, 0
            SkipSpace()
            if Peek() == ")" then
                Position = Position + 1
                return Args, 0
            end
            while true do
                SkipSpace()
                local Char = Peek()
                local Value
                if Char == '"' or Char == "'" then
                    Value = ReadString()
                elseif Char:match("[%d%-]") then
                    Value = ReadNumber()
                elseif Path:sub(Position, Position + 3) == "true" then
                    Value = true
                    Position = Position + 4
                elseif Path:sub(Position, Position + 4) == "false" then
                    Value = false
                    Position = Position + 5
                elseif Path:sub(Position, Position + 2) == "nil" then
                    Value = nil
                    Position = Position + 3
                else
                    error("Invalid argument")
                end
                Count = Count + 1
                Args[Count] = Value
                SkipSpace()
                local Next = Peek()
                Position = Position + 1
                if Next == ")" then
                    break
                elseif Next ~= "," then
                    error("Expected ',' or ')'")
                end
            end
            return Args, Count
        end
        local function Member(Object, Key)
            local Kind = typeof(Object)
            if Kind == "Instance" then
                if type(Key) ~= "string" then
                    return
                end
                local Ok, Value = pcall(function()
                    return Object[Key]
                end)
                if Ok and Value ~= nil then
                    return Value
                end
                return Object:FindFirstChild(Key)
            elseif Kind == "table" then
                return Object[Key]
            end
            return
        end
        local function Index(Object, Key)
            if typeof(Object) == "Instance" and type(Key) == "string" then
                return Object:FindFirstChild(Key) or Member(Object, Key)
            end
            return Member(Object, Key)
        end
        SkipSpace()
        local Object = game

        if Peek() == "[" then
            Object = Index(game, ReadBracket())
        else
            local Start = Position
            while Position <= Length do
                local Char = Peek()
                if Char == "." or Char == ":" or Char == "[" then
                    break
                end
                Position = Position + 1
            end
            local First = Path:sub(Start, Position - 1):match("^%s*(.-)%s*$")
            if First == "game" then
                Object = game
            elseif First == "workspace" or First == "Workspace" then
                Object = workspace
            elseif First == "script" then
                Object = script
            elseif First == "LocalPlayer" then
                Object = Services.Players.LocalPlayer
            else
                local Ok, Service = pcall(game.GetService, game, First)
                Object = (Ok and Service) or game:FindFirstChild(First)
            end
        end
        while Object ~= nil do
            SkipSpace()
            if Position > Length then
                break
            end
            local Char = Peek()
            if Char == "." then
                Position = Position + 1
                Object = Member(Object, ReadDotName())
            elseif Char == "[" then
                Object = Index(Object, ReadBracket())
            elseif Char == ":" then
                Position = Position + 1
                SkipSpace()
                local Method = Path:match("^[%a_][%w_]*", Position)
                if not Method then
                    error("Invalid method name")
                end
                Position = Position + #Method
                if not AllowedMethods[Method] then
                    error("Unsupported method: "..Method)
                end
                if typeof(Object) ~= "Instance" then
                    error("Method call on non-instance")
                end
                local Args, Count = ReadArguments()
                Object = Object[Method](Object, table.unpack(Args, 1, Count))
            else
                error("Unexpected character: "..Char)
            end
        end
        return Object
    end)
    if Success then return Result end
    return
end
lib.GetFullPath = function(self, Instance)
	if self ~= lib then Instance = self end
	if typeof(Instance) ~= "Instance" then return end
    local Path = {}
    local Current = Instance
    while Current and Current ~= game do
        local Parent = Current.Parent
        local Name = Current.Name
        local SameName = {}
        local Index = 0
        if Parent then
            for i, Child in ipairs(Parent:GetChildren()) do
                if Child.Name == Name then
                	SameName[#SameName+1] = Child
                    if Child == Current then
                        Index = i
                    end
                end
            end
        end
        if #SameName > 1 then
            table.insert(Path, 1, ":GetChildren()["..Index.."]")
        elseif Name:match("^[%a_][%w_]*$") then
            table.insert(Path, 1, "."..Name)
        else
            table.insert(Path, 1, "["..string.format("%q", Name).."]")
        end
        Current = Parent
    end
    local Result = table.concat(Path)
    if Instance == workspace then
        return "workspace"
    elseif Instance:IsDescendantOf(workspace) then
        return "workspace"..Result:sub(#workspace.Name + 2)
    end
    return "game"..Result
end
lib.ConnectToServer = function(self, UserId)
    if self ~= lib then UserId = self end
    if type(UserId) ~= "string" then return end
    local Ok, WS = pcall(function()
        return WebSocket.connect("wss"..CommunicatorServer.."?userid="..UserId)
    end)
    if not Ok then return end
    return WS
end
lib.GetConnectedUser = function()
    local Ok, Data = pcall(function()
        return Services.HttpService:JSONDecode(game:HttpGet("http"..CommunicatorServer.."/users"))
    end)
    if Ok and type(Data) == "table" then return Data end
end
lib.ToString = function(self, Value, Store, Indent)
	if self ~= lib then Value = self Store = Value Indent = Store end
	Indent = Indent or 0
	local Type = typeof(Value)
	if Type == "Vector2" then
		return "Vector2.new("..(Value==Vector2.new()and ")" or Value.X..", "..Value.Y..")")
	elseif Type == "Vector3" then
		return "Vector3.new("..(Value==Vector3.new()and ")" or Value.X..", "..Value.Y..", "..Value.Z..")")
	elseif Type == "CFrame" then
		local X, Y, Z, R00, R01, R02, R10, R11, R12, R20, R21, R22 = Value:GetComponents()
		return "CFrame.new("..(Value==CFrame.new()and ")" or X..", "..Y..", "..Z..", "..R00..", "..R01..", "..R02..", "..R10..", "..R11..", "..R12..", "..R20..", "..R21..", "..R22..")")
	elseif Type == "Vector2int16" then
		return "Vector2int16.new("..(Value==Vector2int16.new()and ")" or Value.X..", "..Value.Y..")")
	elseif Type == "Vector3int16" then
		return "Vector3int16.new("..(Value==Vector3int16.new()and ")" or Value.X..", "..Value.Y..", "..Value.Z..")")
	elseif Type == "Color3" then
		return "Color3.new("..(Value==Color3.new()and ")" or Value.R..", "..Value.G..", "..Value.B..")")
	elseif Type == "BrickColor" then
		return "BrickColor.new("..string.format("%q", Value.Name)..")"
	elseif Type == "UDim" then
		return "UDim.new("..(Value==UDim.new()and ")" or Value.Scale..", "..Value.Offset..")")
	elseif Type == "UDim2" then
		return "UDim2.new("..(Value==UDim2.new()and ")" or Value.X.Scale..", "..Value.X.Offset..", "..Value.Y.Scale..", "..Value.Y.Offset..")")
	elseif Type == "Rect" then
		return "Rect.new("..(Value==Rect.new()and ")" or Value.Min.X..", "..Value.Min.Y..", "..Value.Max.X..", "..Value.Max.Y..")")
	elseif Type == "NumberRange" then
		return "NumberRange.new("..Value.Min..", "..Value.Max..")"
	elseif Type == "Ray" then
		return "Ray.new("..lib:ToString(Value.Origin)..", "..lib:ToString(Value.Direction)..")"
	elseif Type == "NumberSequence" then
		local Points = {}
		for _, Point in ipairs(Value.Keypoints) do
			Points[#Points+1] = "NumberSequenceKeypoint.new("..Point.Time..", "..Point.Value..", "..Point.Envelope..")"
		end
		return "NumberSequence.new({"..table.concat(Points, ", ").."})"
	elseif Type == "ColorSequence" then
		local Points = {}
		for _, Point in ipairs(Value.Keypoints) do
			Points[#Points+1] = "ColorSequenceKeypoint.new("..Point.Time..", "..lib:ToString(Point.Value)..")"
		end
		return "ColorSequence.new({"..table.concat(Points, ", ").."})"
	elseif Type == "EnumItem" then
		return tostring(Value)
	elseif Type == "Enum" then
		return "Enum."..tostring(Value)
	elseif Type == "Instance" then
		return (Store and Store[Value]) or (Value == game and "game" or Value == workspace and "workspace") or "nil"
	elseif Type == "string" then
		return lib:QuoteString(Value)
	elseif Type == "number" or Type == "boolean" or Type == "nil" then
		return tostring(Value)
	elseif Type == "table" then
		local Result = "{"
		local NextIndent = Indent + 1
		local Padding = string.rep("\t", NextIndent)
		local Length = 0
		while Value[Length+1] ~= nil do
			Length = Length + 1
		end
		for Position = 1, Length do
			Result = Result.."\n"..Padding..lib:ToString(Value[Position], Store, NextIndent)..","
		end
		for Index, Value in pairs(Value) do
			local IsArrayKey = typeof(Index) == "number" and Index >= 1 and Index <= Length and Index % 1 == 0
			if not IsArrayKey then
				Result = Result.."\n"..Padding
				if typeof(Index) == "string" and Index:match("^[%a_][%w_]*$") then
					Result = Result..Index
				else
					Result = Result.."["..lib:ToString(Index, Store, NextIndent).."]"
				end
				Result = Result.." = "..lib:ToString(Value, Store, NextIndent)..","
			end
		end
		if next(Value) then
			Result = Result.."\n"..string.rep("\t", Indent)
		end
		return Result.."}"
	end
	return lib:QuoteString(tostring(Value))
end
lib.QuoteString = function(self, String)
	if self ~= lib then String = self end
	if type(String) ~= "string" then return end
	local Level = 0
	while String:find("%]"..string.rep("=", Level).."%]") do
		Level = Level + 1
	end
	local Equal = string.rep("=", Level)
	if Level == 0 and not String:find("[\n\r]") then
		return '"'..String:gsub("\\", "\\\\"):gsub('"', '\\"')..'"'
	end
	return "["..Equal.."["..String.."]"..Equal.."]"
end
lib.TableToString = function(self, Table, Indent)
	if self ~= lib then Table, Indent = self, Table end
	if typeof(Table) ~= "table" then return end
	Indent = Indent or 0
	local Type = typeof(Table)
	if Type == "Vector2" then
		return "Vector2.new("..(Table==Vector2.new()and ")" or Table.X..", "..Table.Y..")")
	elseif Type == "Vector3" then
		return "Vector3.new("..(Table==Vector3.new()and ")" or Table.X..", "..Table.Y..", "..Table.Z..")")
	elseif Type == "CFrame" then
		local X, Y, Z, R00, R01, R02, R10, R11, R12, R20, R21, R22 = Table:GetComponents()
		return "CFrame.new("..(Table==CFrame.new()and ")" or X..", "..Y..", "..Z..", "..R00..", "..R01..", "..R02..", "..R10..", "..R11..", "..R12..", "..R20..", "..R21..", "..R22..")")
	elseif Type == "Vector2int16" then
		return "Vector2int16.new("..(Table==Vector2int16.new()and ")" or Table.X..", "..Table.Y..")")
	elseif Type == "Vector3int16" then
		return "Vector3int16.new("..(Table==Vector3int16.new()and ")" or Table.X..", "..Table.Y..", "..Table.Z..")")
	elseif Type == "Color3" then
		return "Color3.new("..(Table==Color3.new()and ")" or Table.R..", "..Table.G..", "..Table.B..")")
	elseif Type == "BrickColor" then
		return "BrickColor.new("..string.format("%q", Table.Name)..")"
	elseif Type == "UDim" then
		return "UDim.new("..(Table==UDim.new()and ")" or Table.Scale..", "..Table.Offset..")")
	elseif Type == "UDim2" then
		return "UDim2.new("..(Table==UDim2.new()and ")" or Table.X.Scale..", "..Table.X.Offset..", "..Table.Y.Scale..", "..Table.Y.Offset..")")
	elseif Type == "Rect" then
		return "Rect.new("..(Table==Rect.new()and ")" or Table.Min.X..", "..Table.Min.Y..", "..Table.Max.X..", "..Table.Max.Y..")")
	elseif Type == "NumberRange" then
		return "NumberRange.new("..Table.Min..", "..Table.Max..")"
	elseif Type == "Ray" then
		return "Ray.new("..lib:ToString(Table.Origin)..", "..lib:ToString(Table.Direction)..")"
	elseif Type == "NumberSequence" then
		local Points = {}
		for _, Point in ipairs(Table.Keypoints) do
			Points[#Points+1] = "NumberSequenceKeypoint.new("..Point.Time..", "..Point.Table..", "..Point.Envelope..")"
		end
		return "NumberSequence.new({"..table.concat(Points, ", ").."})"
	elseif Type == "ColorSequence" then
		local Points = {}
		for _, Point in ipairs(Table.Keypoints) do
			Points[#Points+1] = "ColorSequenceKeypoint.new("..Point.Time..", "..lib:ToString(Point.Table)..")"
		end
		return "ColorSequence.new({"..table.concat(Points, ", ").."})"
	elseif Type == "EnumItem" then
		return tostring(Table)
	elseif Type == "Enum" then
		return "Enum."..tostring(Table)
	elseif Type == "Instance" then
		return (Table == game and "game" or Table == workspace and "workspace") or "nil"
	elseif Type == "string" then
		return lib:QuoteString(Table)
	elseif Type == "number" or Type == "boolean" or Type == "nil" then
		return tostring(Table)
	elseif Type == "table" then
		local Result = "{"
		local NextIndent = Indent + 1
		local Padding = string.rep("\t", NextIndent)
		local Length = 0
		while Table[Length+1] ~= nil do
			Length = Length + 1
		end
		for Position = 1, Length do
			Result = Result.."\n"..Padding..lib:TableToString(Table[Position], NextIndent)..","
		end
		for Index, Value in pairs(Table) do
			local IsArrayKey = typeof(Index) == "number" and Index >= 1 and Index <= Length and Index % 1 == 0
			if not IsArrayKey then
				Result = Result.."\n"..Padding
				if typeof(Index) == "string" and Index:match("^[%a_][%w_]*$") then
					Result = Result..Index
				else
					Result = Result.."["..lib:TableToString(Index, NextIndent).."]"
				end
				Result = Result.." = "..lib:TableToString(Value, NextIndent)..","
			end
		end
		if next(Table) then
			Result = Result.."\n"..string.rep("\t", Indent)
		end
		return Result.."}"
	end
	return lib:QuoteString(tostring(Table))
end
lib.PrintTable = function(self, Table)
	if self ~= lib then Table = self end
	if typeof(Table) ~= "table" then return end
	for Index, Value in pairs(Table) do
		print("Index: ", Index, "Value: ", Value)
	end
end
lib.InstanceToSource = function(self, Object)
	if self ~= lib then Object = self end
	if typeof(Object) ~= "Instance" then return end
	local Source = {}
	local UsedKeys = {}
	local function GetKey(Name)
		local Key = Name
		local Count = 0
		while UsedKeys[Key] do
			Count = Count + 1
			Key = Name..Count
		end
		UsedKeys[Key] = true
		return Key
	end
	local function Build(Current, ParentKey)
		local Key = GetKey(Current.Name)
		local Path = string.format("Instances[%q]", Key)
		if ParentKey then
			Source[#Source+1] = "\n"..Path..' = Instance.new("'..Current.ClassName..'", '..string.format("Instances[%q]", ParentKey)..')'
		else
			Source[#Source+1] = "\n"..Path..' = Instance.new("'..Current.ClassName..'")'
		end
		for Index, Value in pairs(lib:GetWritableProperties(Current)) do
			if Index ~= "Parent" then
				Source[#Source+1] = Path..'["'..Index..'"] = '..lib:ToString(Value)
			end
		end
		for Index, Child in ipairs(Current:GetChildren()) do
			Build(Child, Key)
		end
		return Key
	end
	Source[#Source+1] = "local Instances = {}"
	local RootKey = Build(Object)
	Source[#Source+1] = string.format("return Instances[%q]", RootKey)
	return table.concat(Source, "\n")
end
lib.GetMethods = function(self, Value)
	if self ~= lib then Value = self end
	local Object if typeof(Value) == "Instance" then Object = Value Value = Value.ClassName else Value = tostring(Value)end
	local Method = {}
	local Members = Services.ReflectionService:GetMethodsOfClass(type(Value) == "string" and Value or Value.ClassName)
	if not Members then return Method end
	for Index, Member in pairs(Members) do
		if Object then
			pcall(function()
				Method[Member.Name] = Object[Member.Name]
			end)
		else
			Method[#Method+1] = Member.Name
		end
	end
	return Method
end
lib.GetEvents = function(self, Value)
	if self ~= lib then Value = self end
	local Object if typeof(Value) == "Instance" then Object = Value Value = Value.ClassName else Value = tostring(Value)end
	local Method = {}
	local Members = Services.ReflectionService:GetEventsOfClass(type(Value) == "string" and Value or Value.ClassName)
	if not Members then return Method end
	for Index, Member in pairs(Members) do
		if Object then
			pcall(function()
				Method[Member.Name] = Object[Member.Name]
			end)
		else
			Method[#Method+1] = Member.Name
		end
	end
	return Method
end
lib.GetWritableProperties = function(self, Value)
	if self ~= lib then Value = self end
	local Object if typeof(Value) == "Instance" then Object = Value Value = Value.ClassName else Value = tostring(Value)end
	if not APIDump then
		APIDump = Services.HttpService:JSONDecode(game:HttpGet("https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/API-Dump.json"))
		InstanceClasses = {}
		for Index, Value in APIDump.Classes do
			InstanceClasses[Value.Name] = Value
		end
	end
	local Class = InstanceClasses[Value]
	local SeenProperty = {}
	local Properties = {}
	while Class do
		for Index, Value in Class.Members do
			if Value.MemberType == "Property" and not SeenProperty[Value.Name] then
				SeenProperty[Value.Name] = true
				local Tags = Value.Tags or {}
				local IsWritable = not table.find(Tags, "ReadOnly") and not table.find(Tags, "NotScriptable") and not table.find(Tags, "Deprecated") and Value.Security.Write == "None"
				if IsWritable then
					if Object then
						pcall(function()
							Properties[Value.Name] = Object[Value.Name]
						end)
					else
						Properties[#Properties+1] = Value.Name
					end
				end
			end
		end
		Class = InstanceClasses[Class.Superclass]
	end
	return Properties
end
lib.GetReadOnlyProperties = function(self, Value)
	if self ~= lib then Value = self end
	local Object if typeof(Value) == "Instance" then Object = Value Value = Value.ClassName else Value = tostring(Value) end
	if not APIDump then
		APIDump = Services.HttpService:JSONDecode(game:HttpGet("https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/API-Dump.json"))
		InstanceClasses = {}
		for Index, Value in APIDump.Classes do
			InstanceClasses[Value.Name] = Value
		end
	end
	local Class = InstanceClasses[Value]
	local SeenProperty = {}
	local Properties = {}
	while Class do
		for Index, Value in Class.Members do
			if Value.MemberType == "Property" and not SeenProperty[Value.Name] then
				SeenProperty[Value.Name] = true
				local Tags = Value.Tags or {}
				local IsReadOnly = table.find(Tags, "ReadOnly") ~= nil and not table.find(Tags, "NotScriptable")
				if IsReadOnly then
					if Object then
						pcall(function()
							Properties[Value.Name] = Object[Value.Name]
						end)
					else
						Properties[#Properties+1] = Value.Name
					end
				end
			end
		end
		Class = InstanceClasses[Class.Superclass]
	end
	return Properties
end
lib.GetHiddenProperty = function(self, Object, Property)
	if self ~= lib then Object = self Property = Object end
	if typeof(Object) ~= "Instance" or type(Property) ~= "string" then return nil, false end
	local Ok, Res = pcall(function()
		return Object[Property]
	end)
	if Ok then return Res, true end
	if gethiddenproperty then
		local Ok, Res = pcall(gethiddenproperty, Object, Property)
		if Ok then return Res, true end
	end
	if isscriptable and setscriptable then
		local Ok, Scriptable = pcall(function()return isscriptable(Object, Property)end)
		if Ok and Scriptable ~= nil then
			if Scriptable == false then
				pcall(setscriptable, Object, Property, true)
			end
			local Ok, Res = pcall(function()
				return Object[Property]
			end)
			if Scriptable == false then
				pcall(setscriptable, Object, Property, false)
			end
			if Ok then return Res, true end
		end
	end
	return nil, false
end
lib.GetHiddenProperties = function(self, Value)
	if self ~= lib then Value = self end
	local Object if typeof(Value) == "Instance" then Object = Value Value = Value.ClassName else Value = tostring(Value) end
	if not APIDump then
		APIDump = Services.HttpService:JSONDecode(game:HttpGet("https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/API-Dump.json"))
		InstanceClasses = {}
		for Index, Value in APIDump.Classes do
			InstanceClasses[Value.Name] = Value
		end
	end
	local Class = InstanceClasses[Value]
	local SeenProperty = {}
	local Properties = {}
	while Class do
		for Index, Value in Class.Members do
			if Value.MemberType == "Property" and not SeenProperty[Value.Name] then
				SeenProperty[Value.Name] = true
				local Tags = Value.Tags or {}
				if table.find(Tags, "Hidden") or table.find(Tags, "NotScriptable") then
					if Object then
						pcall(function()
							Properties[Value.Name] = (lib:GetHiddenProperty(Object, Value.Name))
						end)
					else
						Properties[#Properties+1] = Value.Name
					end
				end
			end
		end
		Class = InstanceClasses[Class.Superclass]
	end
	return Properties
end
lib.GetAllProperties = function(self, Value)
	if self ~= lib then Value = self end
	local Object if typeof(Value) == "Instance" then Object = Value Value = Value.ClassName else Value = tostring(Value) end
	if not APIDump then
		APIDump = Services.HttpService:JSONDecode(game:HttpGet("https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/API-Dump.json"))
		InstanceClasses = {}
		for Index, Value in APIDump.Classes do
			InstanceClasses[Value.Name] = Value
		end
	end
	local Class = InstanceClasses[Value]
	local SeenProperty = {}
	local Properties = {}
	while Class do
		for Index, Value in Class.Members do
			if Value.MemberType == "Property" and not SeenProperty[Value.Name] then
				SeenProperty[Value.Name] = true
				if Object then
					pcall(function()
						Properties[Value.Name] = lib:GetHiddenProperty(Object, Value.Name)
					end)
				else
					Properties[#Properties+1] = Value.Name
				end
			end
		end
		Class = InstanceClasses[Class.Superclass]
	end
	return Properties
end
lib.Setclipboard = function(self, Text)
	if self ~= lib then Text = self end
	local setclipboard = setclipboard or toclipboard or Setclipboard
	if setclipboard then
		setclipboard(tostring(Text))
	else
		lib:Notify({Title = "Warning!", Text = "Your environment doesn't support setclipboard.", Duration = 4})
	end
end
lib.CreateFakeCharacter = function(self, UserId, RigType)
	if self ~= lib then UserId = self RigType = UserId end
	if not UserId then UserId = plr.UserId end
	if type(UserId) == "string" then
	    local Success, Result = pcall(Services.Players.GetUserIdFromNameAsync, Services.Players, UserId)
	    if not Success then return end
	    UserId = Result
	elseif type(UserId) ~= "number" then return end
	local Success, Description = pcall(Services.Players.GetHumanoidDescriptionFromUserId, Services.Players, UserId)
	if not Success then return end
	local Success, Character = pcall(
		Services.Players.CreateHumanoidModelFromDescription,
		Services.Players,
		Description,
		(RigType == Enum.HumanoidRigType.R15 or RigType == Enum.HumanoidRigType.R6) and RigType or Enum.HumanoidRigType.R6
	)
	if not Success then return end
	return Character
end
lib.WriteFile = function(self, Path, Text)
	if self ~= lib then Path = self Text = Path end
	if not writefile then lib:Notify({Title = "Warning!", Text = "Your environment doesn't support writefile.", Duration = 4}) return end
	task.spawn(function()
		repeat task.wait() until not IsWritingFile
		IsWritingFile = true
		pcall(writefile, Path, Text)
		IsWritingFile = false
	end)
end
lib.SpeedTest = function(self, Func, ...)
	if self ~= lib then Func = self end
	if typeof(Func) ~= "function" then return 0 end
	local Start = os.clock()
	pcall(Func, ...)
	return os.clock() - Start
end
lib.Notify = function(self, Settings)
	if self ~= lib then Settings = self end
	local Name, Text, Duration = Settings.Title or Settings[1], Settings.Text or Settings[2], Settings.Duration or Settings[3]
	Duration = Duration or 4
	if not NotifyScreen then
		NotifyScreen = Instance.new("ScreenGui", Services.CoreGui)
		NotifyScreen.Name = "Notify"
		NotifyScreen.DisplayOrder = 999999
		Holder = Instance.new("Frame", NotifyScreen)
		Holder.Size = UDim2.new(0, 280, 1, -20)
		Holder.Position = UDim2.new(1, -10, 0, 10)
		Holder.AnchorPoint = Vector2.new(1, 0)
		Holder.BackgroundTransparency = 1
		local List = Instance.new("UIListLayout", Holder)
		List.Padding = UDim.new(0, 8)
		List.SortOrder = Enum.SortOrder.LayoutOrder
		List.HorizontalAlignment = Enum.HorizontalAlignment.Right
		List.VerticalAlignment = Enum.VerticalAlignment.Bottom
	end
	local Wrap = Instance.new("Frame", Holder)
	Wrap.Size = UDim2.new(1, 0, 0, 66)
	Wrap.BackgroundTransparency = 1
	Wrap.ZIndex = 999
	local Card = Instance.new("Frame", Wrap)
	Card.Size = UDim2.new(1, 0, 1, 0)
	Card.Name = "Card"
	Card.Position = UDim2.new(1.3, 0, 0, 0)
	Card.BackgroundColor3 = Color3.fromRGB(13, 13, 16)
	Card.ZIndex = 999
	local UICorner = Instance.new("UICorner", Card) 
	UICorner.CornerRadius = UDim.new(0, 3)
	local UIStroke = Instance.new("UIStroke", Card)
	UIStroke.Color = Color3.fromRGB(255, 255, 255)
	UIStroke.Thickness = 1
	UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	local Title = Instance.new("TextLabel", Card)
	Title.Size = UDim2.new(1, -24, 0, 18)
	Title.Position = UDim2.new(0, 12, 0, 8)
	Title.BackgroundTransparency = 1
	Title.Font = Enum.Font.GothamBold
	Title.Name = "Title"
	Title.TextSize = 14
	Title.TextColor3 = Color3.fromRGB(255, 255, 255)
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.Text = tostring(Name)
	Title.ZIndex = 999
	local Message = Instance.new("TextLabel", Card)
	Message.Size = UDim2.new(1, -24, 0, 26)
	Message.Position = UDim2.new(0, 12, 0, 28)
	Message.BackgroundTransparency = 1
	Message.Font = Enum.Font.Gotham
	Message.TextSize = 13
	Message.Name = "Message"
	Message.TextColor3 = Color3.fromRGB(200, 200, 206)
	Message.TextXAlignment = Enum.TextXAlignment.Left
	Message.TextYAlignment = Enum.TextYAlignment.Top
	Message.TextWrapped = true
	Message.Text = tostring(Text)
	Message.ZIndex = 999
	local Track = Instance.new("Frame", Card)
	Track.Size = UDim2.new(1, -24, 0, 3)
	Track.Position = UDim2.new(0, 12, 1, -9)
	Track.BackgroundColor3 = Color3.fromRGB(38, 38, 44)
	Track.ZIndex = 999
	local UICorner = Instance.new("UICorner", Track)
	UICorner.CornerRadius = UDim.new(1, 0)
	local Fill = Instance.new("Frame", Track)
	Fill.Size = UDim2.new(1, 0, 1, 0)
	Fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Fill.ZIndex = 999
	local UICorner = Instance.new("UICorner", Fill)
	UICorner.CornerRadius = UDim.new(1, 0)
	LastWrap = Wrap
	Services.TweenService:Create(Card, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = UDim2.new(0, 0, 0, 0)}):Play()
	Services.TweenService:Create(Fill, TweenInfo.new(Duration, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 1, 0)}):Play()
	task.delay(Duration, function()
		local out = Services.TweenService:Create(Card, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {Position = UDim2.new(1.3, 0, 0, 0)})
		out:Play()
		out.Completed:Wait()
		Wrap:Destroy()
		if LastWrap == Wrap then
			NotifyScreen:Destroy()
			NotifyScreen = nil
		end
	end)
end
lib.TweenNumber = function(self, From, To, Time, Callback)
	if self ~= lib then From = self To = From Time = To Callback = Time end
	if typeof(From) ~= "number" or typeof(To) ~= "number" or typeof(Callback) ~= "function" then return end
	local Object = Instance.new("NumberValue")
	Object.Value = From
	local Connection = Object.Changed:Connect(Callback)
	local Tween = Services.TweenService:Create(Object, TweenInfo.new(Time or 1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
		Value = To
	})
	Tween:Play()
	Tween.Completed:Once(function()
		Connection:Disconnect()
		Object:Destroy()
	end)
	return Tween
end
lib.SendMessageInChat = function(self, Message, State)
	if self ~= lib then Message = self State = Message end
	if State == 1 then
		Services.TextChatService.TextChannels.RBXGeneral:DisplaySystemMessage(Message)
	elseif State == 2 then
		local Old = getcallbackvalue and {getcallbackvalue(Services.TextChatService, "OnIncomingMessage"), getcallbackvalue(Services.TextChatService, "OnBubbleAdded")} or {}
		Services.TextChatService.OnIncomingMessage = function(Data)
			local Object = (Old[1] and Old[1](Data)) or Instance.new("TextChatMessageProperties")
			if Data.TextSource and Data.TextSource.UserId == plr.UserId and Data.Text == Message then
				Object.Text = " "
				Object.PrefixText = " "
			end
			return Object
		end
		Services.TextChatService.OnBubbleAdded = function(Data)
			local Object = (Old[2] and Old[2](Data)) or Instance.new("BubbleChatMessageProperties")
			if Data.TextSource and Data.TextSource.UserId == plr.UserId and Data.Text == Message then
				Object.TextColor3 = Color3.new(1, 1, 1)
				Object.BackgroundTransparency = 1
				Object.TextSize = 1
			end
			return Object
		end
		Services.TextChatService.TextChannels.RBXGeneral:SendAsync(Message)
		task.spawn(function()
			task.wait(1.5)
			Services.TextChatService.OnIncomingMessage = Old[1]
			Services.TextChatService.OnBubbleAdded = Old[2]
		end)
	else
		Services.TextChatService.TextChannels.RBXGeneral:SendAsync(Message)
	end
end
lib.Minify = function(self, Src, KeepNames)
	if self ~= lib then Src = self KeepNames = Src end
	KeepNames = typeof(KeepNames) == "boolean" and KeepNames or false
	local Keywords = {
		["and"] = true, ["break"] = true, ["do"] = true, ["else"] = true,
		["elseif"] = true, ["end"] = true, ["false"] = true, ["for"] = true,
		["function"] = true, ["if"] = true, ["in"] = true, ["local"] = true,
		["nil"] = true, ["not"] = true, ["or"] = true, ["repeat"] = true,
		["return"] = true, ["then"] = true, ["true"] = true, ["until"] = true,
		["while"] = true,
	}
	local ExprEndTypes = {
		Ident = true, Number = true, String = true, InterpEnd = true,
		[")"] = true, ["]"] = true, ["}"] = true,
	}
	local ExprEndValues = { ["true"] = true, ["false"] = true, ["nil"] = true, ["..."] = true }
	local MultiOps = {
		"...", "..=", "//=", "==", "~=", "<=", ">=", "..", "//", "::", "->",
		"+=", "-=", "*=", "/=", "%=", "^=",
	}
	local n = #Src
	local function MatchLongBracket(Pos)
		if Pos > n or string.sub(Src, Pos, Pos) ~= "[" then
			return
		end
		local j = Pos + 1
		while j <= n and string.sub(Src, j, j) == "=" do
			j = j + 1
		end
		if j <= n and string.sub(Src, j, j) == "[" then
			local Eq = j - Pos - 1
			local Close = "]"..string.rep("=", Eq).."]"
			local s, e = string.find(Src, Close, j + 1, true)
			if s and e then
				return e + 1, j + 1
			end
			return n + 1, j + 1
		end
		return
	end
	local function ToSingleLineString(RawLong, ContentStartRel)
		local HasClose = string.sub(RawLong, -1, -1) == "]"
		local Body = HasClose and string.sub(RawLong, ContentStartRel, #RawLong - ContentStartRel + 1) or string.sub(RawLong, ContentStartRel)
		if string.sub(Body, 1, 1) == "\r" and string.sub(Body, 2, 2) == "\n" then
			Body = string.sub(Body, 3)
		elseif string.sub(Body, 1, 1) == "\n" then
			Body = string.sub(Body, 2)
		end
		local Esc = string.gsub(Body, "\\", "\\\\")
		Esc = string.gsub(Esc, "\r\n", "\\n")
		Esc = string.gsub(Esc, "\n", "\\n")
		Esc = string.gsub(Esc, "\r", "\\r")
		Esc = string.gsub(Esc, "\t", "\\t")
		local DQuote = '"'..string.gsub(Esc, '"', '\\"')..'"'
		local SQuote = "'"..string.gsub(Esc, "'", "\\'").."'"
		return #DQuote <= #SQuote and DQuote or SQuote
	end
	local function LexQuotedString(Start)
		local q = string.sub(Src, Start, Start)
		local j = Start + 1
		while j <= n do
			local c = string.sub(Src, j, j)
			if c == "\\" then
				j = j + 2
			elseif c == q then
				j = j + 1
				break
			else
				j = j + 1
			end
		end
		return string.sub(Src, Start, j - 1), j
	end
	local function LexInterpSegment(Start, IsStart)
		local j = Start + 1
		while j <= n do
			local c = string.sub(Src, j, j)
			if c == "\\" then
				j = j + 2
			elseif c == "{" then
				local Seg = string.gsub(string.gsub(string.sub(Src, Start, j), "\r\n", "\\n"), "\n", "\\n")
				return { t = IsStart and "InterpStart" or "InterpMid", v = Seg }, j + 1, true
			elseif c == "`" then
				local Seg = string.gsub(string.gsub(string.sub(Src, Start, j), "\r\n", "\\n"), "\n", "\\n")
				return { t = IsStart and "String" or "InterpEnd", v = Seg }, j + 1, false
			else
				j = j + 1
			end
		end
		local Seg = string.gsub(string.gsub(string.sub(Src, Start, n), "\r\n", "\\n"), "\n", "\\n")
		return { t = IsStart and "String" or "InterpEnd", v = Seg }, n + 1, false
	end
	local function IsDigit(c)
		local b = string.byte(c)
		return b ~= nil and b >= 48 and b <= 57
	end
	local function IsHex(c)
		local b = string.byte(c)
		return b ~= nil and ((b >= 48 and b <= 57) or (b >= 65 and b <= 70) or (b >= 97 and b <= 102))
	end
	local function IsAlpha(c)
		local b = string.byte(c)
		return b ~= nil and ((b >= 65 and b <= 90) or (b >= 97 and b <= 122) or b == 95)
	end
	local function IsAlnum(c)
		return IsAlpha(c) or IsDigit(c)
	end
	local Tokens = {}
	local InterpStack = {}
	local BraceDepth = 0
	local i = 1
	while i <= n do
		local ch = string.sub(Src, i, i)
		if ch == " " or ch == "\t" or ch == "\r" or ch == "\n" or ch == "\f" or ch == "\v" then
			i = i + 1
		elseif ch == "-" and i + 1 <= n and string.sub(Src, i + 1, i + 1) == "-" then
			local lb = (i + 2 <= n and string.sub(Src, i + 2, i + 2) == "[") and (MatchLongBracket(i + 2)) or nil
			if lb then
				i = lb
			else
				local nl = string.find(Src, "\n", i + 2, true)
				i = nl and (nl + 1) or (n + 1)
			end
		elseif ch == "[" then
			local lb, ContentStart = MatchLongBracket(i)
			if lb and ContentStart then
				local Raw = string.sub(Src, i, lb - 1)
				Tokens[#Tokens+1] = { t = "String", v = ToSingleLineString(Raw, ContentStart - i + 1) }
				i = lb
			else
				Tokens[#Tokens+1] = { t = "[", v = "[" }
				i = i + 1
			end
		elseif ch == '"' or ch == "'" then
			local s, NextI = LexQuotedString(i)
			Tokens[#Tokens+1] = { t = "String", v = s }
			i = NextI
		elseif ch == "`" then
			local Tok, NextI, HasExpr = LexInterpSegment(i, true)
			Tokens[#Tokens+1] = Tok
			i = NextI
			if HasExpr then
				InterpStack[#InterpStack+1] = BraceDepth
				BraceDepth = BraceDepth + 1
			end
		elseif ch == "}" and #InterpStack > 0 and BraceDepth - 1 == InterpStack[#InterpStack] then
			BraceDepth = BraceDepth - 1
			local Tok, NextI, HasExpr = LexInterpSegment(i, false)
			Tokens[#Tokens+1] = Tok
			i = NextI
			if HasExpr then
				BraceDepth = BraceDepth + 1
			else
				table.remove(InterpStack)
			end
		elseif ch == "{" then
			BraceDepth = BraceDepth + 1
			Tokens[#Tokens+1] = { t = "{", v = "{" }
			i = i + 1
		elseif ch == "}" then
			BraceDepth = math.max(0, BraceDepth - 1)
			Tokens[#Tokens+1] = { t = "}", v = "}" }
			i = i + 1
		elseif IsDigit(ch) or (ch == "." and i + 1 <= n and IsDigit(string.sub(Src, i + 1, i + 1))) then
			local j = i
			local Prefix = string.lower(string.sub(Src, j, j + 1))
			local IsPlainDec = true
			if Prefix == "0x" then
				IsPlainDec = false
				j = j + 2
				while j <= n and (IsHex(string.sub(Src, j, j)) or string.sub(Src, j, j) == "_") do
					j = j + 1
				end
			elseif Prefix == "0b" then
				IsPlainDec = false
				j = j + 2
				while j <= n do
					local c = string.sub(Src, j, j)
					if c == "0" or c == "1" or c == "_" then
						j = j + 1
					else
						break
					end
				end
			else
				while j <= n and (IsDigit(string.sub(Src, j, j)) or string.sub(Src, j, j) == "_") do
					j = j + 1
				end
				if j <= n and string.sub(Src, j, j) == "." and not (j + 1 <= n and string.sub(Src, j + 1, j + 1) == ".") then
					j = j + 1
					while j <= n and (IsDigit(string.sub(Src, j, j)) or string.sub(Src, j, j) == "_") do
						j = j + 1
					end
				end
				if j <= n and (string.sub(Src, j, j) == "e" or string.sub(Src, j, j) == "E") then
					IsPlainDec = false
					j = j + 1
					if j <= n and (string.sub(Src, j, j) == "+" or string.sub(Src, j, j) == "-") then
						j = j + 1
					end
					while j <= n and (IsDigit(string.sub(Src, j, j)) or string.sub(Src, j, j) == "_") do
						j = j + 1
					end
				end
			end
			local NumVal = string.gsub(string.sub(Src, i, j - 1), "_", "")
			if IsPlainDec and string.find(NumVal, ".", 1, true) then
				NumVal = string.gsub(NumVal, "0+$", "")
				NumVal = string.gsub(NumVal, "%.$", "")
				if string.sub(NumVal, 1, 2) == "0." and #NumVal > 2 and IsDigit(string.sub(NumVal, 3, 3)) then
					NumVal = string.sub(NumVal, 2)
				end
				if NumVal == "" then
					NumVal = "0"
				end
			end
			Tokens[#Tokens+1] = { t = "Number", v = NumVal }
			i = j
		elseif IsAlpha(ch) then
			local j = i + 1
			while j <= n and IsAlnum(string.sub(Src, j, j)) do
				j = j + 1
			end
			local Word = string.sub(Src, i, j - 1)
			Tokens[#Tokens+1] = { t = Keywords[Word] and "Keyword" or "Ident", v = Word }
			i = j
		else
			local MatchedOp = nil
			for _, Op in ipairs(MultiOps) do
				if string.sub(Src, i, i + #Op - 1) == Op then
					MatchedOp = Op
					break
				end
			end
			if MatchedOp then
				Tokens[#Tokens+1] = { t = "Op", v = MatchedOp }
				i = i + #MatchedOp
			elseif string.find("()[];:,.", ch, 1, true) then
				Tokens[#Tokens+1] = { t = ch, v = ch }
				i = i + 1
			else
				Tokens[#Tokens+1] = { t = "Op", v = ch }
				i = i + 1
			end
		end
	end
	local CallClean = {}
	local Idx = 1
	while Idx <= #Tokens do
		local Tok = Tokens[Idx]
		local Prev = CallClean[#CallClean]
		local Handled = false
		if Tok.t == "(" and Prev and (Prev.t == "Ident" or Prev.t == ")" or Prev.t == "]") then
			if Idx + 2 <= #Tokens and Tokens[Idx+1].t == "String" and Tokens[Idx + 2].t == ")" then
				CallClean[#CallClean+1] = Tokens[Idx+1]
				Idx = Idx + 3
				Handled = true
			elseif Idx + 1 <= #Tokens and Tokens[Idx+1].t == "{" then
				local Depth = 0
				local j = Idx + 1
				while j <= #Tokens do
					if Tokens[j].t == "{" then
						Depth = Depth + 1
					elseif Tokens[j].t == "}" then
						Depth = Depth - 1
						if Depth == 0 then
							break
						end
					end
					j = j + 1
				end
				if Depth == 0 and j + 1 <= #Tokens and Tokens[j+1].t == ")" then
					for k = Idx + 1, j do
						CallClean[#CallClean+1] = Tokens[k]
					end
					Idx = j + 2
					Handled = true
				end
			end
		end
		if not Handled then
			CallClean[#CallClean+1] = Tok
			Idx = Idx + 1
		end
	end
	local Clean = {}
	BraceDepth = 0
	for k, Tok in ipairs(CallClean) do
		if Tok.t == "{" then
			BraceDepth = BraceDepth + 1
			Clean[#Clean+1] = Tok
		elseif Tok.t == "}" then
			BraceDepth = math.max(0, BraceDepth - 1)
			if #Clean > 0 and (Clean[#Clean].t == "," or Clean[#Clean].t == ";") then
				table.remove(Clean)
			end
			Clean[#Clean+1] = Tok
		elseif Tok.t == ";" then
			if BraceDepth > 0 then
				Clean[#Clean+1] = { t = ",", v = "," }
			else
				local PrevTok = Clean[#Clean]
				local NextTok = CallClean[k+1]
				local PrevEndsExpr = PrevTok ~= nil and (ExprEndTypes[PrevTok.t] == true or ExprEndValues[PrevTok.v] == true)
				if PrevEndsExpr and NextTok ~= nil and NextTok.t == "(" then
					Clean[#Clean+1] = Tok
				end
			end
		else
			Clean[#Clean+1] = Tok
		end
	end
	if not KeepNames then
		local FirstChars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_"
		local RestChars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_"
		local function EncodeName(Num)
			local n1 = #FirstChars
			if Num < n1 then
				return string.sub(FirstChars, Num + 1, Num + 1)
			end
			Num = Num - n1
			local n2 = #RestChars
			local Chars = { string.sub(FirstChars, (Num % n1) + 1, (Num % n1) + 1) }
			Num = math.floor(Num / n1)
			while Num > 0 do
				Num = Num - 1
				Chars[#Chars+1] = string.sub(RestChars, (Num % n2) + 1, (Num % n2) + 1)
				Num = math.floor(Num / n2)
			end
			return table.concat(Chars)
		end
		local AllIdents = {}
		for _, Tok in ipairs(Clean) do
			if Tok.t == "Ident" then
				AllIdents[Tok.v] = true
			end
		end
		local Scopes = { {} }
		local BlockStack = {}
		local FuncCounters = { 0 }
		local function Lookup(Name)
			for s = #Scopes, 1, -1 do
				if Scopes[s][Name] then
					return Scopes[s][Name]
				end
			end
			return
		end
		local function Declare(Name)
			if Name == "self" then
				Scopes[#Scopes][Name] = "self"
				return "self"
			end
			local Active = {}
			for _, s in ipairs(Scopes) do
				for _, v in pairs(s) do
					Active[v] = true
				end
			end
			while true do
				local cIdx = FuncCounters[#FuncCounters]
				FuncCounters[#FuncCounters] = cIdx + 1
				local Cand = EncodeName(cIdx)
				if not Keywords[Cand] and not Active[Cand] and not AllIdents[Cand] then
					Scopes[#Scopes][Name] = Cand
					return Cand
				end
			end
		end
		local function SkipType(Pos)
			if Pos <= #Clean and Clean[Pos].t == ":" then
				Pos = Pos + 1
				local da, dp, db = 0, 0, 0
				while Pos <= #Clean do
					local t = Clean[Pos]
					if t.t == "Op" and t.v == "<" then
						da = da + 1
					elseif t.t == "Op" and t.v == ">" then
						if da > 0 then
							da = da - 1
						end
					elseif t.t == "(" then
						dp = dp + 1
					elseif t.t == ")" then
						if dp == 0 then
							break
						end
						dp = dp - 1
					elseif t.t == "{" then
						db = db + 1
					elseif t.t == "}" then
						if db == 0 then
							break
						end
						db = db - 1
					elseif da == 0 and dp == 0 and db == 0 then
						if t.t == "," or t.t == "=" or t.t == ";" or (t.t == "Op" and t.v == "=") or t.t == "Keyword" then
							break
						end
					end
					Pos = Pos + 1
				end
			end
			return Pos
		end
		BraceDepth = 0
		local ti = 1
		while ti <= #Clean do
			local Tok = Clean[ti]
			if Tok.t == "{" then
				BraceDepth = BraceDepth + 1
				ti = ti + 1
			elseif Tok.t == "}" then
				BraceDepth = math.max(0, BraceDepth - 1)
				ti = ti + 1
			elseif Tok.t == "Keyword" and Tok.v == "do" then
				local Top = BlockStack[#BlockStack]
				if Top ~= "for" and Top ~= "while" then
					Scopes[#Scopes+1] = {}
					BlockStack[#BlockStack+1] = "do"
				else
					BlockStack[#BlockStack] = Top.."_do"
				end
				ti = ti + 1
			elseif Tok.t == "Keyword" and Tok.v == "then" then
				Scopes[#Scopes+1] = {}
				BlockStack[#BlockStack+1] = "then"
				ti = ti + 1
			elseif Tok.t == "Keyword" and (Tok.v == "else" or Tok.v == "elseif") then
				if #Scopes > 0 then
					Scopes[#Scopes] = {}
				end
				ti = ti + 1
			elseif Tok.t == "Keyword" and Tok.v == "repeat" then
				Scopes[#Scopes+1] = {}
				BlockStack[#BlockStack+1] = "repeat"
				ti = ti + 1
			elseif Tok.t == "Keyword" and Tok.v == "until" then
				ti = ti + 1
			elseif Tok.t == "Keyword" and Tok.v == "while" then
				BlockStack[#BlockStack+1] = "while"
				Scopes[#Scopes+1] = {}
				ti = ti + 1
			elseif Tok.t == "Keyword" and Tok.v == "for" then
				BlockStack[#BlockStack+1] = "for"
				Scopes[#Scopes+1] = {}
				ti = ti + 1
				while ti <= #Clean and not ((Clean[ti].t == "Op" and Clean[ti].v == "=") or (Clean[ti].t == "Keyword" and Clean[ti].v == "in")) do
					if Clean[ti].t == "Ident" then
						Clean[ti].v = Declare(Clean[ti].v)
						ti = SkipType(ti + 1)
					else
						ti = ti + 1
					end
				end
			elseif Tok.t == "Keyword" and Tok.v == "end" then
				if #BlockStack > 0 then
					local b = table.remove(BlockStack)
					if b == "function" and #FuncCounters > 1 then
						table.remove(FuncCounters)
					end
				end
				if #Scopes > 1 then
					table.remove(Scopes)
				end
				ti = ti + 1
			elseif Tok.t == "Keyword" and Tok.v == "local" then
				if ti + 1 <= #Clean and Clean[ti+1].t == "Keyword" and Clean[ti+1].v == "function" then
					if ti + 2 <= #Clean and Clean[ti + 2].t == "Ident" then
						Clean[ti + 2].v = Declare(Clean[ti + 2].v)
					end
					ti = ti + 2
				else
					local j = ti + 1
					local Lhs = {}
					while j <= #Clean do
						if Clean[j].t == "Ident" then
							Lhs[#Lhs+1] = j
							j = SkipType(j + 1)
							if j <= #Clean and Clean[j].t == "," then
								j = j + 1
							else
								break
							end
						else
							break
						end
					end
					for _, lIdx in ipairs(Lhs) do
						Clean[lIdx].v = Declare(Clean[lIdx].v)
					end
					ti = j
				end
			elseif Tok.t == "Keyword" and Tok.v == "function" then
				BlockStack[#BlockStack+1] = "function"
				Scopes[#Scopes+1] = {}
				FuncCounters[#FuncCounters+1] = 0
				local k = ti + 1
				local IsMethod = false
				while k <= #Clean and Clean[k].t ~= "(" do
					if Clean[k].t == ":" then
						IsMethod = true
					end
					if k == ti + 1 and Clean[k].t == "Ident" then
						local Mapped = Lookup(Clean[k].v)
						if Mapped then
							Clean[k].v = Mapped
						end
					end
					k = k + 1
				end
				if IsMethod then
					Scopes[#Scopes]["self"] = "self"
				end
				if k <= #Clean and Clean[k].t == "(" then
					k = k + 1
					while k <= #Clean and Clean[k].t ~= ")" do
						if Clean[k].t == "Ident" then
							Clean[k].v = Declare(Clean[k].v)
							k = SkipType(k + 1)
						else
							k = k + 1
						end
					end
					if k <= #Clean and Clean[k].t == ")" then
						k = SkipType(k + 1)
					end
				end
				ti = k
			elseif Tok.t == "Ident" then
				local Prev = ti > 1 and Clean[ti - 1] or nil
				local IsTableKey = BraceDepth > 0 and ti + 1 <= #Clean and Clean[ti+1].t == "Op" and Clean[ti+1].v == "="
				if (Prev and (Prev.t == "." or Prev.t == ":")) or IsTableKey then
					ti = ti + 1
				else
					local Mapped = Lookup(Tok.v)
					if Mapped then
						Tok.v = Mapped
					end
					ti = ti + 1
				end
			else
				ti = ti + 1
			end
		end
	end
	if #Clean == 0 then
		return ""
	end
	local Out = { Clean[1].v }
	for k = 2, #Clean do
		local Prev = Clean[k - 1]
		local Curr = Clean[k]
		local NeedSpace = false
		if Prev.t ~= "InterpStart" and Prev.t ~= "InterpMid" and Curr.t ~= "InterpMid" and Curr.t ~= "InterpEnd" then
			local pLast = string.sub(Prev.v, -1, -1)
			local cFirst = string.sub(Curr.v, 1, 1)
			if IsAlnum(pLast) and IsAlnum(cFirst) then
				NeedSpace = true
			elseif (Prev.t == "Number" and cFirst == ".") or (pLast == "." and (Curr.t == "Number" or cFirst == ".")) then
				NeedSpace = true
			elseif pLast == "-" and cFirst == "-" then
				NeedSpace = true
			elseif pLast == "[" and (cFirst == "[" or cFirst == "=") then
				NeedSpace = true
			elseif pLast == "/" and cFirst == "/" then
				NeedSpace = true
			elseif pLast == ":" and cFirst == ":" then
				NeedSpace = true
			elseif string.find("=~<>+-*/%^.", pLast, 1, true) and cFirst == "=" then
				NeedSpace = true
			elseif pLast == "-" and cFirst == ">" then
				NeedSpace = true
			end
		end
		if NeedSpace then
			Out[#Out+1] = " "
		end
		Out[#Out+1] = Curr.v
	end
	return table.concat(Out)
end
lib.DetectEncoding = function(self, Text, Detailed)
	if self ~= lib then Text = self Detailed = Text end
	if type(Text) ~= "string" or Text == "" then
		if Detailed then
			return {}
		end
		return { "Unknown" }
	end
	local function Clamp(Value, Min, Max)
		return math.max(Min, math.min(Max, Value))
	end
	local function Trim(Value)
		return (Value:match("^%s*(.-)%s*$"))
	end
	local function ToSet(Source)
		local Set = {}
		for Item in Source:gmatch("%S+") do
			Set[Item] = true
		end
		return Set
	end
	local function BytesToString(Bytes)
		local Parts = {}
		for Start = 1, #Bytes, 512 do
			Parts[#Parts+1] = string.char(table.unpack(Bytes, Start, math.min(Start + 511, #Bytes)))
		end
		return table.concat(Parts)
	end
	local function PrintableRatio(Value)
		local Length = #Value
		if Length == 0 then
			return 0
		end
		local ValidUtf8 = utf8.len(Value) ~= nil
		local Good = 0
		for Index = 1, Length do
			local Byte = Value:byte(Index)
			if (Byte >= 32 and Byte <= 126) or Byte == 9 or Byte == 10 or Byte == 13 then
				Good = Good + 1
			elseif Byte >= 128 and ValidUtf8 then
				Good = Good + 1
			end
		end
		return Good / Length
	end
	local function AlnumRatio(Value)
		if #Value == 0 then
			return 0
		end
		local _, Count = Value:gsub("[%w%s]", "")
		return Count / #Value
	end
	local function Entropy(Value)
		local Counts, Total = {}, #Value
		for Index = 1, Total do
			local Byte = Value:byte(Index)
			Counts[Byte] = (Counts[Byte] or 0) + 1
		end
		local Result = 0
		for _, Count in pairs(Counts) do
			local P = Count / Total
			Result = Result - P * math.log(P, 2)
		end
		return Result
	end
	local function HasShortPeriod(Value, MaxPeriod)
		for Period = 1, math.min(MaxPeriod, math.floor(#Value / 2)) do
			if Value:sub(Period + 1) == Value:sub(1, #Value - Period) then
				return true
			end
		end
		return false
	end
	local function IsBalanced(Value)
		local Stack, InString, Escaped = {}, false, false
		for Index = 1, #Value do
			local Char = Value:sub(Index, Index)
			if InString then
				if Escaped then
					Escaped = false
				elseif Char == "\\" then
					Escaped = true
				elseif Char == '"' then
					InString = false
				end
			elseif Char == '"' then
				InString = true
			elseif Char == "{" or Char == "[" then
				Stack[#Stack+1] = Char
			elseif Char == "}" or Char == "]" then
				local Open = table.remove(Stack)
				if (Char == "}" and Open ~= "{") or (Char == "]" and Open ~= "[") then
					return false
				end
			end
		end
		return #Stack == 0 and not InString
	end
	local LetterFrequency = {
		a = 8.17, b = 1.49, c = 2.78, d = 4.25, e = 12.70, f = 2.23, g = 2.02, h = 6.09, i = 6.97,
		j = 0.15, k = 0.77, l = 4.03, m = 2.41, n = 6.75, o = 7.51, p = 1.93, q = 0.10, r = 5.99,
		s = 6.33, t = 9.06, u = 2.76, v = 0.98, w = 2.36, x = 0.15, y = 1.97, z = 0.07,
	}
	local LetterLog = {}
	for Letter, Percent in pairs(LetterFrequency) do
		LetterLog[Letter] = math.log(Percent / 100)
	end
	local CommonBigrams = ToSet([[
		th he in er an re on at en nd ti es or te of ed is it al ar st to nt ng se ha as ou io le ve
		co me de hi ri ro ic ne ea ra ce li ch ll be ma si om ur
	]])
	local CommonWords = ToSet([[
		the be to of and a in that have i it for not on with he as you do at this but his by from
		they we say her she or an will my one all would there their what so up out if about who get
		which go me when make can like time no just him know take people into year your good some
		could them see other than then now look only come its over think also back after use two how
		our work first well way even new want because any these give day most us is are was were been
		has had did hello world test password secret flag admin user name hi hey yes please thanks
		thank love home free game roblox script code data key text message welcome morning night
	]])
	local function EnglishScore(Value)
		Value = Value:sub(1, 2000):lower()
		local LetterCount, LogSum = 0, 0
		local Words, WordHits = 0, 0
		local BigramTotal, BigramHits = 0, 0
		for Word in Value:gmatch("[a-z]+") do
			Words = Words + 1
			if CommonWords[Word] then
				WordHits = WordHits + 1
			end
			for Index = 1, #Word do
				LogSum = LogSum + LetterLog[Word:sub(Index, Index)]
				LetterCount = LetterCount + 1
				if Index < #Word and CommonBigrams[Word:sub(Index, Index + 1)] then
					BigramHits = BigramHits + 1
				end
				if Index < #Word then
					BigramTotal = BigramTotal + 1
				end
			end
		end
		if LetterCount < 2 then
			return 0
		end
		local Unigram = Clamp(LogSum / LetterCount + 3.9, 0, 1)
		local Bigram = BigramTotal > 0 and Clamp(BigramHits / BigramTotal / 0.4, 0, 1) or 0
		local Vocabulary = Words > 0 and Clamp(WordHits / Words / 0.4, 0, 1) or 0
		local Coverage = Clamp((LetterCount / #Value) / 0.6, 0, 1)
		local Score = (0.3 * Unigram + 0.35 * Bigram + 0.35 * Vocabulary) * Coverage
		if WordHits == 0 then
			Score = Score * 0.6
		end
		return Score
	end
	local function ShiftLetters(Value, Shift)
		return (Value:gsub("[A-Za-z]", function(Char)
			local Byte = Char:byte()
			local Base = Byte < 97 and 65 or 97
			return string.char((Byte - Base + Shift) % 26 + Base)
		end))
	end
	local function Atbash(Value)
		return (Value:gsub("[A-Za-z]", function(Char)
			local Byte = Char:byte()
			local Base = Byte < 97 and 65 or 97
			return string.char(Base + 25 - (Byte - Base))
		end))
	end
	local Signatures = {
		{"PNG image", "\137PNG\r\n\26\n"},
		{"JPEG image", "\255\216\255"},
		{"GIF image", "GIF8"},
		{"PDF document", "%PDF"},
		{"ZIP archive", "PK\3\4"},
		{"GZIP data", "\31\139"},
		{"7-Zip archive", "7z\188\175"},
		{"ELF executable", "\127ELF"},
		{"Lua bytecode", "\27Lua"},
		{"SQLite database", "SQLite format 3"},
		{"RIFF container", "RIFF"},
		{"Ogg media", "OggS"},
		{"Roblox model", "<roblox"},
	}
	local function FindSignature(Value)
		for _, Entry in ipairs(Signatures) do
			if Value:sub(1, #Entry[2]) == Entry[2] then
				return Entry[1]
			end
		end
		return
	end
	local HashByLength = {
		[8] = {"CRC-32", "Adler-32"},
		[32] = {"MD5", "NTLM", "MD4"},
		[40] = {"SHA-1", "RIPEMD-160"},
		[56] = {"SHA-224", "SHA3-224"},
		[64] = {"SHA-256", "SHA3-256", "BLAKE2s-256"},
		[96] = {"SHA-384", "SHA3-384"},
		[128] = {"SHA-512", "SHA3-512", "Whirlpool"},
	}
	local HashPrefixes = {
		{"^%$2[abxy]?%$%d%d%$[%./%w]+$", "bcrypt Hash"},
		{"^%$argon2", "Argon2 Hash"},
		{"^%$1%$", "MD5-crypt Hash"},
		{"^%$5%$", "SHA-256-crypt Hash"},
		{"^%$6%$", "SHA-512-crypt Hash"},
		{"^%$apr1%$", "Apache MD5 Hash"},
		{"^%$P%$", "phpass Hash"},
		{"^%$7%$", "scrypt Hash"},
		{"^{SSHA}", "LDAP SSHA Hash"},
	}
	local MorseTable = {
		[".-"] = "A", ["-..."] = "B", ["-.-."] = "C", ["-.."] = "D", ["."] = "E", ["..-."] = "F",
		["--."] = "G", ["...."] = "H", [".."] = "I", [".---"] = "J", ["-.-"] = "K", [".-.."] = "L",
		["--"] = "M", ["-."] = "N", ["---"] = "O", [".--."] = "P", ["--.-"] = "Q", [".-."] = "R",
		["..."] = "S", ["-"] = "T", ["..-"] = "U", ["...-"] = "V", [".--"] = "W", ["-..-"] = "X",
		["-.--"] = "Y", ["--.."] = "Z", ["-----"] = "0", [".----"] = "1", ["..---"] = "2",
		["...--"] = "3", ["....-"] = "4", ["....."] = "5", ["-...."] = "6", ["--..."] = "7",
		["---.."] = "8", ["----."] = "9", [".-.-.-"] = ".", ["--..--"] = ",", ["..--.."] = "?",
		[".----."] = "'", ["-.-.--"] = "!", ["-..-."] = "/", ["-.--."] = "(", ["-.--.-"] = ")",
		[".-..."] = "&", ["---..."] = ":", ["-.-.-."] = ";", ["-...-"] = "=", [".-.-."] = "+",
		["-....-"] = "-", ["..--.-"] = "_", [".-..-."] = '"', ["...-..-"] = "$", [".--.-."] = "@",
	}
	local EntityCodes = {
		amp = 38, lt = 60, gt = 62, quot = 34, apos = 39, nbsp = 160, copy = 169, reg = 174,
		trade = 8482, hellip = 8230, mdash = 8212, ndash = 8211, euro = 8364, pound = 163,
		yen = 165, cent = 162, laquo = 171, raquo = 187, lsquo = 8216, rsquo = 8217,
		ldquo = 8220, rdquo = 8221, bull = 8226, middot = 183, deg = 176, plusmn = 177,
		times = 215, divide = 247,
	}
	local Base64Index, Base32Index = {}, {}
	do
		local Alphabet64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
		for Index = 1, #Alphabet64 do
			Base64Index[Alphabet64:byte(Index)] = Index - 1
		end
		Base64Index[45] = 62
		Base64Index[95] = 63

		local Alphabet32 = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"
		for Index = 1, #Alphabet32 do
			Base32Index[Alphabet32:byte(Index)] = Index - 1
		end
	end
	local function DecodeBits(Body, Index, BitsPerChar)
		local Output, Bits, BitCount = {}, 0, 0
		for Position = 1, #Body do
			Bits = Bits * (2 ^ BitsPerChar) + Index[Body:byte(Position)]
			BitCount = BitCount + BitsPerChar
			if BitCount >= 8 then
				BitCount = BitCount - 8
				local Divisor = 2 ^ BitCount
				Output[#Output+1] = math.floor(Bits / Divisor) % 256
				Bits = Bits % Divisor
			end
		end
		return BytesToString(Output)
	end
	local function DecodeBase64(Value)
		Value = Value:gsub("[\r\n]", "")
		local Body, Padding = Value:match("^([%w%+/%-_]*)(=*)$")
		if not Body or #Body == 0 or #Padding > 2 or #Body % 4 == 1 then
			return
		end
		if Body:find("[%+/]") and Body:find("[%-_]") then
			return
		end
		if #Padding > 0 and (#Body + #Padding) % 4 ~= 0 then
			return
		end
		return DecodeBits(Body, Base64Index, 6)
	end
	local function DecodeBase32(Value)
		Value = Value:gsub("[\r\n]", ""):upper()
		local Body, Padding = Value:match("^([A-Z2-7]+)(=*)$")
		if not Body then
			return
		end
		local Expected = { [0] = 0, [2] = 6, [4] = 4, [5] = 3, [7] = 1 }
		if Expected[#Body % 8] ~= #Padding then
			return
		end
		return DecodeBits(Body, Base32Index, 5)
	end
	local function DecodeHex(Value)
		local Clean = Value:gsub("0[xX]", ""):gsub("\\x", ""):gsub("[%s,:;%-]", "")
		if Clean == "" or #Clean % 2 ~= 0 or Clean:find("%X") then
			return
		end
		local Bytes = {}
		for Index = 1, #Clean, 2 do
			Bytes[#Bytes+1] = tonumber(Clean:sub(Index, Index + 1), 16)
		end
		return BytesToString(Bytes), Clean
	end
	local function DecodeBinary(Value)
		if not Value:match("^[01%s_,]+$") then
			return
		end
		local Groups = {}
		for Group in Value:gmatch("[01]+") do
			Groups[#Groups+1] = Group
		end
		if #Groups == 0 then
			return
		end
		local Bytes = {}
		local Uniform = #Groups > 1
		for _, Group in ipairs(Groups) do
			if #Group ~= 7 and #Group ~= 8 then
				Uniform = false
			end
		end
		if Uniform then
			for _, Group in ipairs(Groups) do
				Bytes[#Bytes+1] = tonumber(Group, 2)
			end
		else
			local Joined = table.concat(Groups)
			if #Joined % 8 ~= 0 then
				return
			end
			for Index = 1, #Joined, 8 do
				Bytes[#Bytes+1] = tonumber(Joined:sub(Index, Index + 7), 2)
			end
		end
		return BytesToString(Bytes), #Groups > 1
	end
	local function ParseNumbers(Value, Base, MaxDigits, MaxValue)
		if not Value:match("^[%d%s,;]+$") then
			return
		end
		local Numbers = {}
		for Token in Value:gmatch("%d+") do
			if #Token > MaxDigits then
				return
			end
			local Number = tonumber(Token, Base)
			if not Number or Number > MaxValue then
				return
			end
			Numbers[#Numbers+1] = Number
		end
		if #Numbers == 0 then
			return
		end
		return Numbers
	end
	local function SafeUtf8Char(Code)
		if Code < 0 or Code > 0x10FFFF or (Code >= 0xD800 and Code <= 0xDFFF) then
			return
		end
		return utf8.char(Code)
	end
	local function DecodeUnicodeEscapes(Value)
		local Count = 0
		local Result = Value:gsub("\\u([dD][89abAB]%x%x)\\u([dD][c-fC-F]%x%x)", function(High, Low)
			Count = Count + 1
			return utf8.char(0x10000 + (tonumber(High, 16) - 0xD800) * 0x400 + (tonumber(Low, 16) - 0xDC00))
		end)
		Result = Result:gsub("\\u{(%x+)}", function(Hex)
			local Char = #Hex <= 6 and SafeUtf8Char(tonumber(Hex, 16))
			if Char then
				Count = Count + 1
			end
			return Char or nil
		end)
		Result = Result:gsub("\\u(%x%x%x%x)", function(Hex)
			local Char = SafeUtf8Char(tonumber(Hex, 16))
			if Char then
				Count = Count + 1
			end
			return Char or nil
		end)
		Result = Result:gsub("\\U(%x%x%x%x%x%x%x%x)", function(Hex)
			local Char = SafeUtf8Char(tonumber(Hex, 16))
			if Char then
				Count = Count + 1
			end
			return Char or nil
		end)
		return Result, Count
	end
	local function DecodeEntities(Value)
		local Count = 0
		local Result = Value:gsub("&(#?%w+);", function(Body)
			local Code
			if Body:match("^#[xX]%x+$") then
				Code = tonumber(Body:sub(3), 16)
			elseif Body:match("^#%d+$") then
				Code = tonumber(Body:sub(2))
			else
				Code = EntityCodes[Body]
			end
			local Char = Code and SafeUtf8Char(Code)
			if Char then
				Count = Count + 1
				return Char
			end
			return
		end)
		return Result, Count
	end
	local function DecodeMorse(Value)
		if not Value:match("^[%.%-/|%s]+$") or not Value:find("[%.%-]") then
			return
		end
		local Normalized = Value:gsub("%s*[/|]%s*", " / "):gsub("%s%s%s+", " / ")
		local Output, Tokens = {}, 0
		for Token in Normalized:gmatch("%S+") do
			if Token == "/" then
				Output[#Output+1] = " "
			else
				local Letter = MorseTable[Token]
				if not Letter then
					return
				end
				Tokens = Tokens + 1
				Output[#Output+1] = Letter
			end
		end
		return table.concat(Output), Tokens
	end
	local function DecodedQuality(Decoded)
		if #Decoded == 0 or PrintableRatio(Decoded) < 0.95 then
			return 0
		end
		local Quality = 0.55 + 0.35 * EnglishScore(Decoded)
		if #Decoded >= 8 then
			Quality = Quality + 0.1
		elseif #Decoded <= 2 then
			Quality = Quality - 0.25
		elseif #Decoded <= 4 then
			Quality = Quality - 0.1
		end
		if #Decoded <= 6 and AlnumRatio(Decoded) < 0.8 then
			Quality = Quality * 0.5
		end
		return Clamp(Quality, 0.05, 1)
	end
	local Results, ByName, Counter = {}, {}, 0
	local function Add(Name, Confidence, Decoded, Note)
		Confidence = Clamp(math.floor(Confidence + 0.5), 1, 99)
		local Existing = ByName[Name]
		if Existing then
			if Confidence > Existing.Confidence then
				Existing.Confidence, Existing.Decoded, Existing.Note = Confidence, Decoded, Note
			end
			return
		end
		Counter = Counter + 1
		local Entry = { Name = Name, Confidence = Confidence, Decoded = Decoded, Note = Note, Order = Counter }
		ByName[Name] = Entry
		Results[#Results+1] = Entry
	end
	local function AddDecoded(Name, Prior, Floor, Decoded, Note)
		local Signature = FindSignature(Decoded)
		local Quality = DecodedQuality(Decoded)
		if Signature then
			Quality = math.max(Quality, 0.85)
			Note = (Note and (Note.."; ") or "").."payload is a "..Signature
		end
		if Quality <= 0 then
			return false
		end
		Add(Name, 100 * Prior * (Floor + (1 - Floor) * Quality), Decoded, Note)
		return true
	end
	local function Finish()
		table.sort(Results, function(A, B)
			if A.Confidence ~= B.Confidence then
				return A.Confidence > B.Confidence
			end
			return A.Order < B.Order
		end)
		local Filtered = {}
		for Index, Entry in ipairs(Results) do
			if Index == 1 or Entry.Confidence >= 20 then
				Filtered[#Filtered+1] = Entry
			end
		end
		if Detailed then
			return Filtered
		end
		local Names = {}
		for _, Entry in ipairs(Filtered) do
			Names[#Names+1] = Entry.Name
		end
		if #Names == 0 then
			Names[1] = "Unknown"
		end
		return Names
	end
	local Trimmed = Trim(Text)
	if Trimmed == "" then
		Add("Whitespace", 90)
		return Finish()
	end
	local First4, First2, First3 = Text:sub(1, 4), Text:sub(1, 2), Text:sub(1, 3)
	if First4 == "\255\254\0\0" or First4 == "\0\0\254\255" then
		Add("UTF-32 BOM", 98)
	elseif First2 == "\255\254" or First2 == "\254\255" then
		Add("UTF-16 BOM", 98)
	elseif First3 == "\239\187\191" then
		Add("UTF-8 BOM", 98)
	end
	local RawSignature = FindSignature(Text)
	if RawSignature then
		Add("Raw "..RawSignature, 95)
	end
	if PrintableRatio(Text) < 0.85 then
		local _, Nulls = Text:gsub("\0", "")
		if #Text >= 4 and Nulls / #Text >= 0.7 then
			Add("UTF-32 (No BOM, Possible)", 55)
		elseif #Text >= 4 and Nulls / #Text >= 0.4 then
			Add("UTF-16 (No BOM, Possible)", 60)
		end
		if #Text >= 8 then
			local MaxBits = math.min(8, math.log(#Text, 2))
			if #Text >= 32 and Entropy(Text) >= 0.92 * MaxBits then
				Add("Encrypted / Compressed Data (High Entropy)", 60)
			else
				Add("Binary Data", 50)
			end
		else
			Add("Binary Data", 40)
		end
		return Finish()
	end
	local Eng = EnglishScore(Trimmed)
	do
		local Head, Body = Trimmed:match("^([%w%-_]+)%.([%w%-_]+)%.[%w%-_]*$")
		if Head then
			local HeadJson, BodyJson = DecodeBase64(Head), DecodeBase64(Body)
			if HeadJson and BodyJson and HeadJson:match("^%s*{") and BodyJson:match("^%s*[%{%[]") then
				local HasAlg = HeadJson:find('"alg"', 1, true) or HeadJson:find('"typ"', 1, true)
				Add("JWT", HasAlg and 98 or 88, HeadJson.."."..BodyJson, "header and payload are Base64URL JSON")
			end
		end
	end
	do
		if Trimmed:match("^[%[{]") and Trimmed:match("[%]}]$") then
			local Parsed = pcall(function()
				return Services.HttpService:JSONDecode(Trimmed)
			end)
			if Parsed then
				Add("JSON", 97)
			elseif IsBalanced(Trimmed) then
				if Trimmed:match('"[^"]*"%s*:') then
					Add("JSON (Possible)", 65)
				elseif Trimmed:match("[%w_]+%s*=") then
					Add("Lua Table Literal (Possible)", 55)
				else
					Add("Serialized Data (Possible)", 40)
				end
			end
		end
	end
	do
		if Trimmed:match("^<[%a!?/]") and Trimmed:match(">$") then
			local Lower = Trimmed:lower()
			local _, Opens = Trimmed:gsub("<", "")
			local _, Closes = Trimmed:gsub(">", "")
			local Matched = Opens == Closes and 1 or 0
			if Lower:match("^<!doctype html") or Lower:find("<html", 1, true) then
				Add("HTML", 90 + 5 * Matched)
			elseif Lower:match("^<roblox") then
				Add("Roblox XML Model", 95)
			elseif Lower:match("^<%?xml") then
				Add("XML", 90 + 5 * Matched)
			else
				Add("XML / HTML", 60 + 25 * Matched)
			end
		end
	end
	do
		local Candidate = Trimmed:gsub("[{}]", "")
		local Pattern = "^"..("%x"):rep(8).."%-"..("%x"):rep(4).."%-"..("%x"):rep(4).."%-"..("%x"):rep(4).."%-"..("%x"):rep(12).."$"
		if Candidate:match(Pattern) then
			Add("UUID / GUID", 97)
		end
	end
	for _, Entry in ipairs(HashPrefixes) do
		if Trimmed:match(Entry[1]) then
			Add(Entry[2], 96)
		end
	end
	do
		local _, Count = Trimmed:gsub("%%%x%x", "")
		if Count > 0 then
			local Decoded = Trimmed:gsub("%%(%x%x)", function(Hex)
				return string.char(tonumber(Hex, 16))
			end)
			local Density = Clamp(Count * 3 / #Trimmed * 2, 0, 1)
			Add("URL Encoding", 60 + 25 * DecodedQuality(Decoded) + 14 * Density, Decoded)
		end
	end
	do
		local Decoded, Count = DecodeEntities(Trimmed)
		if Count > 0 then
			Add("HTML Entities", 85 + math.min(Count, 5), Decoded)
		end
	end
	do
		local Decoded, Count = DecodeUnicodeEscapes(Trimmed)
		if Count > 0 then
			Add("Unicode Escape", 88 + 8 * DecodedQuality(Decoded), Decoded)
		end
	end
	do
		local Count = 0
		local Decoded = Trimmed:gsub("\\x(%x%x)", function(Hex)
			Count = Count + 1
			return string.char(tonumber(Hex, 16))
		end)
		if Count > 0 then
			Add("Hex Escape", 80 + 15 * DecodedQuality(Decoded), Decoded)
		end
	end
	do
		local Count = 0
		local Decoded = Trimmed:gsub("[Uu]%+(%x+)", function(Hex)
			local Char = #Hex <= 6 and SafeUtf8Char(tonumber(Hex, 16))
			if Char then
				Count = Count + 1
			end
			return Char or nil
		end)
		if Count > 0 then
			local Leftover = Trimmed:gsub("[Uu]%+%x+", ""):gsub("[%s,;]", "")
			Add("Unicode Codepoint", Leftover == "" and 96 or 75, Decoded)
		end
	end
	do
		local OctalCount, DecimalCount = 0, 0
		local OctalDecoded = Trimmed:gsub("\\([0-3][0-7][0-7])", function(Digits)
			OctalCount = OctalCount + 1
			return string.char(tonumber(Digits, 8))
		end)
		local DecimalDecoded = Trimmed:gsub("\\(%d%d%d)", function(Digits)
			local Number = tonumber(Digits)
			if Number > 255 then
				return
			end
			DecimalCount = DecimalCount + 1
			return string.char(Number)
		end)
		if OctalCount > 0 then
			local Quality = DecodedQuality(OctalDecoded)
			if Quality > 0 then
				Add("Octal Escape", 70 + 25 * Quality, OctalDecoded)
			end
		end
		if DecimalCount > 0 then
			local Quality = DecodedQuality(DecimalDecoded)
			if Quality > 0 then
				Add("Decimal Escape (Lua)", 70 + 25 * Quality, DecimalDecoded)
			end
		end
	end
	do
		local Count = 0
		local Map = { n = "\n", r = "\r", t = "\t", b = "\b", f = "\f", v = "\v", a = "\a", ["\\"] = "\\", ['"'] = '"', ["'"] = "'" }
		local Decoded = Trimmed:gsub("\\([nrtbfva\\\"'])", function(Char)
			Count = Count + 1
			return Map[Char]
		end)
		if Count > 0 then
			Add("C / Lua Escape", 40 + math.min(Count, 5) * 8, Decoded)
		end
	end
	do
		local Decoded, Tokens = DecodeMorse(Trimmed)
		if Decoded and Tokens > 0 then
			local Base = Tokens >= 3 and 80 or 50
			Add("Morse Code", Base + 15 * EnglishScore(Decoded), Decoded)
		end
	end
	local HexReadable = false
	local PureDigits = Trimmed:match("^%d+$") ~= nil
	do
		local Decoded, Clean = DecodeHex(Trimmed)
		if Decoded then
			local Separated = Clean ~= Trimmed
			HexReadable = DecodedQuality(Decoded) > 0
			if not AddDecoded("Hexadecimal", 0.97, 0.5, Decoded, Separated and "byte-separated" or nil)
				and not ByName["UUID / GUID"] then
				local Confidence = Separated and 55 or 45
				if PureDigits then
					Confidence = 15
				elseif not Clean:find("%d") then
					Confidence = 20
				end
				Add("Hexadecimal (Non-Text Data)", Confidence, Decoded)
			end
		end
	end
	do
		local Decoded, Grouped = DecodeBinary(Trimmed)
		if Decoded and not AddDecoded("Binary", 0.98, 0.8, Decoded, Grouped and "grouped" or nil) then
			if #Trimmed >= 16 then
				Add("Binary (Non-Text Data)", 35, Decoded)
			end
		end
	end
	do
		local Separated = Trimmed:find("[%s,;]") ~= nil
		local Source = Trimmed
		local Penalty = 1
		if not Separated then
			Penalty = 0.8
			Source = (#Trimmed % 3 == 0 and Trimmed:match("^%d+$")) and Trimmed:gsub("(%d%d%d)", "%1 ") or nil
		end
		if Source then
			local Decimal = ParseNumbers(Source, 10, 3, 255)
			if Decimal then
				AddDecoded("Decimal ASCII", 0.95 * Penalty, 0.5, BytesToString(Decimal))
			end
			local Octal = ParseNumbers(Source, 8, 3, 255)
			if Octal then
				AddDecoded("Octal ASCII", 0.9 * Penalty, 0.5, BytesToString(Octal))
			end
			if Separated then
				local Letters = ParseNumbers(Source, 10, 2, 26)
				if Letters and #Letters >= 3 then
					local Chars = {}
					for Index, Number in ipairs(Letters) do
						Chars[Index] = Number >= 1 and string.char(64 + Number) or "?"
					end
					local Decoded = table.concat(Chars)
					local Score = EnglishScore(Decoded)
					if Score >= 0.5 and not Decoded:find("?", 1, true) then
						Add("A1Z26 Cipher", 45 + 45 * Score, Decoded)
					end
				end
			end
		end
	end
	do
		local Compact = Trimmed:gsub("[\r\n]", "")
		local Decoded = #Compact >= 4 and DecodeBase64(Compact)
		if Decoded then
			local UrlSafe = Compact:find("[%-_]") ~= nil
			local Name = UrlSafe and "Base64 URL-safe" or "Base64"
			if not AddDecoded(Name, 0.97, 0.5, Decoded) and #Compact >= 12 then
				local Mixed = #Compact >= 16 and Compact:find("%d") and Compact:find("%l") and Compact:find("%u")
				local Score = 15 + (Compact:find("=") and 20 or 0) + (Mixed and 15 or 0)
					+ (Compact:find("[%+/%-_]") and 10 or 0)
				Add(Namereturn" (Binary Payload)", math.min(Score, 60), Decoded)
			end
		end
	end
	do
		local Compact = Trimmed:gsub("[\r\n]", "")
		local Decoded = #Compact >= 8 and DecodeBase32(Compact)
		if Decoded then
			AddDecoded("Base32", 0.95, 0.5, Decoded)
		end
	end
	do
		local Names = HashByLength[#Trimmed]
		if Names and Trimmed:match("^%x+$") then
			local Base = #Trimmed == 8 and 40 or 72
			if Trimmed:find("%l") and Trimmed:find("%u") then
				Base = Base * 0.6
			end
			if HasShortPeriod(Trimmed, 16) then
				Base = Base * 0.4
			end
			if HexReadable or ByName["Binary"] then
				Base = 10
			elseif PureDigits then
				Base = Base * 0.15
			end
			for Rank, Name in ipairs(Names) do
				Add(Namereturn" Hash (Possible)", Base - (Rank - 1) * 14)
			end
		end
	end
	do
		local _, LetterCount = Trimmed:gsub("[A-Za-z]", "")
		if LetterCount >= 5 and Eng < 0.85 then
			local BestShift, BestScore, BestText = nil, 0, nil
			for Shift = 1, 25 do
				local Shifted = ShiftLetters(Trimmed, Shift)
				local Score = EnglishScore(Shifted)
				if Score > BestScore then
					BestShift, BestScore, BestText = Shift, Score, Shifted
				end
			end
			if BestShift and BestScore >= 0.7 and BestScore - Eng >= 0.3 then
				local Name = BestShift == 13 and "ROT13" or ("Caesar Cipher (shift "..(26 - BestShift)..")")
				Add(Name, 100 * Clamp(0.5 + 0.6 * (BestScore - Eng), 0, 0.92), BestText)
			end
			local Mirrored = Atbash(Trimmed)
			local MirroredScore = EnglishScore(Mirrored)
			if MirroredScore >= 0.7 and MirroredScore - Eng >= 0.3 then
				Add("Atbash Cipher", 100 * Clamp(0.5 + 0.6 * (MirroredScore - Eng), 0, 0.92), Mirrored)
			end
			local Reversed = Trimmed:reverse()
			local ReversedScore = EnglishScore(Reversed)
			if ReversedScore >= 0.7 and ReversedScore - Eng >= 0.3 then
				Add("Reversed Text", 100 * Clamp(0.5 + 0.6 * (ReversedScore - Eng), 0, 0.92), Reversed)
			end
		end
	end
	do
		local Strongest = 0
		for _, Entry in ipairs(Results) do
			if Entry.Confidence > Strongest then
				Strongest = Entry.Confidence
			end
		end
		local Printable = PrintableRatio(Trimmed)
		if Printable >= 0.95 then
			local HasHighBytes = Trimmed:find("[\128-\255]") ~= nil
			local Confidence = 15 + 80 * Eng
			if Strongest >= 60 then
				Confidence = math.min(Confidence, 45)
			end
			if HasHighBytes and utf8.len(Trimmed) then
				Add("UTF-8 Text", math.max(Confidence, 70))
			end
			Add(Eng >= 0.5 and "Plain Text (English)" or "Plain Text", Confidence)
		end
		if PureDigits then
			Add("Numeric String", 40)
		end
	end
	return Finish()
end
lib.Encode.Escape = function(self, String)
	if self ~= lib.Encode then String = self end
	return lib.Escape:Encode(String)
end
lib.Decode.Escape = function(self, String)
	if self ~= lib.Decode then String = self end
	return lib.Escape:Decode(String)
end
lib.Encode.Hex = function(self, String)
	if self ~= lib.Encode then String = self end
	return lib.Hex:Encode(String)
end
lib.Decode.Hex = function(self, String)
	if self ~= lib.Decode then String = self end
	return lib.Hex:Decode(String)
end
lib.Encode.Base64 = function(self, String)
	if self ~= lib.Encode then String = self end
	return lib.Base64:Encode(String)
end
lib.Decode.Base64 = function(self, String)
	if self ~= lib.Decode then String = self end
	return lib.Base64:Decode(String)
end
lib.TextToBase64 = function(self, String)
	if self ~= lib then String = self end
	return lib.Base64:Encode(String)
end
lib.Base64ToText = function(self, String)
	if self ~= lib then String = self end
	return lib.Base64:Decode(String)
end
lib.TextToHex = function(self, String)
	if self ~= lib then String = self end
	return lib.Hex:Encode(String)
end
lib.HexToText = function(self, String)
	if self ~= lib then String = self end
	return lib.Hex:Decode(String)
end
lib.TextToEscape = function(self, String)
	if self ~= lib then String = self end
	return lib.Escape:Encode(String)
end
lib.EscapeToText = function(self, String)
	if self ~= lib then String = self end
	return lib.Escape:Decode(String)
end
lib.Compress = function(self, String)
	if self ~= lib then String = self end
	return buffer.tostring(
		Services.EncodingService:Base64Encode(
			Services.EncodingService:CompressBuffer(
				buffer.fromstring(String),
				Enum.CompressionAlgorithm.Zstd,
				1
			)
		)
	)
end
lib.Decompress = function(self, String)
	if self ~= lib then String = self end
	return buffer.tostring(
		Services.EncodingService:DecompressBuffer(
			Services.EncodingService:Base64Decode(
				buffer.fromstring(String)
			),
			Enum.CompressionAlgorithm.Zstd
		)
	)
end
lib.Base64.Encode = function(self, String)
	if self ~= lib.Base64 then String = self end
	String = tostring(String)
	return ((String:gsub(".", function(Char)
		local Byte, Result = Char:byte(), ""
		for i = 8, 1, -1 do
			Result = Result..(Byte % 2^i - Byte % 2^(i-1) > 0 and "1" or "0")
		end
		return Result
	end).."0000"):gsub("%d%d%d?%d?%d?%d?", function(Bits)
		if #Bits < 6 then return "" end
		local Number = 0
		for i = 1, 6 do
			Number = Number + (Bits:sub(i,i) == "1" and 2^(6-i) or 0)
		end
		return Alphabet:sub(Number+1, Number+1)
	end)..({"", "==", "="})[#String % 3+1])
end
lib.Base64.Decode = function(self, String)
	if self ~= lib.Base64 then String = self end
	String = tostring(String)
	String = String:gsub("[^"..Alphabet.."=]", "")
	return (String:gsub(".", function(Char)
		if Char == "=" then return "" end
		local Number = Alphabet:find(Char)-1
		local Bits = ""
		for i = 6, 1, -1 do
			Bits = Bits..(Number % 2^i - Number % 2^(i-1) > 0 and "1" or "0")
		end
		return Bits
	end):gsub("%d%d%d?%d?%d?%d?%d?%d?", function(Bits)
		if #Bits ~= 8 then return "" end
		local Number = 0
		for i = 1, 8 do
			Number = Number + (Bits:sub(i,i) == "1" and 2^(8-i) or 0)
		end
		return string.char(Number)
	end))
end
lib.Hex.Encode = function(self, String)
	if self ~= lib.Hex then String = self end
	String = tostring(String)
	return (String:gsub("[\0-\255]", function(Byte)
		return string.format("%02X", string.byte(Byte))
	end))
end
lib.Hex.Decode = function(self, String)
	if self ~= lib.Hex then String = self end
	String = tostring(String)
	return (String:gsub("%x%x", function(Byte)
		return string.char(tonumber(Byte, 16))
	end))
end
lib.Escape.Encode = function(self, String)
	if self ~= lib.Escape then String = self end
	String = tostring(String)
	return (String:gsub("[\0-\255]", function(Byte)
		return "\\"..string.byte(Byte).."/"
	end))
end
lib.Escape.Decode = function(self, String)
	if self ~= lib.Escape then String = self end
	String = tostring(String)
	return (String:gsub("\\(%d+)/", function(Byte)
	    local Number = tonumber(Byte)
	    if Number and Number >= 0 and Number <= 255 then
	        return string.char(Number)
	    end
	    return "\\"..Byte.."/"
	end))
end
lib.CompressString = lib.Compress
lib.DecompressString = lib.Decompress
lib.Text2Escape = lib.TextToEscape
lib.Escape2Text = lib.EscapeToText
lib.EscapeEncode = lib.TextToEscape
lib.EscapeDecode = lib.EscapeToText
lib.Text2Hex = lib.TextToHex
lib.Hex2Text = lib.HexToText
lib.HexEncode = lib.TextToHex
lib.HexDecode = lib.HexToText
lib.Text2Base64 = lib.TextToBase64
lib.Base642Text = lib.Base64ToText
lib.Base64Encode = lib.TextToBase64
lib.Base64Decode = lib.Base64ToText
lib.Toclipboard = lib.Setclipboard
lib.ToClipboard = lib.Setclipboard
lib.SetClipboard = lib.Setclipboard
lib.GetObjectFromPath = lib.PathToObject
lib.ObjectToPath = lib.GetFullPath
lib.HttpRequest = lib.Request
lib.SafeWriteFile = lib.WriteFile
lib.SmartWriteFile = lib.WriteFile
lib.WrapString = lib.QuoteString
lib.ReadOnlyProperties = lib.GetReadOnlyProperties
lib.WritableProperties = lib.GetWritableProperties
lib.HiddenProperties = lib.GetHiddenProperties
lib.HiddenProperty = lib.GetHiddenProperty
lib.AllProperties = lib.GetAllProperties
lib.GetReadOnlyInstanceProperties = lib.GetReadOnlyProperties
lib.GetWritableInstanceProperties = lib.GetWritableProperties
lib.GetHiddenInstanceProperties = lib.GetHiddenProperties
lib.GetHiddenInstanceProperty = lib.GetHiddenProperty
lib.GetAllInatanceProperties = lib.GetAllProperties
lib.Limit = lib.TweenNumber
lib.CreateCloneCharacter = lib.CreateFakeCharacter
lib.GetInstanceMethod = lib.GetMethods
lib.GetInstanceEvents = lib.GetEvents

local Custom = {
	plr = plr,
	lib = lib,
	temp = {},
}
for Index, Value in pairs(Services) do
	Custom[Index] = Value
end
local LayoutLevel = 2
local CurrentEnv = getfenv(LayoutLevel)
local Env = setmetatable({}, {
	__index = function(self, Key)
		if Custom[Key] ~= nil then
			return Custom[Key]
		end
		if Key == "char" then
			return plr.Character
		elseif Key == "hrp" then
			return plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		elseif Key == "hum" then
			return plr.Character and plr.Character:FindFirstChildWhichIsA("Humanoid")
		elseif Key == "Camera" then
			return workspace.CurrentCamera
		elseif Key == "Backpack" then
			return plr:FindFirstChildWhichIsA("Backpack")
		end
		return CurrentEnv[Key]
	end,
})
setfenv(LayoutLevel, Env)
