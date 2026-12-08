--!strict
-- AnimalBody: builds an animal character body (stud-voxel model from AnimalBuild + an invisible collision
-- HumanoidRootPart + invisible Head + Humanoid without Animator). Used for player characters (AnimalService) and
-- for bot fighters (Combat/Bot). Clients animate the Motor6Ds (AnimalAnimate.client), cosmetic only.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals"))
local AnimalFolder = Shared:WaitForChild("Animals")
local build = require(AnimalFolder:WaitForChild("AnimalBuild"))

local AnimalBody = {}
local dataCache: { [string]: any } = {}

local function animalData(id: string): any
	local name = Animals[id].Model :: string
	if not dataCache[name] then
		dataCache[name] = require(AnimalFolder:WaitForChild(name .. "Data") :: ModuleScript)
	end
	return dataCache[name]
end

function AnimalBody.build(id: string, ground: CFrame, name: string, displayName: string): (Model, number, Vector3)
	local def = Animals[id]
	local model = build(animalData(id), ground, name, def.Scale, def.NoStud)
	local root = model.PrimaryPart :: BasePart -- AnimalBuild sets Root as PrimaryPart
	root.Anchored = false

	-- collision body sized from the animal (tails and ears ignored by the 0.6 factor)
	local _, ext = model:GetBoundingBox()
	local height = ext.Y
	local hrpSize = Vector3.new(math.max(1, ext.X * 0.6), math.max(1.2, height * 0.5), math.max(1, ext.Z * 0.45))
	local hipHeight = height * 0.25
	local hrp = Instance.new("Part")
	hrp.Name = "HumanoidRootPart"
	hrp.Size = hrpSize
	hrp.Transparency = 1
	hrp.CanCollide = true
	hrp.CanTouch = true
	hrp.CFrame = ground * CFrame.new(0, hipHeight + hrpSize.Y / 2, 0)
	hrp.Parent = model
	local weld = Instance.new("Weld")
	weld.Name = "AnimalRoot"
	weld.Part0 = hrp
	weld.Part1 = root
	weld.C0 = CFrame.new(0, -(hipHeight + hrpSize.Y / 2), 0)
	weld.Parent = hrp

	-- invisible Head on the head bone: name tag and camera focus
	-- lihfolk-ignore: findfirstchild-chain (type cast only; nil handled below)
	local headBone = model:FindFirstChild("B_head") :: BasePart?
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.one * math.max(0.6, height * 0.2)
	head.Transparency = 1
	head.CanCollide, head.CanQuery, head.CanTouch = false, false, false
	head.Massless = true
	head.CFrame = if headBone then headBone.CFrame else hrp.CFrame
	head.Parent = model
	local hw = Instance.new("Weld")
	hw.Part0 = headBone or hrp
	hw.Part1 = head
	hw.Parent = head

	local hum = Instance.new("Humanoid")
	hum.RigType = Enum.HumanoidRigType.R15
	hum.AutomaticScalingEnabled = false
	hum.RequiresNeck = false
	hum.BreakJointsOnDeath = false
	hum.HipHeight = hipHeight
	hum.WalkSpeed = def.WalkSpeed
	hum.UseJumpPower = true
	hum.JumpPower = def.JumpPower
	hum.DisplayName = displayName
	hum.NameOcclusion = Enum.NameOcclusion.OccludeAll
	-- no Animator: it would reset every Motor6D.Transform that AnimalAnimate writes
	hum.Parent = model

	model.PrimaryPart = hrp
	model:SetAttribute("Animal", id)
	model:SetAttribute("BodyHeight", height) -- camera and hit reach read these
	model:SetAttribute("BodyLength", hrpSize.Z)
	return model, height, ext
end

return AnimalBody
