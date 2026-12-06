--!strict
-- Manual Studio-only test. Insert as a temporary server Script DURING Play with an animal selected.
-- Not mapped by Rojo. Never enable in a published place.
assert(game:GetService("RunService"):IsStudio(), "Studio only")
local service = require(game.ServerScriptService.Server.Core.TrainingService)
local player = game.Players:GetPlayers()[1]
assert(player and player.Character and player.Character:GetAttribute("Animal"), "Choose an animal first")
local root = player.Character:FindFirstChild("HumanoidRootPart") :: BasePart
local original = root.CFrame
service.Stop(player)
task.wait(0.6)
root.CFrame = CFrame.new(0, 5, 0)
local far, reason = service.Start(player, workspace.Map.StrengthGym.WeightRack1)
assert(not far and reason == "Too far away", "Remote start must fail")
local count = 0
for _, machine in game:GetService("CollectionService"):GetTagged("TrainingMachine") do
	task.wait(0.55)
	local pad = machine:FindFirstChild("UsePad") :: BasePart
	root.CFrame = pad.CFrame + Vector3.new(0, root.Size.Y / 2 + 1, 0)
	assert(service.Start(player, machine), machine.Name .. " start")
	assert(not service.Start(player, machine), "Duplicate session accepted")
	local before = player:GetAttribute("TrainingReps") or 0
	task.wait(2.3)
	assert((player:GetAttribute("TrainingReps") or 0) > before, machine.Name .. " gain")
	service.Stop(player)
	assert(not root.Anchored and machine:GetAttribute("OccupantUserId") == nil, machine.Name .. " release")
	count += 1
end
root.CFrame = original
print("TRAINING_SMOKE_PASS", count, "stations; distance, duplicate, gain and release checks")
