--!strict
-- Read-only UI adapter. Handles stats arriving after the UI and folder replacement.
local Animals = require(script.Parent.Parent.Config.Animals)
local View = {}
export type Stats = {[string]: number}

function View.read(player: Instance, species: string): Stats
	local def = Animals[species]
	assert(def, "Unknown animal")
	local container = player:FindFirstChild("TrainingStats")
	local folder = container and container:FindFirstChild(species)
	local result: Stats = {}
	for key, base in def.Stats do
		local value = folder and folder:GetAttribute(key)
		result[key] = if typeof(value) == "number" and value == value and math.abs(value) < math.huge then value else base
	end
	return result
end

function View.bind(player: Instance, species: string, changed: (Stats) -> ()): () -> ()
	local connections: {RBXScriptConnection} = {}
	local disposed = false
	local rebuild: () -> ()
	local function disconnect()
		for _, connection in connections do connection:Disconnect() end
		table.clear(connections)
	end
	rebuild = function()
		if disposed then return end
		disconnect()
		local function watchChildren(parent: Instance, name: string)
			local function onChild(child: Instance)
				if child.Name == name then rebuild() end
			end
			table.insert(connections, parent.ChildAdded:Connect(onChild))
			table.insert(connections, parent.ChildRemoved:Connect(onChild))
		end
		watchChildren(player, "TrainingStats")
		local container = player:FindFirstChild("TrainingStats")
		if container then
			watchChildren(container, species)
			local folder = container:FindFirstChild(species)
			if folder then
				table.insert(connections, folder.AttributeChanged:Connect(function()
					if not disposed then changed(View.read(player, species)) end
				end))
			end
		end
		changed(View.read(player, species))
	end
	rebuild()
	return function() disposed = true; disconnect() end
end
return View
