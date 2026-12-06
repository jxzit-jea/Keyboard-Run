-- Studio sync without a Rojo server (Agent 1, 2026-12-06). Paste into the Studio command bar or run through the
-- Studio MCP execute_luau tool, in Edit mode.
-- 1. rojo build tools/studio/sync.project.json -o build/kr_sync.rbxm   (tree: Folder{Shared, Server, Client})
-- 2. copy it to %LOCALAPPDATA%\Roblox\Versions\<studio version>\content\kr_sync_<n>.rbxm (new n each time:
--    Studio caches rbxasset files by name)
-- 3. set FILE below and run. Existing scripts keep their instance (Source is replaced); new ones are cloned in.
--    Scripts that exist in Studio but not in the repo are listed, never deleted.
local FILE = "rbxasset://kr_sync_1.rbxm"
local src = game:GetObjects(FILE)[1]
local roots = {
	Shared = game.ReplicatedStorage:FindFirstChild("Shared"),
	Server = game.ServerScriptService:FindFirstChild("Server"),
	Client = game.StarterPlayer.StarterPlayerScripts:FindFirstChild("Client"),
}
local log, seen = {}, {}
local function sync(from: Instance, to: Instance)
	for _, child in from:GetChildren() do
		local existing = to:FindFirstChild(child.Name)
		if existing and existing.ClassName ~= child.ClassName then
			table.insert(log, "class change " .. existing:GetFullName())
			existing:Destroy()
			existing = nil
		end
		if not existing then
			local c = child:Clone()
			for _, d in c:GetDescendants() do
				seen[d] = true
			end
			seen[c] = true
			c.Parent = to
			table.insert(log, "new " .. c:GetFullName())
		else
			seen[existing] = true
			if child:IsA("LuaSourceContainer") and (existing :: any).Source ~= (child :: any).Source then
				(existing :: any).Source = (child :: any).Source
				table.insert(log, "upd " .. existing:GetFullName())
			end
			sync(child, existing)
		end
	end
end
for name, root in roots do
	assert(root, "missing root " .. name)
	sync(src:FindFirstChild(name) :: Instance, root)
end
local extra = {}
for _, root in roots do
	for _, d in root:GetDescendants() do
		if d:IsA("LuaSourceContainer") and not seen[d] then
			table.insert(extra, d:GetFullName())
		end
	end
end
src:Destroy()
print(table.concat(log, "\n") .. "\nNot in repo (left alone): " .. table.concat(extra, ", "))
