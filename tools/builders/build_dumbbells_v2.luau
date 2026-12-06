--!nonstrict
-- Dumbbells V2 builder (PROTOTYPE route: Roblox Parts, see DECISIONS.md D-016).
-- Run in Studio Edit mode. Transactional: builds off-tree, validates all ten, swaps only if every check passes.
-- Creates / replaces ONLY:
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
	local made = {}
	for k = 0, 2 do
		made[k + 1] = P(name, "Block", V3(len + k * 0.004, d, d / math.sqrt(3)), cf * Angles(k * pi / 3, 0, 0), color, mat, props)
	end
	return made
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
		local sleeve = cyl("GripSleeve", 1.12, 0.38, CFrame.identity, o.grip, o.gripMat or M.Rubber)
		sleeve:SetAttribute("IsGripSleeve", true) -- validation accepts exactly this one part inside the grip zone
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
	local mag, cyan, dark, steel = rgb(255, 60, 200), rgb(60, 235, 255), rgb(26, 24, 40), rgb(82, 84, 112)
	handle({ bar = dark, grip = rgb(14, 14, 22), collar = cyan, collarMat = M.Neon })
	for _, s in { 1, -1 } do -- energy tubes: glass sleeve with neon filament outside the grip
		cyl("TubeGlass", 0.3, 0.44, CFrame.new(s * 0.88, 0, 0), rgb(200, 240, 255), M.Glass, { Transparency = 0.55 })
		local f = cyl("TubeCore", 0.3, 0.2, CFrame.new(s * 0.88, 0, 0), mag, M.Neon)
		tag(f, "LPPulse", { Amp = 0.5, Speed = 6, Phase = s })
	end
	eachHead(function(b)
		-- layered hub: three diameters so the head has visible depth
		cyl("Hub", 0.74, 0.3, b, dark, M.Metal)
		cyl("HubDisc", 0.1, 0.62, b * CFrame.new(-0.3, 0, 0), steel, M.Metal)
		cyl("HubDisc", 0.1, 0.5, b * CFrame.new(0.3, 0, 0), steel, M.Metal)
		for _, x in { -0.24, 0.24 } do
			-- dark hexagonal carrier behind each neon ring: structure stays readable when the neon is dim
			ring("Carrier", b * CFrame.new(x, 0, 0), 0.64, 6, 0.2, 0.08, steel, M.Metal)
			-- running light: one bright lobe travels round the ring, opposite phase on the two rings
			ring("RingOuter", b * CFrame.new(x, 0, 0), 0.78, 12, 0.13, 0.13, mag, M.Neon, nil, function(p, i)
				tag(p, "LPPulse", { Amp = 0.6, Speed = 5, Phase = -i * 2 * pi / 12 + (x > 0 and pi or 0), Sharp = 4, Invert = true })
			end)
		end
		ring("RingInner", b, 0.46, 8, 0.1, 0.09, cyan, M.Neon, nil, function(p, i)
			tag(p, "LPPulse", { Amp = 0.6, Speed = 7, Phase = i * 2 * pi / 8, Sharp = 3, Invert = true })
		end)
		ring("RingFront", b * CFrame.new(0.42, 0, 0), 0.26, 6, 0.08, 0.07, cyan, M.Neon)
		for k = 0, 5 do -- spokes alternate between the two ring planes
			local x = (k % 2 == 0) and -0.24 or 0.24
			P("Spoke", "Block", V3(0.07, 0.5, 0.07), b * Angles(k * pi / 3, 0, 0) * CFrame.new(x, 0.4, 0), dark, M.Metal)
		end
		for k = 0, 3 do -- cross links with a node on the outer face
			local c = b * Angles(pi / 4 + k * pi / 2, 0, 0) * CFrame.new(0, 0.78, 0)
			cyl("Link", 0.62, 0.09, c, dark, M.Metal)
			ball("Node", 0.2, c * CFrame.new(0.31, 0, 0), steel, M.Metal)
		end
		cyl("Emitter", 0.28, 0.16, b * CFrame.new(0.48, 0, 0), cyan, M.Neon)
		cyl("EmitterGlass", 0.3, 0.3, b * CFrame.new(0.48, 0, 0), rgb(200, 240, 255), M.Glass, { Transparency = 0.6 })
		light(P("LightAnchor", "Block", V3(0.1, 0.1, 0.1), b, dark, M.Metal, { Transparency = 1 }), mag, 8, 1.0)
	end)
end

---------------------------------------------------------------- tier 5
-- one quartz point: hexagonal body with a stepped hexagonal tip, growing along local +X of cf
local function quartz(name, cf, len, d, colors, props, caps)
	local body = len * 0.58
	hex(name, cf * CFrame.new(body / 2, 0, 0), body, d, colors[1], M.Glass, props)
	local capLen = (len - body) / caps
	for i = 1, caps do
		hex(name, cf * CFrame.new(body + (i - 0.5) * capLen, 0, 0), capLen, d * (1 - i / (caps + 0.6)), colors[math.min(i + 1, #colors)], M.Glass, props)
	end
end

local function Crystal()
	local c1, c2, tip, silver = rgb(150, 228, 255), rgb(205, 180, 255), rgb(245, 252, 255), rgb(200, 206, 220)
	handle({ bar = silver, grip = rgb(230, 232, 245), gripMat = M.SmoothPlastic, collar = c2, collarMat = M.Glass, collarProps = { Transparency = 0.2 } })
	eachHead(function(b)
		-- rock matrix the crystals grow out of
		hex("Matrix", b * CFrame.new(-0.36, 0, 0), 0.24, 1.2, rgb(150, 156, 184), M.Slate)
		hex("MatrixRim", b * CFrame.new(-0.22, 0, 0), 0.1, 1.0, silver, M.Metal)
		-- layer 1: glowing core rod, visible through the main crystal
		local coreParts = hex("Core", b * CFrame.new(0.3, 0, 0), 1.1, 0.42, rgb(255, 225, 255), M.Neon)
		for _, p in coreParts do tag(p, "LPPulse", { Amp = 0.3, Speed = 2.5, Phase = 0 }) end
		-- layer 2: the main point, translucent
		quartz("Main", b * CFrame.new(-0.28, 0, 0), 1.5, 1.0, { c1, c1, c2, tip }, { Transparency = 0.32, Reflectance = 0.1 }, 3)
		-- glowing growth band where the main point leaves the matrix: the core shows even when the glass reads dark
		local band = hex("CoreBand", b * CFrame.new(-0.12, 0, 0), 0.07, 1.04, rgb(255, 225, 255), M.Neon)
		for _, p in band do tag(p, "LPPulse", { Amp = 0.3, Speed = 2.5, Phase = 0 }) end
		-- layer 3: satellite points, uneven on purpose so it reads as a grown cluster, not a spiked ball
		local sats = { { 20, 48, 1.0, 0.56 }, { 140, 58, 0.86, 0.5 }, { 255, 44, 1.08, 0.52 }, { 80, 72, 0.66, 0.42 } }
		for i, s in sats do
			local cf = b * CFrame.new(-0.22, 0, 0) * Angles(rad(s[1]), 0, 0) * Angles(0, 0, rad(s[2])) * CFrame.new(0.12, 0, 0)
			quartz("Satellite", cf, s[3], s[4], i % 2 == 0 and { c1, c2, tip } or { c2, c1, tip }, { Transparency = 0.12, Reflectance = 0.1 }, 2)
		end
		light(coreParts[1], rgb(210, 190, 255), 8, 1.2)
		emit(coreParts[1], "Sparkles", {
			Texture = TEX.spark, Rate = 6, Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(0.4, 1.2),
			SpreadAngle = Vector2.new(180, 180), Size = NS(0, 0, 0.3, 0.32, 1, 0), Color = ColorSequence.new(rgb(225, 240, 255)),
			LightEmission = 1, Transparency = NS(0, 0, 1, 1), RotSpeed = NumberRange.new(-90, 90),
		})
	end)
end

---------------------------------------------------------------- tier 6
-- one flame tongue: overlapping spheres that shrink and curl, with a hot inner core
local function tongue(cf, h, w, lean, seed)
	local outer = { rgb(255, 96, 18), rgb(255, 128, 24), rgb(255, 165, 36), rgb(255, 205, 70), rgb(255, 236, 140) }
	local n = 5
	for i = 0, n - 1 do
		local t = i / (n - 1)
		local at = cf * CFrame.new(lean * math.sin(t * pi * 0.9), h * t ^ 0.9, 0)
		local p = ball("Flame", w * (1 - 0.8 * t), at, outer[i + 1], M.Neon, { Transparency = 0.3, CastShadow = false })
		tag(p, "LPPulse", { Amp = 0.3, Speed = 9, Phase = seed + i * 1.3 })
		if i < 3 then
			ball("FlameCore", w * (1 - 0.8 * t) * 0.55, at * CFrame.new(0, 0.04, 0), rgb(255, 246, 190), M.Neon, { CastShadow = false })
		end
	end
end

local function Flame()
	local rock, magma = rgb(46, 38, 38), rgb(255, 110, 25)
	handle({ bar = rgb(40, 34, 34), barMat = M.Basalt, grip = rgb(20, 18, 18), collar = rgb(92, 44, 28) })
	for _, s in { 1, -1 } do
		local g = cyl("Ember", 0.05, 0.4, CFrame.new(s * 0.8, 0, 0), magma, M.Neon)
		tag(g, "LPPulse", { Amp = 0.5, Speed = 7, Phase = s })
	end
	eachHead(function(b, s)
		local core = ball("Magma", 1.1, b, magma, M.Neon)
		tag(core, "LPPulse", { Amp = 0.18, Speed = 6, Phase = 0 })
		for _, d in { { 35, 0 }, { 35, 120 }, { 35, 240 }, { 90, 60 }, { 90, 180 }, { 90, 300 }, { 145, 0 }, { 145, 120 }, { 145, 240 }, { 90, 0 }, { 90, 240 } } do
			local c = dirCF(b, d[1], d[2])
			if c.UpVector.Y < 0.45 then
				P("Shell", "Block", V3(0.5, 0.14, 0.5), c * CFrame.new(0, 0.54, 0) * Angles(0, rad(d[2] * 0.7), 0), rock, M.Basalt)
			end
		end
		tongue(b * CFrame.new(0, 0.38, 0), 1.2, 0.72, 0.24, s)
		tongue(b * CFrame.new(0.28, 0.32, 0) * Angles(0, 0, rad(-32)), 0.72, 0.44, -0.14, s + 2)
		tongue(b * CFrame.new(-0.26, 0.32, 0.12) * Angles(rad(20), 0, rad(28)), 0.64, 0.4, 0.14, s + 4)
		tongue(b * CFrame.new(0, 0.3, -0.26) * Angles(rad(-32), 0, 0), 0.5, 0.32, 0.1, s + 6)
		light(core, rgb(255, 140, 50), 11, 1.8, 0.7)
		emit(core, "Fire", {
			Texture = TEX.fire, Rate = 14, Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(1.6, 2.8),
			EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(16, 16), Size = NS(0, 0.8, 0.5, 0.5, 1, 0),
			Color = ColorSequence.new(rgb(255, 190, 70), rgb(255, 70, 20)), LightEmission = 0.9, Transparency = NS(0, 0.35, 1, 1),
			Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40), Acceleration = V3(0, 2.2, 0),
		})
		emit(core, "Embers", {
			Texture = TEX.spark, Rate = 5, Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(2, 3.5),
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

---------------------------------------------------------------- tiers and hold settings
-- hold = { scale, outward offset (studs, along the hand's local +X) } measured in the hold test
-- (Documentation/DUMBBELLS_V2.md section 8.4). Attributes for a future equip system; nothing reads them yet.
local TIERS = {
	{ "BasicIron", "Basic Iron", BasicIron, rgb(150, 152, 160), hold = { 1.0, 0 } },
	{ "HeavySteel", "Heavy Steel", HeavySteel, rgb(150, 170, 200), hold = { 1.0, 0 } },
	{ "PowerCore", "Power Core", PowerCore, rgb(255, 198, 40), hold = { 1.0, 0 } },
	{ "NeonEnergy", "Neon Energy", NeonEnergy, rgb(255, 60, 200), hold = { 1.0, 0 } },
	{ "Crystal", "Crystal", Crystal, rgb(170, 200, 255), hold = { 1.0, 0 } },
	{ "Flame", "Flame", Flame, rgb(255, 110, 25), hold = { 1.0, 0 } },
	{ "Frost", "Frost", Frost, rgb(170, 222, 255), hold = { 1.0, 0 } },
	{ "ToxicCore", "Toxic Core", ToxicCore, rgb(140, 255, 60), hold = { 1.0, 0 } },
	{ "Galaxy", "Galaxy", Galaxy, rgb(170, 130, 255), hold = { 1.0, 0.15 } },
	{ "Divine", "Divine", Divine, rgb(255, 205, 80), hold = { 1.0, 0 } },
}

---------------------------------------------------------------- test hook
-- Safe tests (Documentation/DUMBBELLS_V2.md sections 9.2 and 10). Set in the command bar before running:
--   shared.LP_BUILDER_TEST = "snapshot_selftest"          checks snapshot() on clones; builds nothing
--   shared.LP_BUILDER_TEST = "validation"                 one model is reported as failing
--   shared.LP_BUILDER_TEST = "defects"                    one model gets a real defect per validation rule
--   shared.LP_BUILDER_TEST = "build_error"                error() inside a tier function
--   shared.LP_BUILDER_TEST = "swap_error_after_folder"    error() after the new Dumbbells_v2 is installed ("swap_error" = same)
--   shared.LP_BUILDER_TEST = "swap_error_after_showcase"  error() after the new Showcase_v2 is installed
--   shared.LP_BUILDER_TEST = "verify_fail"                a model is removed from the installed folder; verification must fail
--   shared.LP_BUILDER_TEST = "rollback_fail"              swap error, then the name restore is made to fail
--   shared.LP_BUILDER_TEST = "backup_collision"           first backup suffix is forced to QCTEST00 (create that container first);
--                                                         this mode ends in APPLIED if everything else is healthy
--   shared.LP_BUILDER_TEST = "backup_exhaustion"          all eight suffixes are forced to QCEXH01..QCEXH08 (create those eight
--                                                         containers first); the normal collision check then finds no free name
-- The flag is read once and cleared, so a forgotten flag cannot affect the next run.
local TEST: string? = shared.LP_BUILDER_TEST
shared.LP_BUILDER_TEST = nil

---------------------------------------------------------------- shared config
local HttpService = game:GetService("HttpService")
local report = {}
local function finish(result: string)
	table.insert(report, 1, "RESULT: " .. result)
	if TEST then table.insert(report, 2, "TEST MODE: " .. TEST) end
	return table.concat(report, "\n")
end

local cfgModule = ReplicatedStorage:FindFirstChild("Config") and ReplicatedStorage.Config:FindFirstChild("AssetValidationConfig")
if not cfgModule then
	return finish("BUILD FAILED - ReplicatedStorage.Config.AssetValidationConfig is missing. Run tools/sync first. Nothing was built or changed.")
end
local okCfg, CFG = pcall(require, cfgModule:Clone()) -- clone: always the current source, never a cached copy
if not okCfg or type(CFG) ~= "table" or not CFG.Families or not CFG.Families.Dumbbell then
	return finish("BUILD FAILED - AssetValidationConfig could not be loaded: " .. tostring(CFG) .. ". Nothing was built or changed.")
end
local SHARED, LIMITS = CFG.Shared, CFG.Families.Dumbbell

---------------------------------------------------------------- validation
local function validate(model: Model, tier: number)
	local fails = {}
	local function check(ok, msg) if not ok then table.insert(fails, msg) end end

	local h = model.PrimaryPart
	check(h ~= nil and h.Name == LIMITS.RootName, "PrimaryPart is not " .. LIMITS.RootName)
	if not h then
		return false, string.format("FAIL %2d %-11s\n       - no PrimaryPart", tier, model.Name)
	end

	-- grip attachment: exists, at the handle centre, not rotated
	local grip = h:FindFirstChild(LIMITS.RootAttachment)
	check(grip ~= nil and grip:IsA("Attachment"), LIMITS.RootAttachment .. " attachment missing")
	if grip and grip:IsA("Attachment") then
		check(grip.Position.Magnitude < 0.001, "Grip is not at the handle centre")
		check(grip.CFrame.Rotation:FuzzyEq(CFrame.identity, 0.001), "Grip is rotated")
	end

	local parts, emitters, lights, rate = 0, 0, 0, 0
	local anchored, collide, inGrip, sleeves, badSleeve = 0, 0, 0, 0, 0
	local badLight, offEmitter, badJoint, disabledJoint = 0, 0, 0, 0
	local allParts, neighbours = {}, {}
	local unsupported, allowedJoint = {}, {}
	for _, class in LIMITS.AllowedJointClasses do allowedJoint[class] = true end
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
			table.insert(allParts, d)
			neighbours[d] = neighbours[d] or {}
			if d.Anchored then anchored += 1 end
			if d.CanCollide or d.CanQuery or d.CanTouch or not d.Massless then collide += 1 end
			if d ~= h then
				local rel = h.CFrame:ToObjectSpace(d.CFrame)
				local r = rel.Rotation
				local halfX = (math.abs(r.RightVector.X) * d.Size.X + math.abs(r.UpVector.X) * d.Size.Y + math.abs(r.LookVector.X) * d.Size.Z) / 2
				local entersGrip = math.abs(rel.Position.X) - halfX < LIMITS.GripHalfLength
				if d:GetAttribute("IsGripSleeve") == true then
					-- the one allowed sleeve: a cylinder on the handle axis, thin enough to hold
					sleeves += 1
					local coaxial = rel.Position.Magnitude < 0.001 and math.abs(r.RightVector.X) > 0.999
					if not (d:IsA("Part") and d.Shape == Enum.PartType.Cylinder and coaxial and d.Size.Y <= LIMITS.MaxSleeveDiameter) then badSleeve += 1 end
				elseif entersGrip then
					inGrip += 1
				end
			end
		elseif d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("WeldConstraint") or d:IsA("NoCollisionConstraint") then
			-- explicit allowlist (exact class, no subclasses). Anything else is a FAIL and never counts as a connection.
			if not allowedJoint[d.ClassName] then
				unsupported[d.ClassName] = (unsupported[d.ClassName] or 0) + 1
			else
				local a, b = d.Part0, d.Part1
				if not (a and b and a:IsA("BasePart") and b:IsA("BasePart") and a ~= b and a:IsDescendantOf(model) and b:IsDescendantOf(model)) then
					badJoint += 1
				elseif not d.Enabled then
					disabledJoint += 1
				else
					neighbours[a] = neighbours[a] or {}
					neighbours[b] = neighbours[b] or {}
					table.insert(neighbours[a], b)
					table.insert(neighbours[b], a)
				end
			end
		elseif d:IsA("ParticleEmitter") then
			emitters += 1
			rate += d.Rate
			if SHARED.RequireEmittersEnabled and (not d.Enabled or d.Rate <= 0) then offEmitter += 1 end
		elseif d:IsA("Light") then
			lights += 1
			if d.ClassName ~= SHARED.AllowedLightClass or d.Shadows ~= SHARED.AllowLightShadows
				or d.Brightness > SHARED.MaxLightBrightness + 1e-4 or (d:IsA("PointLight") and d.Range > SHARED.MaxLightRange + 1e-4) then
				badLight += 1
			end
		end
	end

	-- one weld graph rooted at the handle: flood fill from the handle over enabled, in-model joints
	local seen, queue, reached = { [h] = true }, { h }, 1
	while #queue > 0 do
		local p = table.remove(queue)
		for _, q in neighbours[p] or {} do
			if not seen[q] then
				seen[q] = true
				reached += 1
				table.insert(queue, q)
			end
		end
	end
	local unreachable = parts - reached

	local unsupportedList = {}
	for class, n in unsupported do table.insert(unsupportedList, class .. " x" .. n) end
	table.sort(unsupportedList)
	local size = model:GetExtentsSize()
	local holdScale, holdOffset = model:GetAttribute("HoldScale"), model:GetAttribute("HoldOffset")
	check(unreachable == 0, unreachable .. " part(s) not connected to the handle through enabled welds")
	check(badJoint == 0, badJoint .. " joint(s) with a missing or outside part")
	check(disabledJoint == 0, disabledJoint .. " disabled joint(s)")
	check(#unsupportedList == 0, "unsupported joint/constraint class(es): " .. table.concat(unsupportedList, ", ") .. " (allowed: " .. table.concat(LIMITS.AllowedJointClasses, ", ") .. ")")
	check(anchored == 0 or SHARED.AllowAnchoredParts, anchored .. " anchored part(s) in the asset")
	check(collide == 0 or SHARED.AllowCollision, collide .. " part(s) with collision/query/touch on or not massless")
	check(parts >= LIMITS.MinParts and parts <= LIMITS.MaxParts, "part count " .. parts .. " outside " .. LIMITS.MinParts .. "-" .. LIMITS.MaxParts)
	check(size.X >= LIMITS.MinLength and size.X <= LIMITS.MaxLength, string.format("length %.2f outside %.1f-%.1f", size.X, LIMITS.MinLength, LIMITS.MaxLength))
	check(size.Y <= LIMITS.MaxAcross and size.Z <= LIMITS.MaxAcross, string.format("height/depth %.2f x %.2f over %.1f", size.Y, size.Z, LIMITS.MaxAcross))
	check(emitters <= LIMITS.MaxEmitters, emitters .. " emitters over " .. LIMITS.MaxEmitters)
	check(rate <= LIMITS.MaxEmitterRate, "emitter rate " .. rate .. " over " .. LIMITS.MaxEmitterRate)
	check(offEmitter == 0, offEmitter .. " emitter(s) disabled or with rate 0")
	check(lights <= LIMITS.MaxLights, lights .. " lights over " .. LIMITS.MaxLights)
	check(badLight == 0, badLight .. " light(s) of the wrong class, with shadows, or over range/brightness limits")
	check(inGrip == 0, inGrip .. " part(s) inside the grip zone")
	check(sleeves <= 1 and badSleeve == 0, sleeves .. " grip sleeve(s), " .. badSleeve .. " not a thin coaxial cylinder")
	check(model:GetAttribute("Tier") == tier and model:GetAttribute("Version") == 2, "Tier/Version attribute wrong")
	check(type(model:GetAttribute("TierId")) == "string" and type(model:GetAttribute("DisplayName")) == "string", "TierId/DisplayName attribute missing")
	check(type(holdScale) == "number" and holdScale >= SHARED.HoldScaleMin and holdScale <= SHARED.HoldScaleMax,
		"HoldScale " .. tostring(holdScale) .. " not a number in " .. SHARED.HoldScaleMin .. "-" .. SHARED.HoldScaleMax)
	check(type(holdOffset) == "number" and math.abs(holdOffset) <= SHARED.HoldOffsetMaxAbs, "HoldOffset " .. tostring(holdOffset) .. " not a number within +-" .. SHARED.HoldOffsetMaxAbs)
	if TEST == "validation" and tier == 3 then check(false, "forced failure (test hook)") end

	local line = string.format("%-4s %2d %-11s parts=%3d graph=%d/%d joints(bad/off)=%d/%d grip=%s sleeve=%d anchored=%d collide=%d emit=%d(%2d/s,off %d) lights=%d(bad %d) size=%.1fx%.1fx%.1f hold=%.2f/%.2f",
		#fails == 0 and "PASS" or "FAIL", tier, model.Name, parts, reached, parts, badJoint, disabledJoint, tostring(inGrip == 0), sleeves, anchored, collide,
		emitters, rate, offEmitter, lights, badLight, size.X, size.Y, size.Z, tonumber(holdScale) or -1, tonumber(holdOffset) or -1)
	for _, f in fails do line ..= "\n       - " .. f end
	return #fails == 0, line
end

-- Canonical snapshot of a container that must not change.
-- One text line per instance (the root included): path from the root, class, then every property listed
-- below for its class, attributes and tags. Lines are sorted, so the result does not depend on child order.
-- Two snapshots are compared as whole strings - no hash stands in for the data.
-- Detected: property change, added / deleted instance, rename, reparent (the path changes).
-- NOT covered (limitation, by design): properties not listed below (for example SurfaceGui layout, Script
-- source, mesh geometry behind a MeshId, SurfaceAppearance maps); numbers are compared to 4 decimals.
-- A listed property that cannot be read is written as "!unreadable", never skipped silently.
local function snapNum(x: number): string
	local s = string.format("%.4f", x)
	return if s == "-0.0000" then "0.0000" else s
end
local function snapValue(v: any): string
	local t = typeof(v)
	if t == "number" then
		return snapNum(v)
	elseif t == "Vector3" then
		return snapNum(v.X) .. "," .. snapNum(v.Y) .. "," .. snapNum(v.Z)
	elseif t == "CFrame" then
		local c = { v:GetComponents() }
		for i, n in c do c[i] = snapNum(n) end
		return table.concat(c, ",")
	elseif t == "Color3" then
		return "#" .. v:ToHex()
	else
		return t .. ":" .. tostring(v) -- string, boolean, EnumItem, nil, other value types
	end
end

local SNAP_PROPS = { -- class (IsA) -> properties
	{ "BasePart", { "CFrame", "Size", "Color", "Material", "Transparency", "Reflectance", "Anchored", "CanCollide", "CanTouch", "CanQuery", "Massless" } },
	{ "Part", { "Shape" } },
	{ "MeshPart", { "MeshId", "TextureID" } },
	{ "Attachment", { "CFrame" } },
	{ "JointInstance", { "Part0", "Part1", "C0", "C1", "Enabled" } }, -- Weld, Motor6D, Motor, ...
	{ "WeldConstraint", { "Part0", "Part1", "Enabled" } },
	{ "NoCollisionConstraint", { "Part0", "Part1", "Enabled" } },
	{ "Constraint", { "Attachment0", "Attachment1", "Enabled" } }, -- RigidConstraint, Rope, Hinge, ...
	{ "Model", { "PrimaryPart" } },
	{ "Light", { "Brightness", "Color", "Enabled", "Shadows" } },
	{ "PointLight", { "Range" } },
	{ "SpotLight", { "Range", "Angle" } },
	{ "ParticleEmitter", { "Rate", "Enabled", "Texture" } },
	{ "ValueBase", { "Value" } },
	{ "Decal", { "Texture", "Transparency" } },
	{ "SpecialMesh", { "MeshId", "TextureId", "Scale" } },
	{ "SurfaceGui", { "Face", "Enabled" } },
	{ "TextLabel", { "Text" } },
}

local function snapshot(root: Instance?): string
	if not root then return "missing" end
	local paths = { [root] = "." }
	local order = { root }
	local function walk(inst: Instance)
		for _, c in inst:GetChildren() do
			paths[c] = paths[inst] .. "/" .. c.Name
			table.insert(order, c)
			walk(c)
		end
	end
	walk(root)
	local function ref(v: any): string
		if v == nil then return "nil" end
		return paths[v] or ("EXTERNAL:" .. v:GetFullName())
	end
	local lines = table.create(#order)
	for i, inst in order do
		local out = { paths[inst], "<" .. inst.ClassName .. ">" }
		for _, entry in SNAP_PROPS do
			if inst:IsA(entry[1]) then
				for _, prop in entry[2] do
					local ok, v = pcall(function() return (inst :: any)[prop] end)
					local text = if not ok then "!unreadable" elseif typeof(v) == "Instance" or v == nil then ref(v) else snapValue(v)
					table.insert(out, prop .. "=" .. text)
				end
			end
		end
		local attrs = {}
		for k, v in inst:GetAttributes() do table.insert(attrs, k .. "=" .. snapValue(v)) end
		table.sort(attrs)
		if #attrs > 0 then table.insert(out, "@{" .. table.concat(attrs, ";") .. "}") end
		local tags = CollectionService:GetTags(inst)
		table.sort(tags)
		if #tags > 0 then table.insert(out, "#{" .. table.concat(tags, ";") .. "}") end
		lines[i] = table.concat(out, " ")
	end
	table.sort(lines)
	return table.concat(lines, "\n")
end

-- short label for reports only; equality is always decided on the full snapshot text
local function snapInfo(s: string): string
	if s == "missing" then return "missing" end
	local n, sum = 1, 0
	for i = 1, #s do
		local b = string.byte(s, i)
		if b == 10 then n += 1 end
		sum = (sum * 33 + b) % 4294967296
	end
	return string.format("%d entries/%d chars/%08x", n, #s, sum)
end

-- first lines that differ between two snapshots (for a FAIL report)
local function snapDiff(a: string, b: string, limit: number): string
	local inA, out = {}, {}
	for _, l in string.split(a, "\n") do inA[l] = (inA[l] or 0) + 1 end
	for _, l in string.split(b, "\n") do
		if inA[l] and inA[l] > 0 then inA[l] -= 1 elseif #out < limit then table.insert(out, "+ " .. l:sub(1, 160)) end
	end
	for l, n in inA do
		if n > 0 and #out < limit * 2 then table.insert(out, "- " .. l:sub(1, 160)) end
	end
	return table.concat(out, "\n         ")
end

---------------------------------------------------------------- transactional build
-- 1 build everything into containers that are NOT in the DataModel
-- 2 validate every model, the showcase, and that v1 is unchanged
-- 3 only if all pass: move the previous v2 containers aside under unique names, install BOTH new
--   containers, verify the canonical references, and only then destroy the previous ones
-- 4 any failure: destroy the new containers, restore the previous names; the previous v2 stays
-- No yield happens between the first rename and the final verification.

local equipment = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Equipment")
if not equipment:FindFirstChild("Dumbbells_v1") then
	return finish("BUILD FAILED - Dumbbells_v1 backup is missing; refusing to run. Nothing was built or changed.")
end
local v1Before, showV1Before = snapshot(equipment.Dumbbells_v1), snapshot(workspace:FindFirstChild("Showcase"))

if TEST == "snapshot_selftest" then
	-- Works on off-tree CLONES of Dumbbells_v1 and Workspace.Showcase; the originals are only read.
	local results, passed, total = {}, 0, 0
	local function case(label: string, ok: boolean)
		total += 1
		if ok then passed += 1 end
		table.insert(results, (ok and "PASS " or "FAIL ") .. label)
	end
	-- synthetic fixture (never parented to the DataModel) so the joint and attachment properties are exercised too
	local fixture = Instance.new("Folder")
	fixture.Name = "SnapshotFixture"
	do
		local m = Instance.new("Model"); m.Name = "A"; m.Parent = fixture
		local m2 = Instance.new("Model"); m2.Name = "B"; m2.Parent = fixture
		local p0 = Instance.new("Part"); p0.Name = "Root"; p0.Parent = m; m.PrimaryPart = p0
		local p1 = Instance.new("Part"); p1.Name = "Hub"; p1.CFrame = CFrame.new(1, 0, 0); p1.Parent = m
		local p2 = Instance.new("Part"); p2.Name = "Tip"; p2.CFrame = CFrame.new(2, 0, 0); p2.Parent = m2
		local a = Instance.new("Attachment"); a.Name = "Grip"; a.Parent = p0
		local w = Instance.new("Weld"); w.Name = "SpinWeld"; w.Part0, w.Part1 = p0, p1; w.C0 = CFrame.new(1, 0, 0); w.Parent = p1
		local wc = Instance.new("WeldConstraint"); wc.Part0, wc.Part1 = p1, p2; wc.Parent = p2
		local m6 = Instance.new("Motor6D"); m6.Name = "Joint"; m6.Part0, m6.Part1 = p0, p2; m6.Parent = p0
		local rc = Instance.new("RigidConstraint"); rc.Attachment0 = a; rc.Parent = p0
		m:SetAttribute("Tier", 1)
	end
	for _, source in { equipment.Dumbbells_v1, workspace:FindFirstChild("Showcase"), fixture } do
		if not source then continue end
		local name = source.Name
		local base = snapshot(source)
		case(name .. ": same instance twice -> identical", snapshot(source) == base)
		case(name .. ": fresh clone -> identical", snapshot(source:Clone()) == base)
		local function mutated(label: string, f: (Instance) -> boolean?)
			local c = source:Clone()
			local applicable = f(c)
			if applicable == false then
				table.insert(results, "SKIP " .. name .. ": " .. label .. " (no suitable instance in this container)")
			else
				case(name .. ": " .. label .. " -> detected", snapshot(c) ~= base)
			end
			c:Destroy()
		end
		local function firstPart(c: Instance): BasePart? return c:FindFirstChildWhichIsA("BasePart", true) end
		mutated("Color changed", function(c) local p = firstPart(c); if not p then return false end; p.Color = Color3.new(1 - p.Color.R, p.Color.G, p.Color.B); return true end)
		mutated("Material changed", function(c) local p = firstPart(c); if not p then return false end; p.Material = if p.Material == Enum.Material.Neon then Enum.Material.Plastic else Enum.Material.Neon; return true end)
		mutated("Transparency +0.01", function(c) local p = firstPart(c); if not p then return false end; p.Transparency += 0.01; return true end)
		mutated("Reflectance +0.01", function(c) local p = firstPart(c); if not p then return false end; p.Reflectance += 0.01; return true end)
		mutated("CFrame moved 0.001 stud", function(c) local p = firstPart(c); if not p then return false end; p.CFrame += Vector3.new(0.001, 0, 0); return true end)
		mutated("CFrame rotated 0.1 degree", function(c) local p = firstPart(c); if not p then return false end; p.CFrame *= CFrame.Angles(0, math.rad(0.1), 0); return true end)
		mutated("Size changed", function(c) local p = firstPart(c); if not p then return false end; p.Size += Vector3.new(0.01, 0, 0); return true end)
		mutated("Anchored flipped", function(c) local p = firstPart(c); if not p then return false end; p.Anchored = not p.Anchored; return true end)
		mutated("CanCollide flipped", function(c) local p = firstPart(c); if not p then return false end; p.CanCollide = not p.CanCollide; return true end)
		mutated("CanTouch flipped", function(c) local p = firstPart(c); if not p then return false end; p.CanTouch = not p.CanTouch; return true end)
		mutated("CanQuery flipped", function(c) local p = firstPart(c); if not p then return false end; p.CanQuery = not p.CanQuery; return true end)
		mutated("Massless flipped", function(c) local p = firstPart(c); if not p then return false end; p.Massless = not p.Massless; return true end)
		mutated("attribute added", function(c) c:GetChildren()[1]:SetAttribute("QC", 1); return true end)
		mutated("tag added", function(c) CollectionService:AddTag(c:GetChildren()[1], "QCTag"); return true end)
		mutated("instance added", function(c) Instance.new("Folder").Parent = c:GetChildren()[1]; return true end)
		mutated("instance deleted", function(c) local d = c:GetDescendants(); d[#d]:Destroy(); return true end)
		mutated("instance renamed", function(c) c:GetChildren()[1].Name ..= "_x"; return true end)
		mutated("instance reparented", function(c)
			local kids = c:GetChildren()
			if #kids < 2 then return false end
			kids[1].Parent = kids[2]
			return true
		end)
		mutated("Attachment moved", function(c) local a = c:FindFirstChildWhichIsA("Attachment", true); if not a then return false end; a.CFrame += Vector3.new(0, 0.01, 0); return true end)
		mutated("WeldConstraint disabled", function(c) local w = c:FindFirstChildWhichIsA("WeldConstraint", true); if not w then return false end; w.Enabled = false; return true end)
		mutated("Weld C0 changed", function(c) local w = c:FindFirstChildWhichIsA("Weld", true); if not w then return false end; w.C0 *= CFrame.new(0, 0.01, 0); return true end)
		mutated("Weld Part1 retargeted", function(c) local w = c:FindFirstChildWhichIsA("Weld", true); if not w then return false end; w.Part1 = w.Part0; return true end)
		mutated("Motor6D C1 changed", function(c) local w = c:FindFirstChildWhichIsA("Motor6D", true); if not w then return false end; w.C1 *= CFrame.new(0, 0.01, 0); return true end)
		mutated("RigidConstraint disabled", function(c) local w = c:FindFirstChildWhichIsA("RigidConstraint", true); if not w then return false end; w.Enabled = false; return true end)
		mutated("Model.PrimaryPart cleared", function(c) local m = c:FindFirstChildWhichIsA("Model", true); if not (m and m.PrimaryPart) then return false end; m.PrimaryPart = nil; return true end)
		mutated("attribute value changed", function(c) local m = c:FindFirstChild("A"); if not (m and m:GetAttribute("Tier")) then return false end; m:SetAttribute("Tier", 2); return true end)
		mutated("WeldConstraint added", function(c) local p = firstPart(c); if not p then return false end; local w = Instance.new("WeldConstraint"); w.Part0 = p; w.Parent = p; return true end)
		mutated("Motor6D added", function(c) local p = firstPart(c); if not p then return false end; local w = Instance.new("Motor6D"); w.Part0 = p; w.C0 = CFrame.new(1, 2, 3); w.Parent = p; return true end)
		mutated("RigidConstraint added", function(c) local p = firstPart(c); if not p then return false end; Instance.new("RigidConstraint").Parent = p; return true end)
		table.insert(results, "INFO " .. name .. ": " .. snapInfo(base))
	end
	-- the originals themselves must be exactly as they were
	case("originals unchanged by the self-test", snapshot(equipment.Dumbbells_v1) == v1Before and snapshot(workspace:FindFirstChild("Showcase")) == showV1Before)
	for _, r in results do table.insert(report, r) end
	return finish(string.format("SELFTEST %s - snapshot: %d/%d cases | nothing was built or changed", passed == total and "PASSED" or "FAILED", passed, total))
end

-- stale backups from an interrupted earlier run are reported, never destroyed
local stale = {}
for _, c in equipment:GetChildren() do
	if c.Name:find("^Dumbbells_v2__") then table.insert(stale, c:GetFullName()) end
end
for _, c in workspace:GetChildren() do
	if c.Name:find("^Showcase_v2__") then table.insert(stale, c:GetFullName()) end
end
local dupFolder, dupShow = 0, 0
for _, c in equipment:GetChildren() do if c.Name == "Dumbbells_v2" then dupFolder += 1 end end
for _, c in workspace:GetChildren() do if c.Name == "Showcase_v2" then dupShow += 1 end end
if dupFolder > 1 or dupShow > 1 then
	return finish(string.format("BUILD FAILED - %d containers named Dumbbells_v2 and %d named Showcase_v2 already exist; resolve by hand first. Nothing was built or changed.", dupFolder, dupShow))
end

local tempFolder = Instance.new("Folder")
tempFolder.Name = "Dumbbells_v2"
tempFolder:SetAttribute("Version", 2)
tempFolder:SetAttribute("Status", "PROTOTYPE")
local tempShow: Model? = nil
local allPass = true

local function buildModels()
	for tier, t in TIERS do
		current = Instance.new("Model")
		current.Name = t[1]
		weldTarget, hasJoint, attachTo = {}, {}, nil
		current.Parent = tempFolder -- tempFolder itself is outside the DataModel
		if TEST == "build_error" and tier == 7 then error("forced build error (test hook)") end
		t[3]()
		for _, d in current:GetDescendants() do
			if d:IsA("BasePart") and d ~= handlePart and not hasJoint[d] then
				local w = Instance.new("WeldConstraint")
				w.Part0 = weldTarget[d] or handlePart
				w.Part1 = d
				w.Parent = d
			end
		end
		current:SetAttribute("Tier", tier)
		current:SetAttribute("TierId", t[1])
		current:SetAttribute("DisplayName", t[2])
		current:SetAttribute("Version", 2)
		current:SetAttribute("HoldScale", t.hold[1])
		current:SetAttribute("HoldOffset", t.hold[2])
		if TEST == "defects" and tier == 3 then
			-- one defect per added check; every one must show up as a FAIL reason
			local firstWeld = current:FindFirstChildWhichIsA("WeldConstraint", true)
			firstWeld.Enabled = false
			local outside = Instance.new("WeldConstraint")
			outside.Part0 = handlePart
			outside.Part1 = Instance.new("Part")
			outside.Parent = handlePart
			P("GripSleeve", "Block", V3(0.5, 0.5, 0.5), CFrame.identity, rgb(255, 0, 0), M.Plastic) -- impostor: right name, no marker, no weld
			local spot = Instance.new("SpotLight")
			spot.Shadows = true
			spot.Parent = handlePart
			local e = current:FindFirstChildWhichIsA("ParticleEmitter", true)
			if e then e.Enabled = false end
			handlePart.Grip.Position = V3(0, 0.2, 0)
			current:SetAttribute("HoldScale", 9)
			current:SetAttribute("HoldOffset", "wide")
			-- joint rules: unsupported classes and a part with no connection at all
			local m6 = Instance.new("Motor6D")
			m6.Part0, m6.Part1 = handlePart, current:FindFirstChild("Collar")
			m6.Parent = handlePart
			local rigid = Instance.new("RigidConstraint")
			rigid.Parent = handlePart
			local rope = Instance.new("RopeConstraint")
			rope.Parent = handlePart
			local hinge = Instance.new("HingeConstraint")
			hinge.Parent = handlePart
			P("Orphan", "Block", V3(0.3, 0.3, 0.3), CFrame.new(1.3, 0, 0), rgb(255, 0, 0), M.Plastic) -- outside the grip zone, joined to nothing
			local onlyMotor = P("MotorOnly", "Block", V3(0.3, 0.3, 0.3), CFrame.new(-1.3, 0, 0), rgb(255, 0, 0), M.Plastic)
			local m6b = Instance.new("Motor6D") -- an unsupported joint must not count as a connection
			m6b.Part0, m6b.Part1 = handlePart, onlyMotor
			m6b.Parent = onlyMotor
		end
		local ok, line = validate(current, tier)
		if not ok then allPass = false end
		table.insert(report, line)
		task.wait()
	end
end

local O = V3(0, 300, 1100)
local SPACING, SCALE = 8, 1.4

local function buildShowcase()
	local show = Instance.new("Model")
	show.Name = "Showcase_v2"
	tempShow = show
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
	S("ViewPoint", V3(6, 0.2, 6), CFrame.new(O + V3(0, 0.6, -9)), rgb(52, 58, 107), M.SmoothPlastic)

	for tier, t in TIERS do
		local x = (5.5 - tier) * SPACING -- tier 1 on the viewer's left (viewer looks toward +Z)
		S("Pedestal", V3(1.4, 3.6, 3.6), CFrame.new(O + V3(x, 1.2, -2)) * Angles(0, 0, pi / 2), rgb(38, 43, 82), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
		S("PedestalGlow", V3(0.14, 3.8, 3.8), CFrame.new(O + V3(x, 1.7, -2)) * Angles(0, 0, pi / 2), t[4], M.Neon, { Shape = Enum.PartType.Cylinder })
		local plate = S("NamePlate", V3(6.4, 1.1, 0.25), CFrame.new(O + V3(x, 1.0, -4.3)), rgb(18, 20, 43), M.SmoothPlastic)
		label(plate, tier .. "  " .. string.upper(t[2]), t[4])

		local m = tempFolder[t[1]]:Clone()
		m:ScaleTo(SCALE)
		m.PrimaryPart.Anchored = true
		m:PivotTo(CFrame.new(O + V3(x, 5.6, -2)))
		tag(m, "LPDisplay", { SpinSpeed = 0.45, FloatAmp = 0.25, FloatPeriod = 3.2, Phase = tier * 0.6 })
		m:SetAttribute("ShowcaseRole", "Display")
		m.Parent = show

		local g = tempFolder[t[1]]:Clone()
		g.Name = t[1] .. "_Silhouette"
		for _, d in g:GetDescendants() do
			for _, tg in CollectionService:GetTags(d) do CollectionService:RemoveTag(d, tg) end
			if d:IsA("ParticleEmitter") or d:IsA("Light") then
				d:Destroy()
			elseif d:IsA("BasePart") and d.Transparency < 1 then
				d.Color = rgb(30, 32, 46)
				d.Material = M.SmoothPlastic
				d.Transparency = 0
				d.Reflectance = 0
			end
		end
		g:ScaleTo(SCALE)
		g.PrimaryPart.Anchored = true
		g:PivotTo(CFrame.new(O + V3(x, 12.6, 13.5)))
		g:SetAttribute("ShowcaseRole", "Silhouette")
		g.Parent = show
		task.wait()
	end

	-- showcase validation
	local fails = {}
	local displays, silhouettes, seenTier = 0, 0, {}
	for _, c in show:GetChildren() do
		if c:IsA("Model") then
			local role, root = c:GetAttribute("ShowcaseRole"), c.PrimaryPart
			local tierAttr = c:GetAttribute("Tier")
			if not (root and root.Anchored) then table.insert(fails, c.Name .. ": root missing or not anchored") end
			if type(tierAttr) ~= "number" or type(c:GetAttribute("DisplayName")) ~= "string" then table.insert(fails, c.Name .. ": Tier/DisplayName attribute missing") end
			if role == "Display" then
				displays += 1
				seenTier[tierAttr] = (seenTier[tierAttr] or 0) + 1
				if not CollectionService:HasTag(c, "LPDisplay") then table.insert(fails, c.Name .. ": LPDisplay tag missing") end
				for _, a in { "SpinSpeed", "FloatAmp", "FloatPeriod", "Phase" } do
					if type(c:GetAttribute(a)) ~= "number" then table.insert(fails, c.Name .. ": attribute " .. a .. " missing") end
				end
			elseif role == "Silhouette" then
				silhouettes += 1
				local leftovers = 0
				if #CollectionService:GetTags(c) > 0 then leftovers += 1 end
				for _, d in c:GetDescendants() do
					if d:IsA("ParticleEmitter") or d:IsA("Light") or #CollectionService:GetTags(d) > 0 then leftovers += 1 end
				end
				if leftovers > 0 then table.insert(fails, c.Name .. ": " .. leftovers .. " emitter/light/tag left on a silhouette") end
			else
				table.insert(fails, c.Name .. ": unknown ShowcaseRole")
			end
		end
	end
	if displays ~= LIMITS.ExpectedCount or silhouettes ~= LIMITS.ExpectedCount then
		table.insert(fails, string.format("%d display and %d silhouette models, want %d each", displays, silhouettes, LIMITS.ExpectedCount))
	end
	for tier = 1, LIMITS.ExpectedCount do
		if seenTier[tier] ~= 1 then table.insert(fails, "tier " .. tier .. " appears " .. tostring(seenTier[tier] or 0) .. " times in the display row") end
	end
	if #fails == 0 then
		table.insert(report, string.format("PASS showcase: %d display + %d silhouette models, anchored roots, attributes and tags correct", displays, silhouettes))
	else
		allPass = false
		table.insert(report, "FAIL showcase:\n       - " .. table.concat(fails, "\n       - "))
	end
end

local okBuild, buildErr = pcall(function()
	buildModels()
	if #tempFolder:GetChildren() ~= LIMITS.ExpectedCount then
		allPass = false
		table.insert(report, "FAIL set: " .. #tempFolder:GetChildren() .. " models built, want " .. LIMITS.ExpectedCount)
	end
	if allPass then buildShowcase() end
end)

-- v1 must be untouched; a difference is a validation failure, not a remark
local v1After, showV1After = snapshot(equipment:FindFirstChild("Dumbbells_v1")), snapshot(workspace:FindFirstChild("Showcase"))
local v1Same = v1After == v1Before and showV1After == showV1Before
table.insert(report, string.format("%s untouched (full canonical snapshot compared): Dumbbells_v1 %s -> %s | Workspace.Showcase %s -> %s", v1Same and "PASS" or "FAIL",
	snapInfo(v1Before), snapInfo(v1After), snapInfo(showV1Before), snapInfo(showV1After)))
if not v1Same then
	allPass = false
	if v1After ~= v1Before then table.insert(report, "       Dumbbells_v1 differences:\n         " .. snapDiff(v1Before, v1After, 5)) end
	if showV1After ~= showV1Before then table.insert(report, "       Workspace.Showcase differences:\n         " .. snapDiff(showV1Before, showV1After, 5)) end
end
if #stale > 0 then
	table.insert(report, "WARNING stale backup container(s) found and left alone - inspect and remove by hand: " .. table.concat(stale, ", "))
end

local function previousState()
	return "previous Dumbbells_v2 in place: " .. tostring(equipment:FindFirstChild("Dumbbells_v2") ~= nil)
		.. " | previous Showcase_v2 in place: " .. tostring(workspace:FindFirstChild("Showcase_v2") ~= nil)
end
local function discardNew()
	tempFolder:Destroy()
	if tempShow then tempShow:Destroy() end
end

if not okBuild then
	discardNew()
	table.insert(report, previousState())
	return finish("BUILD FAILED - " .. tostring(buildErr) .. " | nothing was swapped")
elseif not allPass then
	discardNew()
	table.insert(report, previousState())
	return finish("VALIDATION FAILED - see FAIL lines | nothing was swapped")
end

---------------------------------------------------------------- swap (no yields from here to the verdict)
local newShow = assert(tempShow)
local oldFolder = equipment:FindFirstChild("Dumbbells_v2")
local oldShow = workspace:FindFirstChild("Showcase_v2")

-- backup names: unique suffix, and never a name that already exists (an existing container is left alone)
local uid: string? = nil
local collisions = {}
for attempt = 1, 8 do
	local candidate = HttpService:GenerateGUID(false):gsub("-", ""):sub(1, 8)
	if TEST == "backup_collision" and attempt == 1 then candidate = "QCTEST00" end
	if TEST == "backup_exhaustion" then candidate = "QCEXH0" .. attempt end
	if equipment:FindFirstChild("Dumbbells_v2__backup_" .. candidate) or workspace:FindFirstChild("Showcase_v2__backup_" .. candidate) then
		table.insert(collisions, candidate)
	else
		uid = candidate
		break
	end
end
if #collisions > 0 then
	table.insert(report, "backup name collision with existing container(s) for suffix " .. table.concat(collisions, ", ") .. " - existing container left alone, another suffix chosen")
end
if not uid then
	discardNew()
	table.insert(report, previousState())
	return finish("SWAP FAILED - no free backup name after 8 attempts | nothing was swapped, previous version untouched")
end
local backupFolderName, backupShowName = "Dumbbells_v2__backup_" .. uid, "Showcase_v2__backup_" .. uid

local stage = "rename previous"
local okSwap, swapErr = pcall(function()
	if oldFolder then oldFolder.Name = backupFolderName end
	if oldShow then oldShow.Name = backupShowName end
	stage = "install Dumbbells_v2"
	tempFolder.Parent = equipment
	if TEST == "swap_error" or TEST == "swap_error_after_folder" or TEST == "rollback_fail" then error("forced swap error after Dumbbells_v2 install (test hook)") end
	stage = "install Showcase_v2"
	newShow.Parent = workspace
	if TEST == "swap_error_after_showcase" then error("forced swap error after Showcase_v2 install (test hook)") end
	stage = "verify"
	if TEST == "verify_fail" then tempFolder:FindFirstChild(TIERS[10][1]):Destroy() end -- a real defect; the assertions below must catch it
	local nFolder, nShow = 0, 0
	for _, c in equipment:GetChildren() do if c.Name == "Dumbbells_v2" then nFolder += 1 end end
	for _, c in workspace:GetChildren() do if c.Name == "Showcase_v2" then nShow += 1 end end
	assert(equipment:FindFirstChild("Dumbbells_v2") == tempFolder and nFolder == 1, "canonical Dumbbells_v2 is not the new folder")
	assert(workspace:FindFirstChild("Showcase_v2") == newShow and nShow == 1, "canonical Showcase_v2 is not the new showcase")
	assert(#tempFolder:GetChildren() == LIMITS.ExpectedCount, "new folder holds " .. #tempFolder:GetChildren() .. " models, want " .. LIMITS.ExpectedCount)
	for _, t in TIERS do
		local m = tempFolder:FindFirstChild(t[1])
		assert(m and m:IsA("Model") and m.PrimaryPart ~= nil, t[1] .. " missing after install")
	end
	assert(snapshot(equipment:FindFirstChild("Dumbbells_v1")) == v1Before, "Dumbbells_v1 changed during swap")
	assert(snapshot(workspace:FindFirstChild("Showcase")) == showV1Before, "Workspace.Showcase changed during swap")
end)

if okSwap then
	-- the replacement is installed and verified; only now are the previous containers removed
	if oldFolder then oldFolder:Destroy() end
	if oldShow then oldShow:Destroy() end
	table.insert(report, "verified: canonical Dumbbells_v2 and Showcase_v2 are the new containers; previous ones removed after verification")
	return finish("APPLIED - Dumbbells_v2 and Showcase_v2 replaced")
end

-- rollback: every step runs even if an earlier one failed. The previous containers are never destroyed here.
local problems = {}
local function step(label: string, f: () -> ())
	local ok, e = pcall(f)
	if not ok then table.insert(problems, label .. ": " .. tostring(e)) end
end
step("remove new Dumbbells_v2", function() tempFolder:Destroy() end)
step("remove new Showcase_v2", function() newShow:Destroy() end)
step("restore previous Dumbbells_v2 name", function()
	if TEST == "rollback_fail" then error("forced rollback failure (test hook)") end
	if oldFolder then oldFolder.Name = "Dumbbells_v2" end
end)
step("restore previous Showcase_v2 name", function()
	if TEST == "rollback_fail" then error("forced rollback failure (test hook)") end
	if oldShow then oldShow.Name = "Showcase_v2" end
end)
step("verify restored references", function()
	assert(equipment:FindFirstChild("Dumbbells_v2") == oldFolder, "canonical Dumbbells_v2 is not the previous folder")
	assert(workspace:FindFirstChild("Showcase_v2") == oldShow, "canonical Showcase_v2 is not the previous showcase")
end)
table.insert(report, "swap failed at stage '" .. stage .. "': " .. tostring(swapErr))
if #problems == 0 then
	table.insert(report, "rollback verified: " .. previousState())
	return finish("SWAP FAILED / ROLLED BACK")
end
table.insert(report, "ROLLBACK INCOMPLETE:\n       - " .. table.concat(problems, "\n       - "))
table.insert(report, "previous version was NOT destroyed. Manual recovery:")
if oldFolder and oldFolder.Parent and oldFolder.Name ~= "Dumbbells_v2" then
	table.insert(report, "       rename " .. oldFolder:GetFullName() .. " to Dumbbells_v2")
end
if oldShow and oldShow.Parent and oldShow.Name ~= "Showcase_v2" then
	table.insert(report, "       rename " .. oldShow:GetFullName() .. " to Showcase_v2")
end
return finish("SWAP FAILED / ROLLED BACK (INCOMPLETE - manual check needed)")
