--!strict
-- Original local-space exercise poses for the existing animal skeletons.
-- Installed in the same animator so locomotion and training never fight over joints.
local TrainingAnimations = {}
function TrainingAnimations.alignGrip(animator: any, character: Model)
	local target = character:GetAttribute("TrainingGrip")
	if character:GetAttribute("TrainingKind") ~= "PullupBar" or typeof(target) ~= "Vector3" then return end
	local root = animator.Motors.root
	if not root or not root.Part0 then return end
	local frames: {[string]: CFrame} = {}
	local function world(bone: string): CFrame
		if frames[bone] then return frames[bone] end
		local motor = animator.Motors[bone]
		local parent = motor:GetAttribute("Parent")
		local base = if typeof(parent) == "string" and parent ~= "" then world(parent) else motor.Part0.CFrame
		local cf = base * motor.C0 * motor.Transform * motor.C1:Inverse()
		frames[bone] = cf
		return cf
	end
	local scale = character:GetAttribute("BuildScale") or 1
	local gorilla = animator.Motors["fore.L"] ~= nil
	local limb = if gorilla then "fore." else "leg."
	local palm = CFrame.new(0, -(if gorilla then 1.4 else 0.6) * scale, 0)
	local center = ((world(limb .. "L") * palm).Position + (world(limb .. "R") * palm).Position) / 2
	local delta = root.Part0.CFrame:VectorToObjectSpace(target - center)
	root.Transform = CFrame.new(delta) * root.Transform
end
function TrainingAnimations.install(animator: any, scale: number)
	for _, kind in { "Weights", "PullupBar", "Companionship" } do
		local keys = {}
		for frame = 0, 60, 5 do
			local cycle = (1 - math.cos(frame / 60 * math.pi * 2)) / 2
			local pose: {[string]: CFrame} = {}
			for bone in animator.Motors do
				local cf = CFrame.identity
				if kind == "Companionship" then
					if bone == "body" then cf = CFrame.new(0, cycle * 0.07 * scale, 0) end
					if bone == "head" then cf = CFrame.Angles(0, math.sin(frame / 60 * math.pi * 2) * 0.12, -0.08) end
					if string.find(bone, "tail") then cf = CFrame.Angles(0, math.sin(frame / 60 * math.pi * 2) * 0.18, 0) end
				else
					if bone == "root" then
						cf = CFrame.new(0, (if kind == "PullupBar" then cycle * 0.85 else -cycle * 0.3) * scale, 0)
					elseif bone == "body" then cf = CFrame.Angles(-cycle * 0.15, 0, 0)
					elseif bone == "head" then cf = CFrame.Angles(cycle * 0.18, 0, 0)
					elseif string.find(bone, "fore") then cf = CFrame.Angles(-cycle * 1.0, 0, 0)
					elseif string.find(bone, "arm") or (string.find(bone, "leg") and not animator.Motors["arm.L"]) then
						cf = CFrame.Angles(if kind == "PullupBar" then -1.8 + cycle * 0.55 else -cycle * 0.85, 0, 0)
					elseif string.find(bone, "hind") or string.find(bone, "leg") then cf = CFrame.Angles(cycle * 0.35, 0, 0) end
				end
				pose[bone] = cf
			end
			table.insert(keys, {frame, pose})
		end
		animator.Clips["Train" .. kind] = {Length = 60, Keys = keys}
	end
end
return TrainingAnimations
