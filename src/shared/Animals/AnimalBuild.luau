--!strict
-- Builds a stud-voxel animal from its exported <Name>Data module (assets/Animals/<Name>/out).
-- One studded Part per box, welded to an invisible bone part ("B_<bone>"); bone parts are chained with
-- Motor6Ds in the "Joints" folder (AnimalAnimator writes Motor6D.Transform). Root sits on the ground at `place`.
-- Used by the server (player characters) and the client (picker previews). Nothing here touches gameplay state.
local STUD_FACES = { "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }

local function build(data: any, place: CFrame, name: string, k: number, noStud: { [string]: boolean }): Model
	local model = Instance.new("Model")
	model.Name = name

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.one * 0.4
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide, root.CanQuery, root.CanTouch = false, false, false
	root.Massless = true
	root.CFrame = place
	root.Parent = model
	model.PrimaryPart = root

	local joints = Instance.new("Folder")
	joints.Name = "Joints"
	joints.Parent = model

	local bones: { [string]: BasePart } = {}
	local heads: { [string]: Vector3 } = {}
	for _, b in data.Bones do -- parents come before children
		local boneName: string, parentName: string?, pos: Vector3 = b[1], b[2], b[3] * k
		heads[boneName] = pos
		local p = Instance.new("Part")
		p.Name = "B_" .. boneName
		p.Size = Vector3.one * 0.2
		p.Transparency = 1
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.Massless = true
		p.CFrame = place * CFrame.new(pos)
		p.Parent = model
		bones[boneName] = p

		local m = Instance.new("Motor6D")
		m.Name = boneName
		m.Part0 = if parentName then bones[parentName] else root
		m.Part1 = p
		m.C0 = CFrame.new(pos - (if parentName then heads[parentName] else Vector3.zero))
		m:SetAttribute("Parent", parentName or "")
		m.Parent = joints
	end

	for _, bx in data.Boxes do
		local bone: string, key: string = bx[1], bx[2]
		local size: Vector3 = bx[3] * k
		local cf = CFrame.fromMatrix(bx[4] * k, bx[5], bx[6], bx[7])
		local p = Instance.new(if bx[8] == "Wedge" then "WedgePart" else "Part") :: BasePart
		if bx[8] == "Cyl" then
			(p :: Part).Shape = Enum.PartType.Cylinder
		end
		p.Name = key
		p.Size = size
		p.CFrame = place * cf
		p.Color = Color3.fromHex(data.Colors[key])
		if data.Glow and data.Glow[key] then
			p.Material = Enum.Material.Neon
		elseif noStud[key] then
			p.Material = Enum.Material.SmoothPlastic
		else
			p.Material = Enum.Material.Plastic
			for _, f in STUD_FACES do
				(p :: any)[f] = Enum.SurfaceType.Studs
			end
		end
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.Massless = true
		p.CastShadow = size.Magnitude > 0.6 -- tiny eye shines and whiskers skip shadows
		local w = Instance.new("Weld")
		w.Part0 = bones[bone]
		w.Part1 = p
		w.C0 = CFrame.new(heads[bone]):Inverse() * cf -- bone parts are world-aligned at rest
		w.Parent = p
		p.Parent = model
	end
	model:SetAttribute("BuildScale", k)
	return model
end

return build
