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
-- (Documentation/DUMBBELLS_V2.md section 8). These are attributes for a future equip system; nothing reads them yet.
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

local LIMITS = {
	minParts = 20, maxParts = 150, -- DESIGN_STANDARD.md section 2.8
	minLen = 3.0, maxLen = 6.2, maxAcross = 2.7,
	maxEmitters = 4, maxRate = 40, maxLights = 2,
	gripHalf = 0.55, -- nothing but the handle and its sleeve may enter |x| < gripHalf
}

---------------------------------------------------------------- validation
local function validate(model: Model, tier: number)
	local fails = {}
	local function check(ok, msg) if not ok then table.insert(fails, msg) end end

	local h = model.PrimaryPart
	check(h ~= nil and h.Name == "Handle", "PrimaryPart is not Handle")
	check(h ~= nil and h:FindFirstChild("Grip") ~= nil and h.Grip:IsA("Attachment"), "Grip attachment missing")

	local parts, emitters, lights, rate = 0, 0, 0, 0
	local unwelded, anchored, collide, badLight, inGrip = 0, 0, 0, 0, 0
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
			if d.Anchored then anchored += 1 end
			if d.CanCollide or d.CanQuery or d.CanTouch or not d.Massless then collide += 1 end
			if d ~= h then
				local joined = false
				for _, j in d:GetChildren() do
					if (j:IsA("WeldConstraint") or j:IsA("Weld")) and j.Part1 == d and j.Part0 ~= nil and j.Part0:IsDescendantOf(model) then joined = true end
				end
				if not joined then unwelded += 1 end
				if h and d.Name ~= "GripSleeve" then
					local rel = h.CFrame:ToObjectSpace(d.CFrame)
					local r = rel.Rotation
					local hx = (math.abs(r.RightVector.X) * d.Size.X + math.abs(r.UpVector.X) * d.Size.Y + math.abs(r.LookVector.X) * d.Size.Z) / 2
					if math.abs(rel.Position.X) - hx < LIMITS.gripHalf then inGrip += 1 end
				end
			end
		elseif d:IsA("ParticleEmitter") then
			emitters += 1
			rate += d.Rate
		elseif d:IsA("Light") then
			lights += 1
			if d:IsA("PointLight") and d.Shadows then badLight += 1 end
		end
	end
	local size = model:GetExtentsSize()
	check(unwelded == 0, unwelded .. " part(s) without a weld to the model")
	check(anchored == 0, anchored .. " anchored part(s) in the asset")
	check(collide == 0, collide .. " part(s) with collision/query/touch on or not massless")
	check(parts >= LIMITS.minParts and parts <= LIMITS.maxParts, "part count " .. parts .. " outside " .. LIMITS.minParts .. "-" .. LIMITS.maxParts)
	check(size.X >= LIMITS.minLen and size.X <= LIMITS.maxLen, string.format("length %.2f outside %.1f-%.1f", size.X, LIMITS.minLen, LIMITS.maxLen))
	check(size.Y <= LIMITS.maxAcross and size.Z <= LIMITS.maxAcross, string.format("height/depth %.2f x %.2f over %.1f", size.Y, size.Z, LIMITS.maxAcross))
	check(emitters <= LIMITS.maxEmitters, emitters .. " emitters over " .. LIMITS.maxEmitters)
	check(rate <= LIMITS.maxRate, "emitter rate " .. rate .. " over " .. LIMITS.maxRate)
	check(lights <= LIMITS.maxLights and badLight == 0, lights .. " lights (max " .. LIMITS.maxLights .. "), " .. badLight .. " with shadows")
	check(inGrip == 0, inGrip .. " part(s) inside the grip zone")
	check(model:GetAttribute("Tier") == tier and model:GetAttribute("Version") == 2, "Tier/Version attribute wrong")
	check(type(model:GetAttribute("HoldScale")) == "number", "HoldScale attribute missing")

	local line = string.format("%-4s %2d %-11s parts=%3d weld=ok:%s grip=%s anchored=%d collide=%d emit=%d(%2d/s) lights=%d size=%.1fx%.1fx%.1f hold=%.2f/%.2f",
		#fails == 0 and "PASS" or "FAIL", tier, model.Name, parts, tostring(unwelded == 0), tostring(inGrip == 0), anchored, collide,
		emitters, rate, lights, size.X, size.Y, size.Z, model:GetAttribute("HoldScale") or 0, model:GetAttribute("HoldOffset") or 0)
	for _, f in fails do line ..= "\n       - " .. f end
	return #fails == 0, line
end

---------------------------------------------------------------- transactional build
-- 1 build everything into containers that are NOT in the DataModel
-- 2 validate every model
-- 3 only if all pass: parent the new containers, then remove the previous v2 ones
-- 4 on any error or failed check: destroy the temporary containers; the previous v2 stays as it was
-- Dumbbells_v1 and Workspace.Showcase are never referenced except for the presence check below.

local equipment = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Equipment")
assert(equipment:FindFirstChild("Dumbbells_v1"), "Dumbbells_v1 backup is missing; stopping before doing anything")
local v1Before = #equipment.Dumbbells_v1:GetDescendants()
local showcaseV1Before = workspace:FindFirstChild("Showcase") and #workspace.Showcase:GetDescendants() or -1

local tempFolder = Instance.new("Folder")
tempFolder.Name = "Dumbbells_v2"
tempFolder:SetAttribute("Version", 2)
tempFolder:SetAttribute("Status", "PROTOTYPE")
local tempShow: Model? = nil
local report = {}
local allPass = true

local function buildModels()
	for tier, t in TIERS do
		current = Instance.new("Model")
		current.Name = t[1]
		weldTarget, hasJoint, attachTo = {}, {}, nil
		current.Parent = tempFolder -- tempFolder itself is outside the DataModel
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
		g.Parent = show
		task.wait()
	end

	local displays, silhouettes = 0, 0
	for _, c in show:GetChildren() do
		if c:IsA("Model") and c.PrimaryPart and c.PrimaryPart.Anchored then
			if CollectionService:HasTag(c, "LPDisplay") then displays += 1 else silhouettes += 1 end
		end
	end
	if displays ~= #TIERS or silhouettes ~= #TIERS then
		allPass = false
		table.insert(report, string.format("FAIL showcase: %d display, %d silhouette models (want %d each)", displays, silhouettes, #TIERS))
	else
		table.insert(report, string.format("PASS showcase: %d display + %d silhouette models, anchored roots", displays, silhouettes))
	end
end

local okBuild, err = pcall(function()
	buildModels()
	if allPass then buildShowcase() end
end)

local function discard(reason)
	tempFolder:Destroy()
	if tempShow then tempShow:Destroy() end
	table.insert(report, "RESULT: NOT APPLIED - " .. reason)
	table.insert(report, "previous Dumbbells_v2 kept: " .. tostring(equipment:FindFirstChild("Dumbbells_v2") ~= nil)
		.. " | previous Showcase_v2 kept: " .. tostring(workspace:FindFirstChild("Showcase_v2") ~= nil))
end

if not okBuild then
	discard("error while building: " .. tostring(err))
elseif not allPass then
	discard("validation failed (see FAIL lines)")
else
	-- swap: the new containers go in first, the previous ones are removed only afterwards
	local oldFolder = equipment:FindFirstChild("Dumbbells_v2")
	local oldShow = workspace:FindFirstChild("Showcase_v2")
	if oldFolder then oldFolder.Name = "Dumbbells_v2__previous" end
	if oldShow then oldShow.Name = "Showcase_v2__previous" end
	local okSwap, swapErr = pcall(function()
		tempFolder.Parent = equipment
		task.wait()
		assert(tempShow).Parent = workspace
	end)
	if okSwap then
		if oldFolder then oldFolder:Destroy() end
		if oldShow then oldShow:Destroy() end
		table.insert(report, "RESULT: APPLIED - Dumbbells_v2 and Showcase_v2 replaced")
	else
		tempFolder:Destroy()
		if tempShow then tempShow:Destroy() end
		if oldFolder then oldFolder.Name = "Dumbbells_v2" end
		if oldShow then oldShow.Name = "Showcase_v2" end
		table.insert(report, "RESULT: ROLLED BACK - swap failed: " .. tostring(swapErr))
	end
end

table.insert(report, string.format("untouched check: Dumbbells_v1 descendants %d -> %d | Workspace.Showcase descendants %d -> %d",
	v1Before, #equipment.Dumbbells_v1:GetDescendants(), showcaseV1Before, workspace:FindFirstChild("Showcase") and #workspace.Showcase:GetDescendants() or -1))
return table.concat(report, "\n")
