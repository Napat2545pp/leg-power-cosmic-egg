--!nonstrict
-- Dumbbells V2 builder (PROTOTYPE route: Roblox Parts, see DECISIONS.md D-016).
-- Run in Studio Edit mode. Creates / replaces ONLY:
--   ReplicatedStorage.Assets.Equipment.Dumbbells_v2
--   Workspace.Showcase_v2
-- It never touches Dumbbells_v1 or Workspace.Showcase.
-- Contract: Documentation/DUMBBELLS_V2.md §3.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local pi, rad = math.pi, math.rad
local V3 = Vector3.new
local Angles = CFrame.Angles
local M = Enum.Material
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

local HX = 1.3 -- head centre distance from grip centre

---------------------------------------------------------------- build state
local current: Model
local handlePart: BasePart
local weldTarget = {} -- part -> part it is rigidly welded to (default: handle)
local hasJoint = {} -- parts that already carry an animated Weld
local attachTo: BasePart? = nil -- when set, new parts weld to this hub

local function P(name, shape, size, cf, color, mat, props)
	local p
	if shape == "Wedge" then
		p = Instance.new("WedgePart")
	else
		p = Instance.new("Part")
		p.Shape = Enum.PartType[shape]
	end
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if props then
		for k, v in props do p[k] = v end
	end
	if attachTo then weldTarget[p] = attachTo end
	p.Parent = current
	return p
end

local function cyl(name, len, dia, cf, color, mat, props) -- axis = local X of cf
	return P(name, "Cylinder", V3(len, dia, dia), cf, color, mat, props)
end
local function cylY(name, len, dia, cf, color, mat, props) -- axis = local Y of cf
	return P(name, "Cylinder", V3(len, dia, dia), cf * Angles(0, 0, pi / 2), color, mat, props)
end
local function ball(name, dia, cf, color, mat, props)
	return P(name, "Ball", V3(dia, dia, dia), cf, color, mat, props)
end

local function tag(inst, tagName, attrs)
	CollectionService:AddTag(inst, tagName)
	if attrs then
		for k, v in attrs do inst:SetAttribute(k, v) end
	end
end

-- ring of n block segments around the local X axis of cf
local function ring(name, cf, R, n, axial, radial, color, mat, props, perSeg)
	local chord = 2 * (R + radial / 2) * math.tan(pi / n)
	for i = 0, n - 1 do
		local p = P(name, "Block", V3(axial, radial, chord), cf * Angles(i * 2 * pi / n, 0, 0) * CFrame.new(0, R, 0), color, mat, props)
		if perSeg then perSeg(p, i) end
	end
end

-- hexagonal prism along local X; d = distance across flats
local function hex(name, cf, len, d, color, mat, props)
	for k = 0, 2 do
		P(name, "Block", V3(len + k * 0.004, d, d / math.sqrt(3)), cf * Angles(k * pi / 3, 0, 0), color, mat, props)
	end
end

-- stepped, twisted spike growing along local +Y of cf from cf's origin
local WIDTHS = { [2] = { 1, 0.5 }, [3] = { 1, 0.68, 0.34 }, [4] = { 1, 0.78, 0.52, 0.26 } }
local function spike(name, cf, len, w, colors, mat, props, segs)
	segs = segs or 4
	local h = len / segs
	for i = 0, segs - 1 do
		local wi = w * WIDTHS[segs][i + 1]
		local c = typeof(colors) == "table" and colors[math.min(i + 1, #colors)] or colors
		P(name, "Block", V3(wi, h, wi), cf * CFrame.new(0, (i + 0.5) * h, 0) * Angles(0, i * pi / 4, 0), c, mat, props)
	end
end

-- cf whose +Y points at angle theta from the head's +X (outward), rotated phi about the bar
local function dirCF(base, thetaDeg, phiDeg)
	return base * Angles(rad(phiDeg), 0, 0) * Angles(0, 0, -(pi / 2 - rad(thetaDeg)))
end

local function eachHead(fn)
	for _, s in { 1, -1 } do
		local base = CFrame.new(s * HX, 0, 0) * (s == 1 and CFrame.identity or Angles(0, pi, 0))
		fn(base, s)
	end
end

-- invisible hub that spins about its local Y (client DisplayAnimator drives SpinWeld.C0)
local function spinHub(name, cf, speed, phase)
	local hub = ball(name, 0.1, cf, rgb(255, 255, 255), M.SmoothPlastic, { Transparency = 1, CastShadow = false })
	local w = Instance.new("Weld")
	w.Name = "SpinWeld"
	w.Part0 = handlePart
	w.Part1 = hub
	w.C0 = handlePart.CFrame:ToObjectSpace(cf)
	w.Parent = hub
	hasJoint[hub] = true
	tag(hub, "LPSpin", { Speed = speed, Phase = phase or 0 })
	return hub
end

local function handle(o)
	handlePart = cyl("Handle", 1.9, 0.34, CFrame.identity, o.bar, o.barMat or M.Metal)
	local g = Instance.new("Attachment")
	g.Name = "Grip"
	g.Parent = handlePart
	current.PrimaryPart = handlePart
	if o.grip then
		cyl("GripSleeve", 1.12, 0.38, CFrame.identity, o.grip, o.gripMat or M.Rubber)
	end
	for _, s in { 1, -1 } do
		cyl("Collar", 0.16, 0.52, CFrame.new(s * 0.68, 0, 0), o.collar, o.collarMat or M.Metal, o.collarProps)
	end
end

local TEX = {
	spark = "rbxasset://textures/particles/sparkles_main.dds",
	fire = "rbxasset://textures/particles/fire_main.dds",
	smoke = "rbxasset://textures/particles/smoke_main.dds",
}
local function NS(...) -- NS(t0, v0, t1, v1, ...)
	local a = { ... }
	local k = {}
	for i = 1, #a, 2 do table.insert(k, NumberSequenceKeypoint.new(a[i], a[i + 1])) end
	return NumberSequence.new(k)
end
local function emit(part, name, props)
	local a = Instance.new("Attachment")
	a.Name = name .. "Att"
	a.Parent = part
	local e = Instance.new("ParticleEmitter")
	e.Name = name
	for k, v in props do e[k] = v end
	e.Parent = a
	return e
end
local function light(part, color, range, brightness, pulse)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range * 0.75 -- toned down after the hold test: full values washed out the character
	l.Brightness = brightness * 0.5
	l.Shadows = false
	l.Parent = part
	if pulse then tag(l, "LPPulse", { Amp = pulse, Speed = 3, Phase = 0 }) end
	return l
end

---------------------------------------------------------------- tier 1
local function BasicIron()
	local iron, dark, steel = rgb(84, 87, 96), rgb(44, 46, 52), rgb(150, 153, 162)
	handle({ bar = rgb(92, 94, 100), grip = rgb(24, 24, 27), collar = rgb(104, 106, 114) })
	eachHead(function(b)
		cyl("Plate1", 0.30, 1.60, b * CFrame.new(-0.28, 0, 0), iron, M.Metal)
		cyl("Plate2", 0.28, 1.34, b * CFrame.new(0.01, 0, 0), iron, M.Metal)
		cyl("Plate3", 0.24, 1.06, b * CFrame.new(0.27, 0, 0), iron, M.Metal)
		cyl("Seam", 0.05, 1.66, b * CFrame.new(-0.28, 0, 0), dark, M.Metal)
		cyl("Seam", 0.05, 1.40, b * CFrame.new(0.01, 0, 0), dark, M.Metal)
		cyl("Seam", 0.05, 1.12, b * CFrame.new(0.27, 0, 0), dark, M.Metal)
		hex("Nut", b * CFrame.new(0.44, 0, 0), 0.12, 0.46, steel, M.Metal)
		cyl("BoltEnd", 0.1, 0.2, b * CFrame.new(0.52, 0, 0), rgb(165, 167, 175), M.Metal)
		for i = 0, 5 do
			cyl("Stud", 0.06, 0.12, b * Angles(i * pi / 3, 0, 0) * CFrame.new(0.4, 0.38, 0), steel, M.Metal)
		end
		for i = 0, 7 do -- cast ribs on the big plate's outer face
			P("Rib", "Block", V3(0.05, 0.12, 0.07), b * Angles(i * pi / 4, 0, 0) * CFrame.new(-0.12, 0.735, 0), dark, M.Metal)
		end
	end)
end

---------------------------------------------------------------- tier 2
local function HeavySteel()
	local body, band, brass = rgb(74, 84, 100), rgb(150, 158, 172), rgb(214, 168, 72)
	handle({ bar = rgb(120, 126, 138), grip = rgb(38, 42, 52), gripMat = M.DiamondPlate, collar = brass })
	eachHead(function(b)
		hex("Block", b, 0.8, 1.5, body, M.DiamondPlate)
		hex("Band", b, 0.22, 1.62, band, M.Metal)
		hex("Chamfer", b * CFrame.new(-0.44, 0, 0), 0.1, 1.15, band, M.Metal)
		hex("Chamfer", b * CFrame.new(0.44, 0, 0), 0.1, 1.15, band, M.Metal)
		for i = 0, 5 do
			local a = b * Angles(i * pi / 3, 0, 0)
			ball("Rivet", 0.13, a * CFrame.new(0, 0.82, 0.22), brass, M.Metal)
			ball("Rivet", 0.13, a * CFrame.new(0, 0.82, -0.22), brass, M.Metal)
		end
		cyl("Boss", 0.1, 0.72, b * CFrame.new(0.52, 0, 0), brass, M.Metal)
		hex("Nut", b * CFrame.new(0.6, 0, 0), 0.1, 0.4, band, M.Metal)
	end)
end

---------------------------------------------------------------- tier 3
local function PowerCore()
	local gun, yellow, black, core = rgb(58, 62, 72), rgb(255, 198, 40), rgb(22, 22, 24), rgb(255, 190, 60)
	handle({ bar = rgb(96, 100, 110), grip = black, collar = yellow })
	for _, s in { 1, -1 } do
		cyl("Hazard", 0.05, 0.54, CFrame.new(s * 0.62, 0, 0), black, M.Metal)
		cyl("Hazard", 0.05, 0.54, CFrame.new(s * 0.74, 0, 0), black, M.Metal)
	end
	eachHead(function(b)
		P("PlateIn", "Block", V3(0.14, 1.5, 1.5), b * CFrame.new(-0.36, 0, 0), gun, M.Metal)
		P("PlateOut", "Block", V3(0.14, 1.5, 1.5), b * CFrame.new(0.36, 0, 0), gun, M.Metal)
		for _, sy in { 1, -1 } do
			for _, sz in { 1, -1 } do
				local c = b * CFrame.new(0, sy * 0.58, sz * 0.58)
				cyl("Piston", 0.6, 0.18, c, rgb(190, 194, 204), M.Metal)
				cyl("PistonSleeve", 0.26, 0.28, c, yellow, M.Metal)
				cyl("Bolt", 0.05, 0.18, c * CFrame.new(0.45, 0, 0), yellow, M.Metal)
			end
		end
		local coreBall = ball("Core", 0.84, b, core, M.Neon)
		tag(coreBall, "LPPulse", { Amp = 0.3, Speed = 4, Phase = 0 })
		cyl("CoreBand", 0.08, 0.94, b, gun, M.Metal)
		cyl("Axle", 0.62, 0.2, b, gun, M.Metal)
		cyl("Window", 0.04, 0.62, b * CFrame.new(0.44, 0, 0), core, M.Neon)
		ring("WindowFrame", b * CFrame.new(0.45, 0, 0), 0.36, 8, 0.07, 0.09, yellow, M.Metal)
		light(coreBall, core, 9, 1.6, 0.6)
		emit(coreBall, "Sparks", {
			Texture = TEX.spark, Rate = 5, Lifetime = NumberRange.new(0.25, 0.5), Speed = NumberRange.new(2, 4),
			SpreadAngle = Vector2.new(180, 180), Size = NS(0, 0.22, 1, 0), Color = ColorSequence.new(rgb(255, 225, 120)),
			LightEmission = 1, Transparency = NS(0, 0, 1, 1),
		})
	end)
end

---------------------------------------------------------------- tier 4
local function NeonEnergy()
	local mag, cyan, dark = rgb(255, 60, 200), rgb(60, 235, 255), rgb(26, 24, 40)
	handle({ bar = dark, grip = rgb(14, 14, 22), collar = cyan, collarMat = M.Neon })
	for _, s in { 1, -1 } do -- energy tubes: glass sleeve with neon filament outside the grip
		cyl("TubeGlass", 0.3, 0.44, CFrame.new(s * 0.88, 0, 0), rgb(200, 240, 255), M.Glass, { Transparency = 0.55 })
		local f = cyl("TubeCore", 0.3, 0.2, CFrame.new(s * 0.88, 0, 0), mag, M.Neon)
		tag(f, "LPPulse", { Amp = 0.5, Speed = 6, Phase = s })
	end
	eachHead(function(b)
		cyl("Hub", 0.7, 0.34, b, dark, M.Metal)
		for _, x in { -0.22, 0.22 } do
			ring("RingOuter", b * CFrame.new(x, 0, 0), 0.76, 12, 0.16, 0.14, mag, M.Neon, nil, function(p, i)
				tag(p, "LPPulse", { Amp = 0.65, Speed = 5, Phase = -i * 2 * pi / 12 })
			end)
		end
		ring("RingInner", b, 0.48, 10, 0.12, 0.1, cyan, M.Neon, nil, function(p, i)
			tag(p, "LPPulse", { Amp = 0.65, Speed = 5, Phase = i * 2 * pi / 10 })
		end)
		P("Spoke", "Block", V3(0.08, 1.0, 0.08), b, dark, M.Metal)
		P("Spoke", "Block", V3(0.08, 1.0, 0.08), b * Angles(pi / 2, 0, 0), dark, M.Metal)
		for k = 0, 3 do
			cyl("Link", 0.6, 0.1, b * Angles(pi / 4 + k * pi / 2, 0, 0) * CFrame.new(0, 0.76, 0), dark, M.Metal)
		end
		cyl("Emitter", 0.28, 0.16, b * CFrame.new(0.48, 0, 0), cyan, M.Neon)
		cyl("EmitterGlass", 0.3, 0.3, b * CFrame.new(0.48, 0, 0), rgb(200, 240, 255), M.Glass, { Transparency = 0.6 })
		local hub = current:FindFirstChild("Hub")
		light(P("LightAnchor", "Block", V3(0.1, 0.1, 0.1), b, dark, M.Metal, { Transparency = 1 }), mag, 10, 1.4, 0.5)
	end)
end

---------------------------------------------------------------- tier 5
local function Crystal()
	local c1, c2, tip, silver = rgb(140, 225, 255), rgb(200, 170, 255), rgb(240, 250, 255), rgb(200, 206, 220)
	local glass = { Transparency = 0.22, Reflectance = 0.18 }
	handle({ bar = silver, grip = rgb(230, 232, 245), gripMat = M.SmoothPlastic, collar = c2, collarMat = M.Glass, collarProps = { Transparency = 0.2 } })
	eachHead(function(b)
		local heart = ball("Heart", 0.74, b, rgb(235, 215, 255), M.Neon)
		tag(heart, "LPPulse", { Amp = 0.35, Speed = 2.5, Phase = 0 })
		hex("Seat", b * CFrame.new(-0.34, 0, 0), 0.2, 0.86, silver, M.Metal)
		spike("ShardMain", dirCF(b * CFrame.new(-0.2, 0, 0), 0, 0), 1.2, 0.74, { c1, c1, c2, tip }, M.Glass, glass)
		for i = 0, 5 do
			local even = i % 2 == 0
			spike("Shard", dirCF(b, even and 52 or 82, i * 60), even and 1.08 or 0.86, even and 0.46 or 0.38,
				even and { c2, c2, c1, tip } or { c1, c1, c2, tip }, M.Glass, glass)
		end
		for i = 0, 2 do
			spike("ShardBack", dirCF(b, 122, 30 + i * 120), 0.56, 0.3, { c1, c2, tip }, M.Glass, glass, 3)
		end
		light(heart, rgb(210, 190, 255), 8, 1.2)
		emit(heart, "Sparkles", {
			Texture = TEX.spark, Rate = 6, Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(0.3, 1),
			SpreadAngle = Vector2.new(180, 180), Size = NS(0, 0, 0.3, 0.32, 1, 0), Color = ColorSequence.new(rgb(225, 240, 255)),
			LightEmission = 1, Transparency = NS(0, 0, 1, 1), RotSpeed = NumberRange.new(-90, 90),
		})
	end)
end

---------------------------------------------------------------- tier 6
local function Flame()
	local rock, magma = rgb(46, 38, 38), rgb(255, 110, 25)
	local fl = { rgb(255, 105, 20), rgb(255, 150, 30), rgb(255, 200, 60), rgb(255, 240, 150) }
	handle({ bar = rgb(40, 34, 34), barMat = M.Basalt, grip = rgb(20, 18, 18), collar = rgb(92, 44, 28) })
	for _, s in { 1, -1 } do
		local g = cyl("Ember", 0.05, 0.4, CFrame.new(s * 0.8, 0, 0), magma, M.Neon)
		tag(g, "LPPulse", { Amp = 0.5, Speed = 7, Phase = s })
	end
	eachHead(function(b)
		local core = ball("Magma", 1.1, b, magma, M.Neon)
		tag(core, "LPPulse", { Amp = 0.18, Speed = 6, Phase = 0 })
		for _, d in { { 35, 0 }, { 35, 120 }, { 35, 240 }, { 90, 60 }, { 90, 180 }, { 90, 300 }, { 145, 0 }, { 145, 120 }, { 145, 240 }, { 90, 0 }, { 90, 240 } } do
			local c = dirCF(b, d[1], d[2])
			if c.UpVector.Y < 0.45 then
				P("Shell", "Block", V3(0.5, 0.14, 0.5), c * CFrame.new(0, 0.54, 0) * Angles(0, rad(d[2] * 0.7), 0), rock, M.Basalt)
			end
		end
		spike("FlameMain", b * CFrame.new(0, 0.3, 0), 1.05, 0.52, fl, M.Neon)
		spike("FlameSide", b * CFrame.new(0.22, 0.28, 0) * Angles(0, 0, rad(-28)), 0.72, 0.34, fl, M.Neon)
		spike("FlameSide", b * CFrame.new(-0.2, 0.28, 0.1) * Angles(rad(25), 0, rad(22)), 0.6, 0.3, fl, M.Neon)
		spike("FlameSide", b * CFrame.new(0, 0.28, -0.22) * Angles(rad(-30), 0, 0), 0.55, 0.28, fl, M.Neon)
		for _, p in current:GetChildren() do
			if p.Name == "FlameMain" or p.Name == "FlameSide" then
				if not CollectionService:HasTag(p, "LPPulse") then
					tag(p, "LPPulse", { Amp = 0.3, Speed = 9, Phase = p.Position.Y * 5 + p.Position.X })
				end
			end
		end
		light(core, rgb(255, 140, 50), 11, 1.8, 0.7)
		emit(core, "Fire", {
			Texture = TEX.fire, Rate = 12, Lifetime = NumberRange.new(0.45, 0.8), Speed = NumberRange.new(1.5, 2.6),
			EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(18, 18), Size = NS(0, 0.75, 0.5, 0.5, 1, 0),
			Color = ColorSequence.new(rgb(255, 190, 70), rgb(255, 70, 20)), LightEmission = 0.9, Transparency = NS(0, 0.3, 1, 1),
			Rotation = NumberRange.new(0, 360), Acceleration = V3(0, 2, 0),
		})
		emit(core, "Embers", {
			Texture = TEX.spark, Rate = 4, Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(2, 3.5),
			EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(40, 40), Size = NS(0, 0.14, 1, 0),
			Color = ColorSequence.new(rgb(255, 200, 90)), LightEmission = 1, Transparency = NS(0, 0, 1, 1), Acceleration = V3(0, 3, 0),
		})
	end)
end

---------------------------------------------------------------- tier 7
local function Frost()
	local ice, pale, glow = rgb(170, 222, 255), rgb(222, 244, 255), rgb(215, 245, 255)
	handle({ bar = rgb(205, 228, 245), grip = rgb(240, 248, 255), gripMat = M.SmoothPlastic, collar = ice, collarMat = M.Ice })
	for _, s in { 1, -1 } do
		spike("Icicle", CFrame.new(s * 0.72, -0.2, 0) * Angles(pi, 0, 0), 0.5, 0.18, { ice, pale, glow }, M.Ice, nil, 3)
		spike("Icicle", CFrame.new(s * 0.88, -0.14, 0.05) * Angles(pi, 0, 0), 0.3, 0.13, { ice, pale }, M.Ice, nil, 2)
	end
	eachHead(function(b)
		hex("Hub", b, 0.34, 0.56, ice, M.Ice)
		local gem = ball("Gem", 0.32, b * CFrame.new(0.2, 0, 0), glow, M.Neon)
		tag(gem, "LPPulse", { Amp = 0.3, Speed = 2, Phase = 0 })
		for k = 0, 5 do
			local a = b * Angles(k * pi / 3, 0, 0)
			P("Arm", "Block", V3(0.15, 0.8, 0.15), a * CFrame.new(0, 0.5, 0), ice, M.Ice)
			for _, sg in { 1, -1 } do
				P("Branch", "Block", V3(0.11, 0.36, 0.11), a * CFrame.new(0, 0.56, 0) * Angles(sg * rad(50), 0, 0) * CFrame.new(0, 0.18, 0), pale, M.Ice)
				P("Branch", "Block", V3(0.09, 0.22, 0.09), a * CFrame.new(0, 0.3, 0) * Angles(sg * rad(50), 0, 0) * CFrame.new(0, 0.11, 0), pale, M.Ice)
			end
			P("Tip", "Block", V3(0.17, 0.24, 0.24), a * CFrame.new(0, 0.96, 0) * Angles(rad(45), 0, 0), glow, M.Glass, { Transparency = 0.15, Reflectance = 0.2 })
			-- small front flake, turned 30 degrees
			P("ArmSmall", "Block", V3(0.1, 0.42, 0.1), b * CFrame.new(0.24, 0, 0) * Angles(k * pi / 3 + pi / 6, 0, 0) * CFrame.new(0, 0.26, 0), pale, M.Ice)
		end
		light(gem, rgb(170, 225, 255), 8, 1.1)
		emit(gem, "Snow", {
			Texture = TEX.spark, Rate = 5, Lifetime = NumberRange.new(1.2, 1.8), Speed = NumberRange.new(0.2, 0.7),
			SpreadAngle = Vector2.new(180, 180), Size = NS(0, 0.16, 1, 0.05), Color = ColorSequence.new(rgb(235, 248, 255)),
			LightEmission = 0.6, Transparency = NS(0, 0, 0.7, 0.2, 1, 1), Acceleration = V3(0, -1.2, 0), RotSpeed = NumberRange.new(-60, 60),
		})
	end)
end

---------------------------------------------------------------- tier 8
local function ToxicCore()
	local olive, lime, yellow, red = rgb(74, 82, 58), rgb(140, 255, 60), rgb(240, 200, 30), rgb(205, 48, 48)
	handle({ bar = rgb(88, 94, 80), barMat = M.CorrodedMetal, grip = rgb(22, 26, 20), collar = yellow })
	eachHead(function(b)
		local liquid = cyl("Liquid", 0.72, 0.9, b, lime, M.Neon)
		tag(liquid, "LPPulse", { Amp = 0.25, Speed = 2.2, Phase = 0 })
		cyl("Tank", 0.8, 1.1, b, rgb(190, 255, 170), M.Glass, { Transparency = 0.55 })
		for _, x in { -0.47, 0.47 } do
			cyl("Cap", 0.14, 1.25, b * CFrame.new(x, 0, 0), olive, M.CorrodedMetal)
			cyl("HazardBand", 0.05, 1.31, b * CFrame.new(x, 0, 0), yellow, M.Metal)
		end
		for k = 0, 3 do
			cyl("Cage", 0.9, 0.1, b * Angles(pi / 4 + k * pi / 2, 0, 0) * CFrame.new(0, 0.62, 0), olive, M.Metal)
		end
		-- valve wheel on the outer cap
		cyl("ValveStem", 0.14, 0.12, b * CFrame.new(0.58, 0, 0), olive, M.Metal)
		ring("ValveWheel", b * CFrame.new(0.66, 0, 0), 0.3, 8, 0.07, 0.07, red, M.Metal)
		P("ValveSpoke", "Block", V3(0.05, 0.6, 0.06), b * CFrame.new(0.66, 0, 0), red, M.Metal)
		P("ValveSpoke", "Block", V3(0.05, 0.6, 0.06), b * CFrame.new(0.66, 0, 0) * Angles(pi / 2, 0, 0), red, M.Metal)
		-- feed pipe loop under the tank (kept away from the grip)
		cylY("Pipe", 0.3, 0.12, b * CFrame.new(-0.47, -0.74, 0), olive, M.Metal)
		cylY("Pipe", 0.3, 0.12, b * CFrame.new(0.47, -0.74, 0), olive, M.Metal)
		cyl("Pipe", 0.94, 0.12, b * CFrame.new(0, -0.88, 0), olive, M.Metal)
		ball("Elbow", 0.17, b * CFrame.new(-0.47, -0.88, 0), olive, M.Metal)
		ball("Elbow", 0.17, b * CFrame.new(0.47, -0.88, 0), olive, M.Metal)
		local glowPipe = cyl("PipeGlow", 0.42, 0.16, b * CFrame.new(0, -0.88, 0), lime, M.Neon)
		tag(glowPipe, "LPPulse", { Amp = 0.5, Speed = 4, Phase = 1 })
		-- filler cap on top
		cylY("Filler", 0.16, 0.3, b * CFrame.new(0, 0.6, 0), olive, M.Metal)
		cylY("FillerCap", 0.07, 0.38, b * CFrame.new(0, 0.7, 0), yellow, M.Metal)
		light(liquid, rgb(150, 255, 80), 9, 1.3, 0.4)
		emit(liquid, "Bubbles", {
			Texture = TEX.smoke, Rate = 6, Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(0.2, 0.5),
			SpreadAngle = Vector2.new(180, 180), Size = NS(0, 0.06, 0.8, 0.16, 1, 0), Color = ColorSequence.new(rgb(200, 255, 140)),
			LightEmission = 0.8, Transparency = NS(0, 0.2, 1, 1), Acceleration = V3(0, 1.4, 0), LockedToPart = true,
		})
	end)
end

---------------------------------------------------------------- tier 9
local function Galaxy()
	local deep, pink, violet, cyan = rgb(48, 34, 120), rgb(255, 150, 230), rgb(170, 130, 255), rgb(110, 220, 255)
	handle({ bar = rgb(44, 34, 92), barMat = M.Foil, grip = rgb(20, 16, 42), collar = violet, collarMat = M.Neon })
	local n = 0
	eachHead(function(b)
		n += 1
		local planet = ball("Planet", 1.15, b, deep, M.SmoothPlastic, { Reflectance = 0.12 })
		cyl("Belt", 0.05, 1.17, b * CFrame.new(0.2, 0, 0), cyan, M.Neon)
		cyl("Belt", 0.08, 1.165, b * CFrame.new(-0.14, 0, 0), violet, M.Neon)
		ball("Storm", 0.26, dirCF(b, 60, 40) * CFrame.new(0, 0.5, 0), pink, M.Neon)
		-- tilted ring system around the bar axis
		local ringHubCF = b * Angles(0, rad(35), 0) * Angles(0, 0, -(pi / 2 - rad(20)))
		local hub = spinHub("RingHub", ringHubCF, 0.35, n)
		attachTo = hub
		ring("Ring", ringHubCF * Angles(0, 0, pi / 2), 0.84, 16, 0.05, 0.3, pink, M.Neon, { Transparency = 0.12 }, function(p, i)
			if i % 2 == 1 then p.Color = violet end
			if i % 8 == 0 then p.Transparency = 0.7 end
		end)
		ring("RingThin", ringHubCF * Angles(0, 0, pi / 2), 1.04, 16, 0.04, 0.07, cyan, M.Neon, { Transparency = 0.35 })
		-- moons on two counter-rotating hubs
		local m1 = spinHub("MoonHub", b * Angles(0, 0, -(pi / 2 + rad(15))), 1.3, n * 2)
		attachTo = m1
		ball("Moon", 0.22, m1.CFrame * CFrame.new(1.12, 0, 0), rgb(235, 235, 255), M.Neon)
		local m2 = spinHub("MoonHub", b * Angles(rad(40), 0, 0) * Angles(0, 0, -(pi / 2 - rad(8))), -0.9, n * 3)
		attachTo = m2
		ball("Moon", 0.15, m2.CFrame * CFrame.new(-0.98, 0, 0), cyan, M.Neon)
		attachTo = nil
		light(planet, violet, 9, 1.2)
		emit(planet, "StarMotes", {
			Texture = TEX.spark, Rate = 6, Lifetime = NumberRange.new(1, 1.6), Speed = NumberRange.new(0.3, 0.8),
			SpreadAngle = Vector2.new(180, 180), Size = NS(0, 0, 0.3, 0.24, 1, 0), Color = ColorSequence.new(rgb(200, 180, 255), rgb(120, 220, 255)),
			LightEmission = 1, Transparency = NS(0, 0, 1, 1), RotSpeed = NumberRange.new(-120, 120),
		})
	end)
end

---------------------------------------------------------------- tier 10
local function Divine()
	local gold, ivory, glow = rgb(255, 205, 80), rgb(255, 248, 228), rgb(255, 244, 200)
	handle({ bar = rgb(246, 242, 232), barMat = M.Marble, grip = rgb(255, 252, 244), gripMat = M.SmoothPlastic, collar = gold })
	local n = 0
	eachHead(function(b)
		n += 1
		local orb = ball("Orb", 0.9, b, glow, M.Neon)
		tag(orb, "LPPulse", { Amp = 0.2, Speed = 2, Phase = 0 })
		for _, x in { -0.2, 0.2 } do
			ring("Cradle", b * CFrame.new(x, 0, 0), 0.5, 8, 0.1, 0.1, gold, M.Metal)
		end
		for k = 0, 3 do
			P("Claw", "Block", V3(0.62, 0.1, 0.14), b * Angles(pi / 4 + k * pi / 2, 0, 0) * CFrame.new(0, 0.5, 0), gold, M.Metal)
		end
		spike("Finial", b * CFrame.new(0.42, 0, 0) * Angles(0, 0, -pi / 2), 0.45, 0.22, gold, M.Metal, nil, 3)
		for k = 0, 7 do
			spike("Ray", b * Angles(k * pi / 4, 0, 0) * CFrame.new(0, 0.54, 0), 0.34, 0.12, { gold, glow }, M.Neon, nil, 2)
		end
		-- halo above the head, spinning about the vertical
		local haloCF = b * CFrame.new(0, 1.05, 0)
		local hub = spinHub("HaloHub", haloCF, 1.1, n)
		attachTo = hub
		ring("Halo", haloCF * Angles(0, 0, pi / 2), 0.42, 10, 0.07, 0.08, gold, M.Neon, nil, function(p, i)
			if i % 5 == 0 then p.Color = glow p.Size = p.Size + V3(0.05, 0.05, 0) end
		end)
		attachTo = nil
		-- two wings per head, feathers fanned outward and up
		for _, wz in { 1, -1 } do
			local wing = b * CFrame.new(0.3, 0.15, 0) * Angles(rad(wz * 32), 0, 0)
			for i = 0, 4 do
				local L = 1.05 - i * 0.13
				local f = wing * Angles(0, 0, rad(12 + i * 14)) * CFrame.new(L / 2 + 0.25, 0, i * 0.025 * wz)
				P("Feather", "Block", V3(L, 0.36 - i * 0.03, 0.05), f, ivory, M.SmoothPlastic)
				P("FeatherSpine", "Block", V3(L * 0.92, 0.06, 0.075), f, gold, M.Metal)
			end
		end
		light(orb, rgb(255, 230, 150), 12, 1.8, 0.4)
		emit(orb, "Aura", {
			Texture = TEX.spark, Rate = 8, Lifetime = NumberRange.new(1, 1.6), Speed = NumberRange.new(0.4, 1),
			SpreadAngle = Vector2.new(180, 180), Size = NS(0, 0, 0.3, 0.3, 1, 0), Color = ColorSequence.new(rgb(255, 240, 180)),
			LightEmission = 1, Transparency = NS(0, 0, 1, 1), Acceleration = V3(0, 1.2, 0), RotSpeed = NumberRange.new(-90, 90),
		})
	end)
end

---------------------------------------------------------------- run
local TIERS = {
	{ "BasicIron", "Basic Iron", BasicIron, rgb(150, 152, 160) },
	{ "HeavySteel", "Heavy Steel", HeavySteel, rgb(150, 170, 200) },
	{ "PowerCore", "Power Core", PowerCore, rgb(255, 198, 40) },
	{ "NeonEnergy", "Neon Energy", NeonEnergy, rgb(255, 60, 200) },
	{ "Crystal", "Crystal", Crystal, rgb(170, 200, 255) },
	{ "Flame", "Flame", Flame, rgb(255, 110, 25) },
	{ "Frost", "Frost", Frost, rgb(170, 222, 255) },
	{ "ToxicCore", "Toxic Core", ToxicCore, rgb(140, 255, 60) },
	{ "Galaxy", "Galaxy", Galaxy, rgb(170, 130, 255) },
	{ "Divine", "Divine", Divine, rgb(255, 205, 80) },
}

local equipment = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Equipment")
assert(equipment:FindFirstChild("Dumbbells_v1"), "Dumbbells_v1 backup is missing; stopping")
local v1Count = #equipment.Dumbbells_v1:GetChildren()

local oldFolder = equipment:FindFirstChild("Dumbbells_v2")
if oldFolder then oldFolder:Destroy() end
local folder = Instance.new("Folder")
folder.Name = "Dumbbells_v2"
folder:SetAttribute("Version", 2)
folder:SetAttribute("Status", "PROTOTYPE")

local report = {}
for tier, t in TIERS do
	current = Instance.new("Model")
	current.Name = t[1]
	weldTarget, hasJoint, attachTo = {}, {}, nil
	t[3]()
	local parts, emitters, lights = 0, 0, 0
	for _, d in current:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
			if d ~= handlePart and not hasJoint[d] then
				local w = Instance.new("WeldConstraint")
				w.Part0 = weldTarget[d] or handlePart
				w.Part1 = d
				w.Parent = d
			end
		elseif d:IsA("ParticleEmitter") then
			emitters += 1
		elseif d:IsA("Light") then
			lights += 1
		end
	end
	current:SetAttribute("Tier", tier)
	current:SetAttribute("TierId", t[1])
	current:SetAttribute("DisplayName", t[2])
	current:SetAttribute("Version", 2)
	current.Parent = folder
	local size = current:GetExtentsSize()
	table.insert(report, string.format("%2d %-11s parts=%3d emitters=%d lights=%d size=%.1f x %.1f x %.1f", tier, t[1], parts, emitters, lights, size.X, size.Y, size.Z))
	task.wait()
end
folder.Parent = equipment

---------------------------------------------------------------- showcase
local oldShow = workspace:FindFirstChild("Showcase_v2")
if oldShow then oldShow:Destroy() end
local show = Instance.new("Model")
show.Name = "Showcase_v2"
local O = V3(0, 300, 1100)
local SPACING, SCALE = 8, 1.4

local function S(name, size, cf, color, mat, props)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if props then for k, v in props do p[k] = v end end
	p.Parent = show
	return p
end
local function label(part, text, color)
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 60
	g.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = color
	t.Text = text
	t.Parent = g
	g.Parent = part
end

S("Floor", V3(92, 1, 30), CFrame.new(O + V3(0, 0, 2)), rgb(27, 31, 59), M.SmoothPlastic)
S("BackWall", V3(92, 18, 1), CFrame.new(O + V3(0, 9, 16.5)), rgb(20, 22, 44), M.SmoothPlastic)
S("SilhouetteBoard", V3(88, 7, 0.2), CFrame.new(O + V3(0, 13, 15.9)), rgb(214, 220, 240), M.SmoothPlastic)
S("Shelf", V3(92, 0.6, 5), CFrame.new(O + V3(0, 9.6, 13.5)), rgb(38, 43, 82), M.SmoothPlastic)
local title = S("Title", V3(40, 2.4, 0.3), CFrame.new(O + V3(0, 17.2, 15.8)), rgb(27, 31, 59), M.SmoothPlastic)
label(title, "DUMBBELLS V2  -  PROTOTYPE  -  colour row / silhouette row", rgb(255, 200, 61))
local spawnPad = S("ViewPoint", V3(6, 0.2, 6), CFrame.new(O + V3(0, 0.6, -9)), rgb(52, 58, 107), M.SmoothPlastic)

for tier, t in TIERS do
	local x = (5.5 - tier) * SPACING -- tier 1 on the viewer's left (viewer looks toward +Z)
	S("Pedestal", V3(1.4, 3.6, 3.6), CFrame.new(O + V3(x, 1.2, -2)) * Angles(0, 0, pi / 2), rgb(38, 43, 82), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	S("PedestalGlow", V3(0.14, 3.8, 3.8), CFrame.new(O + V3(x, 1.7, -2)) * Angles(0, 0, pi / 2), t[4], M.Neon, { Shape = Enum.PartType.Cylinder })
	local plate = S("NamePlate", V3(6.4, 1.1, 0.25), CFrame.new(O + V3(x, 1.0, -4.3)), rgb(18, 20, 43), M.SmoothPlastic)
	label(plate, tier .. "  " .. string.upper(t[2]), t[4])

	local m = folder[t[1]]:Clone()
	m:ScaleTo(SCALE)
	m.PrimaryPart.Anchored = true
	m:PivotTo(CFrame.new(O + V3(x, 5.6, -2)))
	tag(m, "LPDisplay", { SpinSpeed = 0.45, FloatAmp = 0.25, FloatPeriod = 3.2, Phase = tier * 0.6 })
	m.Parent = show

	local g = folder[t[1]]:Clone()
	g.Name = t[1] .. "_Silhouette"
	for _, d in g:GetDescendants() do
		for _, tg in CollectionService:GetTags(d) do CollectionService:RemoveTag(d, tg) end
		if d:IsA("ParticleEmitter") or d:IsA("Light") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			if d.Transparency < 1 then
				d.Color = rgb(30, 32, 46)
				d.Material = M.SmoothPlastic
				d.Transparency = 0
				d.Reflectance = 0
			end
		end
	end
	g:ScaleTo(SCALE)
	g.PrimaryPart.Anchored = true
	g:PivotTo(CFrame.new(O + V3(x, 12.6, 13.5)))
	g.Parent = show
	task.wait()
end
show.Parent = workspace

table.insert(report, "v1 models still present: " .. v1Count)
table.insert(report, "showcase descendants: " .. #show:GetDescendants())
return table.concat(report, "\n")
