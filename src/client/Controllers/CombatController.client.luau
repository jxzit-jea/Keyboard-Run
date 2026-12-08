--!strict
-- Combat input and local feel (client). While the local player is in a fight (player attribute FightId):
--   * third-person FightCamera (free rotation, never overhead), cursor locked on PC (Left Ctrl frees it)
--   * Attack: left click / F / gamepad R2 or X / touch button.  Dash: Q / gamepad R1 or B / touch button.
--   * dash direction = current move input relative to the camera (any of 8+ directions); standing still dashes
--     back from the camera's facing. The client moves its own animal (it owns its physics) and the server
--     validates cooldown, state, distance and ring bounds.
--   * attacks play locally on press (prediction); the server decides hits, clashes and damage.
-- Knockback and clash push from the server are applied here to the local body.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Combat = require(Shared:WaitForChild("Config"):WaitForChild("Combat"))
local Remotes = require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
local FightCamera = require(script.Parent:WaitForChild("FightCamera"))

local player = Players.LocalPlayer
local actionEvent = Remotes.event("CombatAction")
local combatEvent = Remotes.event("CombatEvent")

local function serverNow(): number
	return workspace:GetServerTimeNow()
end

local function body(): (Model?, BasePart?, Humanoid?)
	local c = player.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if c and root and root:IsA("BasePart") and hum then
		return c, root, hum
	end
	return nil, nil, nil
end

local function num(name: string): number
	local v = player:GetAttribute(name)
	return if typeof(v) == "number" then v else 0
end

local function live(): boolean
	return player:GetAttribute("FightId") ~= nil and player:GetAttribute("FightPhase") == "Live"
end

-- velocity burst on our own body (we own its physics); horizontal only so gravity still works
local bursts = 0
local function burst(velocity: Vector3, seconds: number)
	local _, root, hum = body()
	if not (root and hum) then
		return
	end
	-- dashes and knockback move the body without turning it (a backstep keeps facing the opponent)
	bursts += 1
	hum.AutoRotate = false
	task.delay(seconds, function()
		bursts -= 1
		if bursts == 0 and hum.Parent then
			hum.AutoRotate = true
		end
	end)
	local att = Instance.new("Attachment")
	att.Name = "LocalBurst"
	att.Parent = root
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	lv.MaxAxesForce = Vector3.new(1, 0, 1) * 1e6
	lv.VectorVelocity = velocity
	lv.Parent = root
	task.delay(seconds, function()
		att:Destroy()
		lv:Destroy()
	end)
end

local localDashAt = -math.huge
local localAttackAt = -math.huge

local function opponentModel(): Model?
	local c = player.Character
	local id = player:GetAttribute("FightId")
	if not c or not id then
		return nil
	end
	for _, p in Players:GetPlayers() do
		if p ~= player and p.Character and p.Character:GetAttribute("FightId") == id then
			return p.Character
		end
	end
	local fights = workspace:FindFirstChild("Fights")
	if fights then
		for _, m in fights:GetChildren() do
			if m:IsA("Model") and m:GetAttribute("FightId") == id then
				return m
			end
		end
	end
	return nil
end

local function attack()
	if not live() then
		return
	end
	local t = serverNow()
	if t < num("AttackReadyAt") - Combat.AttackGrace or t < localAttackAt + 0.15 or t < localDashAt + Combat.Dash.Duration then
		return
	end
	localAttackAt = t
	local c, root = body()
	if c and root then
		-- local soft aim: turn toward the opponent if it is inside the assist cone (the server applies the same rule)
		local opp = opponentModel()
		local oppRoot = opp and opp.PrimaryPart
		if oppRoot then
			local to = Vector3.new(oppRoot.Position.X - root.Position.X, 0, oppRoot.Position.Z - root.Position.Z)
			local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
			if to.Magnitude > 0.1 and look.Magnitude > 0.1 then
				local angle = math.deg(math.acos(math.clamp(look.Unit:Dot(to.Unit), -1, 1)))
				if angle <= Combat.SoftAimAngle and to.Magnitude <= 40 then
					root.CFrame = CFrame.lookAt(root.Position, root.Position + to.Unit)
				end
			end
		end
		c:SetAttribute("LocalAttackAt", os.clock()) -- AnimalAnimate plays the attack clip now (prediction)
	end
	actionEvent:FireServer("Attack")
end

local function dash()
	if not live() then
		return
	end
	local t = serverNow()
	if t < num("DashReadyAt") - Combat.AttackGrace or t < localDashAt + Combat.Dash.Duration + Combat.Dash.Cooldown - 0.05 then
		return
	end
	local c, root, hum = body()
	if not (c and root and hum) then
		return
	end
	local state = c:GetAttribute("FightState")
	if state ~= nil and state ~= "Ready" then
		return -- the server allows dashes only from Ready (a missed attack stays punishable)
	end
	local dir = Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z)
	if dir.Magnitude < 0.15 then
		local look = FightCamera.flatLook()
		dir = if Combat.Dash.IdleDirection == "Facing" then look else -look
	end
	dir = dir.Unit
	localDashAt = t
	local distance = num("FightDashDistance")
	if distance <= 0 then
		distance = Combat.Dash.BaseDistance
	end
	burst(dir * (distance / Combat.Dash.Duration), Combat.Dash.Duration)
	c:SetAttribute("LocalDashAt", os.clock())
	actionEvent:FireServer("Dash", dir.X, dir.Z)
end

-- keyboard / mouse / gamepad ------------------------------------------------------------------------------------
UserInputService.InputBegan:Connect(function(input, processed)
	if player:GetAttribute("FightId") == nil then
		return
	end
	local k, u = input.KeyCode, input.UserInputType
	if k == Enum.KeyCode.LeftControl or k == Enum.KeyCode.LeftAlt then
		FightCamera.setCursorFree(not FightCamera.cursorFree())
		return
	end
	if processed then
		return
	end
	if u == Enum.UserInputType.MouseButton1 or k == Enum.KeyCode.F or k == Enum.KeyCode.ButtonR2 or k == Enum.KeyCode.ButtonX then
		if u == Enum.UserInputType.MouseButton1 and FightCamera.cursorFree() then
			return -- free cursor = clicking UI, not attacking
		end
		attack()
	elseif k == Enum.KeyCode.Q or k == Enum.KeyCode.ButtonR1 or k == Enum.KeyCode.ButtonB then
		dash()
	end
end)

-- touch buttons (FightHUD fires these BindableEvents)
task.spawn(function()
	local gui = player:WaitForChild("PlayerGui"):WaitForChild("BeastUI")
	local a = gui:WaitForChild("AttackRequested") :: BindableEvent
	local d = gui:WaitForChild("DashRequested") :: BindableEvent
	a.Event:Connect(attack)
	d.Event:Connect(dash)
end)

-- server presentation events that move our own body ------------------------------------------------------------
combatEvent.OnClientEvent:Connect(function(kind: string, data: any)
	local c = player.Character
	if not c or typeof(data) ~= "table" then
		return
	end
	if kind == "Hit" and data.t == c and typeof(data.kb) == "Vector3" then
		burst(data.kb, 0.16)
	elseif kind == "Clash" and (data.a == c or data.b == c) then
		local other = if data.a == c then data.b else data.a
		local _, root = body()
		if root and typeof(other) == "Instance" and other:IsA("Model") and other.PrimaryPart then
			local away = Vector3.new(root.Position.X - other.PrimaryPart.Position.X, 0, root.Position.Z - other.PrimaryPart.Position.Z)
			if away.Magnitude > 0.1 then
				burst(away.Unit * (data.push or Combat.ClashPush), 0.15)
			end
		end
	end
end)

-- fight on / off: camera mode --------------------------------------------------------------------------------------
local function refresh()
	if player:GetAttribute("FightId") ~= nil then
		FightCamera.start()
	else
		FightCamera.stop()
	end
end
player:GetAttributeChangedSignal("FightId"):Connect(refresh)
player.CharacterAdded:Connect(function()
	task.defer(refresh)
end)
refresh()
