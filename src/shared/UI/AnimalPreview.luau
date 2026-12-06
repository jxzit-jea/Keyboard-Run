--!strict
-- 3D animal preview in a ViewportFrame: same lighting for every animal, camera fitted to the model's bounding
-- sphere (a Hamster and a T-Rex both fill the frame), optional slow spin and drag-to-rotate (mouse or touch).
-- One rest-pose template per animal is built once and cloned. Call :Destroy() when the preview goes away.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals"))
local AnimalFolder = Shared:WaitForChild("Animals")
local build = require(AnimalFolder:WaitForChild("AnimalBuild"))

local FOV = 30
local PITCH = math.rad(-14)

local Preview = {}
local templates: { [string]: Model } = {}

local function template(id: string): Model?
	local def = Animals[id]
	if not def or not def.Model then
		return nil
	end
	if not templates[id] then
		local data = require(AnimalFolder:WaitForChild((def.Model :: string) .. "Data") :: ModuleScript)
		templates[id] = build(data, CFrame.new(), id, def.Scale, def.NoStud)
	end
	return templates[id]
end

export type Handle = { Frame: ViewportFrame, Destroy: (self: Handle) -> () }

function Preview.new(parent: Instance, id: string, opts: { Spin: boolean?, Drag: boolean?, Size: UDim2?, Position: UDim2?, Yaw: number?, Zoom: number? }?): Handle?
	local t = template(id)
	if not t then
		return nil
	end
	local o = opts or {}
	local vp = Instance.new("ViewportFrame")
	vp.BackgroundTransparency = 1
	vp.Size = o.Size or UDim2.fromScale(1, 1)
	vp.Position = o.Position or UDim2.new()
	vp.Ambient = Color3.fromRGB(150, 150, 170)
	vp.LightColor = Color3.fromRGB(255, 250, 240)
	vp.LightDirection = Vector3.new(-1, -2, -1)
	local model = t:Clone()
	model.Parent = vp
	local cam = Instance.new("Camera")
	cam.FieldOfView = FOV
	cam.Parent = vp
	vp.CurrentCamera = cam
	vp.Parent = parent

	local center, size = model:GetBoundingBox()
	local radius = size.Magnitude / 2
	local dist = radius / math.sin(math.rad(FOV / 2)) * 0.92 * (o.Zoom or 1) -- Zoom < 1 frames tighter
	local yaw = math.rad(o.Yaw or 200) -- default: front three-quarter view (animals face -Z); 270/90 = side profiles
	local function place()
		cam.CFrame = CFrame.new(center.Position) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(PITCH, 0, 0) * CFrame.new(0, 0, dist)
	end
	place()

	local conns: { RBXScriptConnection } = {}
	local dragging = false
	if o.Spin then
		table.insert(conns, RunService.RenderStepped:Connect(function(dt)
			if not dragging and vp.Visible and vp.AbsoluteSize.X > 0 then
				yaw += dt * 0.5
				place()
			end
		end))
	end
	if o.Drag then
		vp.Active = true
		table.insert(conns, vp.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
			end
		end))
		table.insert(conns, UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end))
		table.insert(conns, UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				yaw -= input.Delta.X * 0.012
				place()
			elseif input.KeyCode == Enum.KeyCode.Thumbstick2 and vp.Visible and math.abs(input.Position.X) > 0.2 then
				yaw -= input.Position.X * 0.05 -- gamepad right stick rotates the open preview
				place()
			end
		end))
	end

	local h = { Frame = vp } :: any
	function h.Destroy(_)
		for _, c in conns do
			c:Disconnect()
		end
		vp:Destroy()
	end
	return h
end

return Preview
