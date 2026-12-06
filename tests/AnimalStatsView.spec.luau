--!strict
-- Studio test: require this module and pass Shared.UI.AnimalStatsView's export.
return function(view: any)
	local player = Instance.new("Folder")
	local count = 0
	local current: {[string]: number} = {}
	local disconnect = view.bind(player, "Mouse", function(values)
		count += 1
		current = values
	end)
	assert(current.Speed == 9, "Base fallback")
	local container = Instance.new("Folder")
	container.Name, container.Parent = "TrainingStats", player
	task.wait()
	local mouse = Instance.new("Folder")
	mouse.Name = "Mouse"
	mouse:SetAttribute("Speed", 13)
	mouse.Parent = container
	task.wait()
	assert(current.Speed == 13, "Late replication")
	mouse:SetAttribute("Speed", 14.5)
	task.wait()
	assert(current.Speed == 14.5, "Fractional gain")
	local wolf = Instance.new("Folder")
	wolf.Name = "Wolf"
	wolf:SetAttribute("Speed", 50)
	wolf.Parent = container
	task.wait()
	assert(current.Speed == 14.5, "Species isolation")
	mouse:Destroy()
	task.wait()
	assert(current.Speed == 9, "Removal fallback")
	local replacement = Instance.new("Folder")
	replacement.Name = "Mouse"
	replacement:SetAttribute("Speed", 21)
	replacement.Parent = container
	task.wait()
	assert(current.Speed == 21, "Replacement")
	disconnect()
	local before = count
	replacement:SetAttribute("Speed", 23)
	task.wait()
	assert(count == before, "Disconnected observer")
	player:Destroy()
	return "7 checks passed"
end
