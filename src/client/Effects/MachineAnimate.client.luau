--!strict
-- Cosmetic motion for gym machines (client only): treadmill belt slats scroll toward the runner.
-- A machine opts in with a "Slats" folder holding attributes BeltCFrame (CFrame at belt centre, -Z = runner side),
-- Length (studs) and Speed (studs/s). Machines are found by the "TrainingMachine" tag; far ones are skipped.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local RANGE = 220 -- studs from the camera

type Belt = { slats: { BasePart }, cf: CFrame, length: number, speed: number, offset: number }
local belts: { [Instance]: Belt } = {}

local function add(machine: Instance)
	local folder = machine:FindFirstChild("Slats")
	if not folder then
		return
	end
	local cf, length, speed = folder:GetAttribute("BeltCFrame"), folder:GetAttribute("Length"), folder:GetAttribute("Speed")
	if typeof(cf) ~= "CFrame" or typeof(length) ~= "number" or typeof(speed) ~= "number" then
		return
	end
	local slats = {}
	for _, s in folder:GetChildren() do
		if s:IsA("BasePart") then
			table.insert(slats, s)
		end
	end
	belts[machine] = { slats = slats, cf = cf, length = length, speed = speed, offset = 0 }
end

CollectionService:GetInstanceAddedSignal("TrainingMachine"):Connect(add)
CollectionService:GetInstanceRemovedSignal("TrainingMachine"):Connect(function(m)
	belts[m] = nil
end)
for _, m in CollectionService:GetTagged("TrainingMachine") do
	add(m)
end

RunService.RenderStepped:Connect(function(dt)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local camPos = cam.CFrame.Position
	for machine, b in belts do
		if (b.cf.Position - camPos).Magnitude > RANGE then
			continue
		end
		local n = #b.slats
		if n == 0 then continue end
		local gap = b.length / n
		b.offset = (b.offset + dt * b.speed * (if machine:GetAttribute("OccupantUserId") then 1 else 0.12)) % b.length
		local shift = b.offset
		for i, s in b.slats do
			-- moves toward -Z (the runner); wraps from the front roller back to the head end
			local z = b.length / 2 - ((i - 0.5) * gap + shift) % b.length
			s.CFrame = b.cf * CFrame.new(0, 0, z)
		end
	end
end)
