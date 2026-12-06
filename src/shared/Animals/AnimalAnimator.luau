--!strict
-- Plays the exported <Name>Clips on a model built by AnimalBuild (client side, cosmetic only).
-- Clip key = { frame, { qx,qy,qz,qw per bone in Clips.Bones order ..., rootX, rootY, rootZ } } at Data.Fps.
-- Root translation is in Data studs, so it is multiplied by the build scale k.
local Animator = {}
Animator.__index = Animator

export type Animator = typeof(setmetatable(
	{} :: {
		Motors: { [string]: Motor6D },
		Clips: { [string]: { Length: number, Keys: { any } } },
		Fps: number,
		Name: string?,
		Loop: boolean,
		Time: number,
		Speed: number,
		Fade: number,
		FadeT: number,
		From: { [string]: CFrame },
	},
	Animator
))

function Animator.new(model: Model, clips: any, k: number, fps: number?): Animator
	local self = setmetatable({
		Motors = {},
		Clips = {},
		Fps = fps or 30,
		Name = nil,
		Loop = true,
		Time = 0,
		Speed = 1,
		Fade = 0,
		FadeT = 0,
		From = {},
	}, Animator)
	for _, m in (model:WaitForChild("Joints") :: Folder):GetChildren() do
		self.Motors[m.Name] = m :: Motor6D
	end
	local order: { string } = clips.Bones
	local n = #order
	for name, clip in clips.Clips do
		local keys = {}
		for i, key in clip.Keys do
			local v = key[2]
			local pose = {}
			for b, bone in order do
				local o = (b - 1) * 4
				pose[bone] = CFrame.new(0, 0, 0, v[o + 1], v[o + 2], v[o + 3], v[o + 4])
			end
			local r = n * 4
			pose[order[1]] = CFrame.new(v[r + 1] * k, v[r + 2] * k, v[r + 3] * k) * pose[order[1]]
			keys[i] = { key[1], pose }
		end
		self.Clips[name] = { Length = clip.Length, Keys = keys }
	end
	return self
end

-- Starts a clip (no-op if it is already playing); returns its length in seconds.
function Animator.Play(self: Animator, name: string, loop: boolean, fade: number?): number
	local clip = self.Clips[name]
	if not clip then
		return 0
	end
	if self.Name ~= name then
		for bone, m in self.Motors do
			self.From[bone] = m.Transform
		end
		self.Name, self.Loop, self.Time = name, loop, 0
		self.Fade, self.FadeT = fade or 0.2, 0
	end
	return clip.Length / self.Fps
end

local function sample(keys: { any }, frame: number)
	for i = 1, #keys - 1 do
		local a, b = keys[i], keys[i + 1]
		if frame <= b[1] then
			return a, b, math.clamp((frame - a[1]) / (b[1] - a[1]), 0, 1)
		end
	end
	local last = keys[#keys]
	return last, last, 0
end

function Animator.Step(self: Animator, dt: number)
	local clip = self.Name and self.Clips[self.Name]
	if not clip then
		return
	end
	self.Time += dt * self.Speed
	local frame = self.Time * self.Fps
	if frame >= clip.Length then
		if self.Loop then
			frame %= clip.Length
			self.Time = frame / self.Fps
		else
			frame = clip.Length
		end
	end
	local a, b, u = sample(clip.Keys, frame)
	self.FadeT += dt
	local f = if self.Fade > 0 then math.min(self.FadeT / self.Fade, 1) else 1
	for bone, m in self.Motors do
		local cf = a[2][bone]:Lerp(b[2][bone], u)
		m.Transform = if f < 1 then (self.From[bone] or CFrame.identity):Lerp(cf, f) else cf
	end
end

-- True once a non-looping clip has reached its end.
function Animator.Finished(self: Animator): boolean
	local clip = self.Name and self.Clips[self.Name]
	return clip ~= nil and not self.Loop and self.Time * self.Fps >= clip.Length
end

return Animator
