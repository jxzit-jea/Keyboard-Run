--!strict
-- Local cosmetic dumbbells follow the animated front limbs, with no physics or rewards.
local Props = {}
function Props.update(character: Model)
	local old = character:FindFirstChild("ExerciseWeights")
	if old then old:Destroy() end
	if character:GetAttribute("TrainingKind") ~= "Weights" then return end
	local folder = Instance.new("Folder")
	folder.Name = "ExerciseWeights"
	folder.Parent = character
	local scaleValue = character:GetAttribute("BuildScale")
	local scale = if typeof(scaleValue) == "number" then scaleValue else 1
	for _, side in {"L", "R"} do
		local bone = character:FindFirstChild("B_fore." .. side) or character:FindFirstChild("B_arm." .. side)
			or character:FindFirstChild("B_leg." .. side)
		if not bone or not bone:IsA("BasePart") then continue end
		for i = -1, 1 do
			local p = Instance.new("Part")
			p.Name = if i == 0 then "Grip" else "Plate"
			p.Size = (if i == 0 then Vector3.new(1.8, 0.25, 0.25) else Vector3.new(0.4, 0.9, 0.9)) * scale
			p.Color = if i == 0 then Color3.fromRGB(190, 205, 215) else Color3.fromRGB(240, 137, 94)
			p.Material = Enum.Material.SmoothPlastic
			p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
			local cf = CFrame.new(i * 0.85 * scale, -0.65 * scale, -0.2 * scale)
			p.CFrame = bone.CFrame * cf
			p.Parent = folder
			local weld = Instance.new("Weld")
			weld.Part0, weld.Part1, weld.C0 = bone, p, cf
			weld.Parent = p
		end
	end
end
return Props
