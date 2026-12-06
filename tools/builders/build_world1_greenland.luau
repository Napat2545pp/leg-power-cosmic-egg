--!nonstrict
-- build_world1_greenland.luau  -  World 1 "Greenland": structure, plaza landmark, paths, five service sites, Portal Rise.
-- Run in Studio (Edit mode) from the command bar / MCP. Deterministic: no random numbers, same output every run.
--
-- What it touches
--   creates / replaces  Workspace.World.Greenland            (only if the existing one carries GeneratedBy = this builder)
--   moves (never deletes) the old hub Workspace.World.MainSpawn into ServerStorage.Archive_OldHub, except trees that are
--                         clear of the new footprints, which stay where they are
--   moves               Workspace.SpawnLocation (fallback spawn) onto the plaza; the old CFrame is kept in an attribute
--   terrain             Grass -> LeafyGrass under paths, plaza, sites and farm pads, so grass blades do not bury flat parts
--   never touches       Workspace.Farms models, Showcase, Showcase_v2, ReplicatedStorage
-- Layout source: Documentation/MAP_VISUAL_DIRECTION.md (ring of five farms at 27/99/171/243/315 degrees stays as is).

local ServerStorage = game:GetService("ServerStorage")
local BUILDER = "build_world1_greenland"
local VERSION = 1
local G = 14 -- island ground level (measured)
local report = {}
local function say(s) table.insert(report, s) end

local World = workspace:FindFirstChild("World")
if not World then return "BUILD FAILED - Workspace.World is missing. Nothing changed." end
local previous = World:FindFirstChild("Greenland")
if previous and previous:GetAttribute("GeneratedBy") ~= BUILDER then
	return "BUILD FAILED - Workspace.World.Greenland exists and was not made by this builder. Nothing changed."
end

---------------------------------------------------------------- helpers
local rgb = Color3.fromRGB
local M = Enum.Material
local function dir(deg) return Vector3.new(math.cos(math.rad(deg)), 0, math.sin(math.rad(deg))) end
local function at(deg, r, y) local d = dir(deg) * r return Vector3.new(d.X, y or G, d.Z) end

local count = 0
local function part(parent, name, size, cf, color, material, opts)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or M.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.CastShadow = true
	if opts then
		if opts.shape then p.Shape = opts.shape end
		if opts.t then p.Transparency = opts.t end
		if opts.refl then p.Reflectance = opts.refl end
		if opts.nocol then p.CanCollide = false; p.CanQuery = false; p.CanTouch = false end
		if opts.noshadow then p.CastShadow = false end
		if opts.ellipsoid then
			local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = p
		end
	end
	p.Parent = parent
	count += 1
	return p
end
-- upright disc / drum: centre position, radius, height
local function disc(parent, name, pos, radius, height, color, material, opts)
	opts = opts or {}; opts.shape = Enum.PartType.Cylinder
	return part(parent, name, Vector3.new(height, radius * 2, radius * 2), CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)), color, material, opts)
end
local function ball(parent, name, pos, d, color, material, opts)
	opts = opts or {}; opts.shape = Enum.PartType.Ball
	return part(parent, name, Vector3.new(d, d, d), CFrame.new(pos), color, material, opts)
end
-- ring of straight segments in the XY plane of cf (normal = cf Z axis)
local function ring(parent, name, cf, radius, a0, a1, n, w, d, color, material, opts)
	local step = (a1 - a0) / n
	local chord = 2 * radius * math.sin(math.rad(step) / 2) * 1.12 + 0.05
	for i = 1, n do
		local a = math.rad(a0 + step * (i - 0.5))
		local o = opts and table.clone(opts) or nil
		part(parent, name, Vector3.new(w, chord, d), cf * CFrame.Angles(0, 0, a) * CFrame.new(radius, 0, 0), color, material, o)
	end
end
local function model(parent, name)
	local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m
end
local function label(adornee, title, sub, color, offsetY, width)
	local bb = Instance.new("BillboardGui")
	bb.Name = "FloatingLabel"
	bb.Adornee = adornee
	bb.Size = UDim2.fromScale(width or 20, 5)
	-- StudsOffsetWorldSpace follows the adornee's orientation (seen in Studio: labels on
	-- rotated cylinders went sideways), so convert the world-up offset into adornee space.
	bb.StudsOffsetWorldSpace = adornee.CFrame:VectorToObjectSpace(Vector3.new(0, offsetY, 0))
	bb.MaxDistance = 320
	bb.LightInfluence = 0
	bb.ResetOnSpawn = false
	local plate = Instance.new("Frame")
	plate.Size = UDim2.fromScale(1, sub and 0.62 or 1)
	plate.BackgroundColor3 = color
	plate.BorderSizePixel = 0
	plate.Parent = bb
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.35, 0); c.Parent = plate
	local st = Instance.new("UIStroke"); st.Thickness = 3; st.Color = rgb(255, 255, 255); st.Parent = plate
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(0.92, 0.8); t.Position = UDim2.fromScale(0.04, 0.1)
	t.BackgroundTransparency = 1; t.Text = title; t.TextScaled = true
	t.Font = Enum.Font.FredokaOne; t.TextColor3 = rgb(255, 255, 255)
	local ts = Instance.new("UIStroke"); ts.Thickness = 2; ts.Color = rgb(30, 30, 60); ts.Parent = t
	t.Parent = plate
	if sub then
		local s = Instance.new("TextLabel")
		s.Size = UDim2.fromScale(1, 0.32); s.Position = UDim2.fromScale(0, 0.68)
		s.BackgroundTransparency = 1; s.Text = sub; s.TextScaled = true
		s.Font = Enum.Font.GothamBold; s.TextColor3 = rgb(255, 255, 255)
		local ss = Instance.new("UIStroke"); ss.Thickness = 2; ss.Color = rgb(30, 30, 60); ss.Parent = s
		s.Parent = bb
	end
	bb.Parent = adornee
	return bb
end
local function light(p, color, range, brightness)
	local l = Instance.new("PointLight"); l.Color = color; l.Range = range; l.Brightness = brightness; l.Shadows = false; l.Parent = p
end

-- terrain: remove grass blades under a part (shape of the ground is not changed)
local degrassed = 0
local function degrass(p)
	local cf, s = p.CFrame, p.Size / 2
	local lo, hi = Vector3.new(math.huge, 0, math.huge), Vector3.new(-math.huge, 0, -math.huge)
	for _, sx in { -1, 1 } do for _, sz in { -1, 1 } do for _, sy in { -1, 1 } do
		local c = cf * Vector3.new(s.X * sx, s.Y * sy, s.Z * sz)
		lo = Vector3.new(math.min(lo.X, c.X), 0, math.min(lo.Z, c.Z)); hi = Vector3.new(math.max(hi.X, c.X), 0, math.max(hi.Z, c.Z))
	end end end
	local region = Region3.new(Vector3.new(lo.X - 2, G - 10, lo.Z - 2), Vector3.new(hi.X + 2, G + 6, hi.Z + 2)):ExpandToGrid(4)
	workspace.Terrain:ReplaceMaterial(region, 4, M.Grass, M.LeafyGrass)
	degrassed += 1
end

---------------------------------------------------------------- palette (Cosmic Candy)
local CREAM, CREAM_D = rgb(255, 240, 214), rgb(232, 208, 172)
local NAVY, GOLD, WHITE = rgb(42, 48, 112), rgb(255, 200, 70), rgb(250, 250, 255)
local PATH = rgb(246, 226, 190)

local root = Instance.new("Folder")
root.Name = "Greenland"
root:SetAttribute("GeneratedBy", BUILDER)
root:SetAttribute("BuildVersion", VERSION)

local FARM_ANGLES = { 27, 99, 171, 243, 315 }
local FARM_COLORS = { rgb(235, 80, 80), rgb(70, 140, 240), rgb(80, 200, 110), rgb(250, 205, 70), rgb(170, 110, 235) }
local SITES = { -- angle, radius (r 70-115 service ring; shrine shifted from 279 to 288 to keep the portal path clear)
	TrainingShop = { 63, 100 }, EggShop = { 351, 100 }, UpgradeWorkshop = { 207, 100 }, RebirthShrine = { 288, 96 }, PondDeck = { 135, 104 },
}
local PORTAL_ANGLE = 270
local footprints = {} -- { pos, radius } used to decide which old trees must move to the archive

local ok, err = pcall(function()
	---------------------------------------------------------------- plaza
	local plaza = model(root, "LaunchPlaza")
	local tiers = { { 62, 15.2, CREAM_D }, { 46, 16.4, CREAM }, { 30, 17.6, CREAM_D } }
	for i, t in tiers do
		local d = disc(plaza, "Tier" .. i, Vector3.new(0, (G - 1 + t[2]) / 2, 0), t[1], t[2] - (G - 1), t[3], M.Sandstone)
		if i == 1 then degrass(d) end
		disc(plaza, "TierTrim" .. i, Vector3.new(0, t[2] - 0.15, 0), t[1] + 0.6, 0.5, i == 2 and GOLD or NAVY, M.SmoothPlastic, { nocol = true })
		disc(plaza, "TierTop" .. i, Vector3.new(0, t[2] + 0.02, 0), t[1] - 0.6, 0.3, t[3], M.Sandstone, { nocol = true, noshadow = true })
	end
	plaza.PrimaryPart = plaza.Tier1
	-- star inlay on the top tier: eight rays
	for i = 0, 7 do
		part(plaza, "StarRay", Vector3.new(3, 0.12, 15), CFrame.new(0, 17.83, 0) * CFrame.Angles(0, math.rad(i * 45), 0) * CFrame.new(0, 0, -19), i % 2 == 0 and GOLD or rgb(120, 200, 255), M.Neon, { nocol = true, noshadow = true, t = 0.25 })
	end
	table.insert(footprints, { Vector3.new(0, 0, 0), 68 })

	-- centre landmark: giant cracked cosmic egg with orbit rings
	local egg = model(root, "CosmicEggLandmark")
	local base = disc(egg, "Pedestal", Vector3.new(0, 18.9, 0), 11, 2.6, NAVY, M.SmoothPlastic)
	egg.PrimaryPart = base
	disc(egg, "PedestalBand", Vector3.new(0, 20.1, 0), 11.6, 0.6, GOLD, M.SmoothPlastic, { nocol = true })
	disc(egg, "PedestalGlow", Vector3.new(0, 20.35, 0), 9.6, 0.3, rgb(120, 230, 255), M.Neon, { nocol = true, noshadow = true })
	local EY = 34.5 -- egg centre height
	part(egg, "Shell", Vector3.new(22, 30, 22), CFrame.new(0, EY, 0), rgb(255, 246, 236), M.SmoothPlastic, { ellipsoid = true, refl = 0.12, nocol = true })
	disc(egg, "ShellCollider", Vector3.new(0, EY - 2, 0), 8.5, 24, WHITE, M.SmoothPlastic, { t = 1, noshadow = true })
	part(egg, "InnerGlow", Vector3.new(19, 26.5, 19), CFrame.new(0, EY, 0), rgb(150, 235, 255), M.Neon, { ellipsoid = true, nocol = true, noshadow = true, t = 0.35 })
	-- pastel spots
	local spots = { { 20, 30, rgb(255, 170, 200) }, { 110, -15, rgb(150, 215, 255) }, { 200, 40, rgb(190, 160, 255) }, { 290, 5, rgb(255, 215, 120) }, { 155, 55, rgb(150, 240, 200) }, { 330, -35, rgb(255, 170, 200) } }
	for _, s in spots do
		local yaw, pitch = math.rad(s[1]), math.rad(s[2])
		local n = Vector3.new(math.cos(pitch) * math.cos(yaw), math.sin(pitch), math.cos(pitch) * math.sin(yaw))
		local pos = Vector3.new(n.X * 10.6, EY + n.Y * 14.4, n.Z * 10.6)
		part(egg, "Spot", Vector3.new(5.5, 5.5, 1.6), CFrame.lookAt(pos, pos + n), s[3], M.SmoothPlastic, { ellipsoid = true, nocol = true, noshadow = true, refl = 0.1 })
	end
	-- zigzag crack around the upper shell, lit from inside
	local CR, CYc = 10.2, EY + 5.5
	for i = 0, 23 do
		local a = math.rad(i * 15)
		local pos = Vector3.new(math.cos(a) * CR, CYc + (i % 2 == 0 and 0.9 or -0.9), math.sin(a) * CR)
		local out = Vector3.new(math.cos(a), 0.25, math.sin(a))
		part(egg, "Crack", Vector3.new(3.4, 0.9, 0.7), CFrame.lookAt(pos, pos + out) * CFrame.Angles(0, 0, math.rad(i % 2 == 0 and 32 or -32)), rgb(120, 245, 255), M.Neon, { nocol = true, noshadow = true })
	end
	light(part(egg, "CoreLight", Vector3.new(1, 1, 1), CFrame.new(0, EY, 0), WHITE, M.Neon, { nocol = true, t = 1, noshadow = true }), rgb(150, 235, 255), 46, 1.4)
	-- two orbit rings and six orbiting star beads
	ring(egg, "OrbitRingA", CFrame.new(0, EY, 0) * CFrame.Angles(math.rad(72), 0, math.rad(12)), 19, 0, 360, 40, 1.1, 1.1, GOLD, M.Neon, { nocol = true, noshadow = true })
	ring(egg, "OrbitRingB", CFrame.new(0, EY + 1, 0) * CFrame.Angles(math.rad(104), math.rad(40), 0), 23.5, 0, 360, 48, 0.8, 0.8, rgb(255, 150, 215), M.Neon, { nocol = true, noshadow = true })
	for i = 0, 5 do
		local a = math.rad(i * 60 + 15)
		ball(egg, "StarBead", Vector3.new(math.cos(a) * 21, EY + math.sin(a * 2) * 6, math.sin(a) * 21), 1.8 + (i % 3) * 0.5, i % 2 == 0 and rgb(255, 235, 150) or rgb(170, 220, 255), M.Neon, { nocol = true, noshadow = true })
	end
	label(base, "COSMIC EGG", "LAUNCH PLAZA", NAVY, 38, 26)

	-- plaza rim furniture: two leaderboard frames and the daily chest spot (visual only, no system behind them yet)
	local rim = model(root, "PlazaRim")
	local function board(name, deg, title, color)
		local o = CFrame.lookAt(at(deg, 54, 15.2), Vector3.new(0, 15.2, 0))
		local m = model(rim, name)
		for _, sx in { -1, 1 } do
			disc(m, "Post", (o * CFrame.new(sx * 5.4, 5, 0)).Position, 0.7, 10, NAVY, M.SmoothPlastic)
			ball(m, "PostCap", (o * CFrame.new(sx * 5.4, 10.4, 0)).Position, 2, GOLD, M.SmoothPlastic, { nocol = true })
		end
		local b = part(m, "Board", Vector3.new(10.4, 7.6, 0.8), o * CFrame.new(0, 6.2, 0), rgb(30, 34, 80), M.SmoothPlastic)
		part(m, "BoardFrame", Vector3.new(11.4, 8.6, 0.5), o * CFrame.new(0, 6.2, 0.2), color, M.SmoothPlastic, { nocol = true })
		m.PrimaryPart = b
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.CanvasSize = Vector2.new(520, 380); sg.LightInfluence = 0; sg.Parent = b
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 0.24); t.BackgroundColor3 = color; t.BorderSizePixel = 0; t.Text = title
		t.Font = Enum.Font.FredokaOne; t.TextScaled = true; t.TextColor3 = WHITE; t.Parent = sg
		local body = Instance.new("TextLabel"); body.Size = UDim2.fromScale(0.9, 0.6); body.Position = UDim2.fromScale(0.05, 0.32); body.BackgroundTransparency = 1
		body.Text = "No data yet"; body.Font = Enum.Font.GothamBold; body.TextScaled = true; body.TextColor3 = rgb(170, 180, 230); body.Parent = sg
	end
	board("LeaderboardLegPower", 45, "TOP LEG POWER", rgb(235, 90, 90))
	board("LeaderboardRebirths", 189, "TOP REBIRTHS", rgb(150, 110, 240))
	do -- daily chest
		local o = CFrame.lookAt(at(153, 53, 15.2), Vector3.new(0, 15.2, 0))
		local m = model(rim, "DailyChest")
		local b = part(m, "ChestBody", Vector3.new(6, 3.4, 4), o * CFrame.new(0, 1.9, 0), rgb(235, 120, 60), M.SmoothPlastic)
		part(m, "ChestLid", Vector3.new(4, 6.3, 4.3), o * CFrame.new(0, 3.6, 0) * CFrame.Angles(0, 0, math.rad(90)), rgb(250, 150, 70), M.SmoothPlastic, { shape = Enum.PartType.Cylinder, nocol = true })
		for _, sx in { -2.2, 0, 2.2 } do part(m, "ChestBand", Vector3.new(0.7, 5.6, 4.5), o * CFrame.new(sx, 2.9, 0), GOLD, M.SmoothPlastic, { nocol = true }) end
		ball(m, "ChestGem", (o * CFrame.new(0, 3.2, -2.2)).Position, 1.4, rgb(120, 235, 255), M.Neon, { nocol = true })
		disc(m, "InteractRing", (o * CFrame.new(0, 0.12, -5)).Position, 3.4, 0.2, rgb(255, 215, 90), M.Neon, { nocol = true, noshadow = true, t = 0.2 })
		m.PrimaryPart = b
		label(b, "DAILY REWARD", nil, rgb(240, 140, 50), 7, 14)
	end

	---------------------------------------------------------------- paths
	local paths = model(root, "Paths")
	local function pathLine(name, a, b, width, color)
		local len = (b - a).Magnitude
		local n = math.max(1, math.ceil(len / 9))
		for i = 1, n do
			local p0, p1 = a:Lerp(b, (i - 1) / n), a:Lerp(b, i / n)
			local mid = (p0 + p1) / 2
			local seg = part(paths, name, Vector3.new(width, 0.5, (p1 - p0).Magnitude + 0.4), CFrame.lookAt(Vector3.new(mid.X, G + 0.16, mid.Z), Vector3.new(p1.X, G + 0.16, p1.Z)), color or PATH, M.Sandstone, { noshadow = true })
			degrass(seg)
			for _, sx in { -1, 1 } do
				part(paths, name .. "Border", Vector3.new(0.9, 0.9, seg.Size.Z), seg.CFrame * CFrame.new(sx * (width / 2 + 0.2), 0.15, 0), CREAM_D, M.SmoothPlastic, { nocol = true, noshadow = true })
			end
		end
	end
	-- ring path r = 78
	local RING_R, RING_N = 78, 64
	for i = 1, RING_N do
		local a0, a1 = (i - 1) * 360 / RING_N, i * 360 / RING_N
		local p0, p1 = at(a0, RING_R, G + 0.16), at(a1, RING_R, G + 0.16)
		local seg = part(paths, "RingPath", Vector3.new(9, 0.5, (p1 - p0).Magnitude + 0.6), CFrame.lookAt((p0 + p1) / 2, p1), PATH, M.Sandstone, { noshadow = true })
		degrass(seg)
	end
	-- plaza -> farm training zones (coloured centre stripe = farm colour)
	for i, a in FARM_ANGLES do
		pathLine("FarmPath" .. i, at(a, 61), at(a, 86), 9)
		for r = 64, 84, 5 do
			part(paths, "FarmPathMark" .. i, Vector3.new(2.2, 0.12, 2.2), CFrame.new(at(a, r, G + 0.46)) * CFrame.Angles(0, math.rad(-a + 45), 0), FARM_COLORS[i], M.SmoothPlastic, { nocol = true, noshadow = true })
		end
	end
	for name, s in SITES do pathLine("SitePath" .. name, at(s[1], 61), at(s[1], s[2] - 12), 8) end
	pathLine("PortalPath", at(PORTAL_ANGLE, 61), at(PORTAL_ANGLE, 168), 12)

	-- lamps beside the radial paths
	local lamps = model(root, "Lamps")
	local function lamp(pos)
		local m = model(lamps, "Lamp")
		local b = disc(m, "Base", pos + Vector3.new(0, 0.5, 0), 1.3, 1, NAVY, M.SmoothPlastic)
		disc(m, "Pole", pos + Vector3.new(0, 4.6, 0), 0.45, 7.4, NAVY, M.SmoothPlastic)
		disc(m, "Collar", pos + Vector3.new(0, 8.2, 0), 1.1, 0.5, GOLD, M.SmoothPlastic, { nocol = true })
		local g = ball(m, "Glow", pos + Vector3.new(0, 9.6, 0), 2.6, rgb(255, 236, 170), M.Neon, { nocol = true, noshadow = true })
		ball(m, "Star", pos + Vector3.new(0, 11.5, 0), 0.9, GOLD, M.Neon, { nocol = true, noshadow = true })
		light(g, rgb(255, 226, 160), 18, 0.7)
		m.PrimaryPart = b
	end
	local lampAngles = {}
	for _, a in FARM_ANGLES do table.insert(lampAngles, { a, 70, 6.5 }) end
	for _, s in SITES do table.insert(lampAngles, { s[1], 70, 6 }) end
	for _, r in { 92, 118, 144 } do table.insert(lampAngles, { PORTAL_ANGLE, r, 8 }) end
	for _, l in lampAngles do
		local c = at(l[1], l[2])
		local side = dir(l[1] + 90) * l[3]
		lamp(c + side); lamp(c - side)
	end

	---------------------------------------------------------------- service sites
	local services = model(root, "Services")
	local function site(name, title, sub, color)
		local s = SITES[name]
		local pos = at(s[1], s[2])
		local o = CFrame.lookAt(pos, Vector3.new(0, G, 0)) -- local -Z = toward the plaza (front)
		local m = model(services, name)
		m:SetAttribute("ServiceId", name)
		local pad = disc(m, "Pad", pos + Vector3.new(0, 0.3, 0), 15, 0.6, CREAM, M.Sandstone)
		degrass(pad)
		disc(m, "PadRim", pos + Vector3.new(0, 0.25, 0), 15.8, 0.5, color, M.SmoothPlastic, { nocol = true, noshadow = true })
		local ringP = disc(m, "InteractRing", (o * CFrame.new(0, 0.72, -10.5)).Position, 3.6, 0.2, color, M.Neon, { nocol = true, noshadow = true, t = 0.15 })
		disc(m, "InteractCore", (o * CFrame.new(0, 0.76, -10.5)).Position, 2.4, 0.2, WHITE, M.Neon, { nocol = true, noshadow = true, t = 0.35 })
		ringP:SetAttribute("Interact", name)
		m.PrimaryPart = pad
		table.insert(footprints, { pos, 19 })
		local function P(n, size, lcf, col, mat, opts) return part(m, n, size, o * CFrame.new(0, 0.6, 0) * lcf, col, mat, opts) end
		return m, o * CFrame.new(0, 0.6, 0), P, pad
	end

	do -- Training Shop: forge-gym, barrel roof, giant dumbbell sign, anvil
		local col = rgb(238, 104, 66)
		local m, o, P, pad = site("TrainingShop", "TRAINING SHOP", "DUMBBELLS", col)
		P("Body", Vector3.new(21, 10, 14), CFrame.new(0, 5, 3), col, M.SmoothPlastic)
		for _, sx in { -10.5, 10.5 } do for _, sz in { -4, 10 } do
			part(m, "Pillar", Vector3.new(11.5, 3.2, 3.2), o * CFrame.new(sx, 5.75, sz) * CFrame.Angles(0, 0, math.rad(90)), NAVY, M.SmoothPlastic, { shape = Enum.PartType.Cylinder })
			ball(m, "PillarCap", (o * CFrame.new(sx, 12, sz)).Position, 3.6, GOLD, M.SmoothPlastic, { nocol = true })
		end end
		P("Roof", Vector3.new(22.5, 13, 13), CFrame.new(0, 10, 3), NAVY, M.SmoothPlastic, { shape = Enum.PartType.Cylinder })
		P("RoofStripe", Vector3.new(3, 13.5, 13.5), CFrame.new(0, 10, 3), GOLD, M.SmoothPlastic, { shape = Enum.PartType.Cylinder, nocol = true })
		P("Door", Vector3.new(6, 7.4, 0.8), CFrame.new(0, 3.7, -4.2), rgb(40, 30, 50), M.SmoothPlastic)
		P("DoorArch", Vector3.new(0.9, 6.6, 6.6), CFrame.new(0, 7.2, -4.2) * CFrame.Angles(0, math.rad(90), 0), rgb(40, 30, 50), M.SmoothPlastic, { shape = Enum.PartType.Cylinder, nocol = true })
		P("Awning", Vector3.new(11, 1, 4.5), CFrame.new(0, 9.4, -6) * CFrame.Angles(math.rad(-16), 0, 0), GOLD, M.SmoothPlastic, { nocol = true })
		for _, sx in { -7.5, 7.5 } do P("Window", Vector3.new(3.6, 3.6, 0.6), CFrame.new(sx, 6, -4.15), rgb(140, 225, 255), M.Neon, { ellipsoid = true, nocol = true, noshadow = true }) end
		-- giant dumbbell sign on the roof
		P("SignBar", Vector3.new(13, 1.8, 1.8), CFrame.new(0, 19.5, 1), rgb(60, 60, 80), M.Metal, { shape = Enum.PartType.Cylinder, nocol = true })
		for _, sx in { -6.5, 6.5 } do
			P("SignHead", Vector3.new(3.4, 7.4, 7.4), CFrame.new(sx, 19.5, 1), GOLD, M.SmoothPlastic, { shape = Enum.PartType.Cylinder, nocol = true, refl = 0.15 })
			P("SignHeadCore", Vector3.new(3.7, 3.4, 3.4), CFrame.new(sx, 19.5, 1), rgb(255, 120, 80), M.Neon, { shape = Enum.PartType.Cylinder, nocol = true, noshadow = true })
		end
		for _, sx in { -3, 3 } do P("SignStrut", Vector3.new(0.8, 4, 0.8), CFrame.new(sx, 17.2, 1), NAVY, M.SmoothPlastic, { nocol = true }) end
		-- anvil and rack out front
		P("AnvilFoot", Vector3.new(2.4, 1.2, 1.8), CFrame.new(9.5, 0.6, -9), rgb(60, 62, 80), M.Metal)
		P("AnvilNeck", Vector3.new(1.6, 1.2, 1.3), CFrame.new(9.5, 1.8, -9), rgb(60, 62, 80), M.Metal, { nocol = true })
		P("AnvilTop", Vector3.new(4.2, 1.1, 2.2), CFrame.new(9.9, 2.9, -9), rgb(80, 84, 104), M.Metal, { nocol = true })
		P("RackBase", Vector3.new(6, 0.8, 2.4), CFrame.new(-9.5, 0.4, -9), NAVY, M.SmoothPlastic)
		for i = 0, 2 do
			P("RackBell", Vector3.new(1.2, 2.2, 2.2), CFrame.new(-11.5 + i * 2, 1.9, -9) * CFrame.Angles(0, math.rad(90), 0), FARM_COLORS[i + 1], M.SmoothPlastic, { shape = Enum.PartType.Cylinder, nocol = true })
		end
		light(P("WarmLight", Vector3.new(1, 1, 1), CFrame.new(0, 6, -7), WHITE, M.Neon, { nocol = true, t = 1, noshadow = true }), rgb(255, 190, 120), 20, 0.8)
		label(pad, "TRAINING SHOP", "DUMBBELLS", col, 27)
	end

	do -- Egg Shop: nest hatchery, dome, big egg, incubator pods
		local col = rgb(255, 130, 180)
		local m, o, P, pad = site("EggShop", "EGG SHOP", "HATCH PETS", col)
		for i = 0, 17 do
			local a = math.rad(i * 20)
			ball(m, "NestTwig", (o * CFrame.new(math.cos(a) * 11.5, 2.2 + (i % 2) * 0.9, 2 + math.sin(a) * 11.5)).Position, 5.2 + (i % 3) * 0.6, i % 2 == 0 and rgb(176, 124, 84) or rgb(150, 100, 66), M.SmoothPlastic)
		end
		P("Dome", Vector3.new(21, 17, 21), CFrame.new(0, 4.5, 2), rgb(255, 222, 232), M.SmoothPlastic, { ellipsoid = true, refl = 0.08 })
		P("DomeBand", Vector3.new(0.9, 21.6, 21.6), CFrame.new(0, 6, 2) * CFrame.Angles(0, 0, math.rad(90)), col, M.SmoothPlastic, { shape = Enum.PartType.Cylinder, nocol = true })
		P("BigEgg", Vector3.new(8.5, 11.5, 8.5), CFrame.new(0, 17, 2), rgb(255, 250, 240), M.SmoothPlastic, { ellipsoid = true, refl = 0.15, nocol = true })
		for i, sp in { { -3.2, 18.5, -1.2, rgb(120, 220, 255) }, { 2.6, 15.6, -1.6, col }, { 0.4, 20.6, -1.3, rgb(190, 160, 255) } } do
			P("EggSpot", Vector3.new(2.6, 2.6, 1.2), CFrame.new(sp[1], sp[2], sp[3] + 2), sp[4], M.SmoothPlastic, { ellipsoid = true, nocol = true, noshadow = true })
		end
		P("EggCup", Vector3.new(3, 9.5, 9.5), CFrame.new(0, 12.2, 2) * CFrame.Angles(0, 0, math.rad(90)), GOLD, M.SmoothPlastic, { shape = Enum.PartType.Cylinder, nocol = true })
		P("Door", Vector3.new(5.5, 8, 1.4), CFrame.new(0, 3.6, -8.1), rgb(120, 60, 90), M.SmoothPlastic, { ellipsoid = true })
		P("DoorFrame", Vector3.new(7, 9.6, 1), CFrame.new(0, 3.8, -7.9), col, M.SmoothPlastic, { ellipsoid = true, nocol = true })
		for i, sx in { -9, 9 } do
			P("PodStand", Vector3.new(2.4, 2.6, 2.6), CFrame.new(sx, 1.2, -9.5) * CFrame.Angles(0, 0, math.rad(90)), NAVY, M.SmoothPlastic, { shape = Enum.PartType.Cylinder })
			P("PodGlass", Vector3.new(4.2, 5.2, 4.2), CFrame.new(sx, 4.6, -9.5), rgb(190, 240, 255), M.Glass, { ellipsoid = true, t = 0.45, nocol = true, noshadow = true })
			P("PodEgg", Vector3.new(2, 2.8, 2), CFrame.new(sx, 4.3, -9.5), i == 1 and rgb(150, 240, 200) or rgb(255, 215, 120), M.Neon, { ellipsoid = true, nocol = true, noshadow = true })
		end
		light(P("PinkLight", Vector3.new(1, 1, 1), CFrame.new(0, 7, -9), WHITE, M.Neon, { nocol = true, t = 1, noshadow = true }), rgb(255, 170, 210), 20, 0.8)
		label(pad, "EGG SHOP", "HATCH PETS", col, 28)
	end

	do -- Upgrade Workshop: stacked gear tower with crystal
		local col = rgb(60, 185, 180)
		local m, o, P, pad = site("UpgradeWorkshop", "UPGRADE WORKSHOP", "BOOSTS", col)
		local function drum(n, y, r, h, c, mat, opts) opts = opts or {}; opts.shape = Enum.PartType.Cylinder
			return P(n, Vector3.new(h, r * 2, r * 2), CFrame.new(0, y, 2) * CFrame.Angles(0, 0, math.rad(90)), c, mat or M.SmoothPlastic, opts) end
		drum("Tower1", 5, 9, 10, col)
		drum("Band1", 10.3, 9.8, 1, GOLD, nil, { nocol = true })
		drum("Tower2", 14.5, 7, 8, rgb(110, 215, 205))
		drum("Band2", 18.8, 7.7, 1, GOLD, nil, { nocol = true })
		drum("Tower3", 21.5, 5, 5, col)
		drum("Cap", 24.6, 6, 1.2, NAVY, nil, { nocol = true })
		P("Crystal", Vector3.new(4.6, 9, 4.6), CFrame.new(0, 31, 2) * CFrame.Angles(math.rad(35), math.rad(45), 0) , rgb(200, 140, 255), M.Neon, { nocol = true, noshadow = true })
		P("CrystalCore", Vector3.new(3, 12, 3), CFrame.new(0, 31, 2) * CFrame.Angles(0, math.rad(20), math.rad(12)), rgb(235, 200, 255), M.Glass, { nocol = true, t = 0.3 })
		-- front gear
		local gcf = CFrame.new(0, 13, -6.4)
		P("Gear", Vector3.new(1.6, 11, 11), gcf * CFrame.Angles(0, math.rad(90), 0), rgb(245, 160, 60), M.SmoothPlastic, { shape = Enum.PartType.Cylinder, nocol = true })
		P("GearHub", Vector3.new(2.2, 4, 4), gcf * CFrame.Angles(0, math.rad(90), 0), NAVY, M.SmoothPlastic, { shape = Enum.PartType.Cylinder, nocol = true })
		for i = 0, 7 do P("GearTooth", Vector3.new(2.6, 2.6, 1.6), gcf * CFrame.Angles(0, 0, math.rad(i * 45)) * CFrame.new(0, 6.2, 0), rgb(245, 160, 60), M.SmoothPlastic, { nocol = true }) end
		P("Door", Vector3.new(5, 6.6, 1), CFrame.new(0, 3.3, -7), rgb(30, 60, 70), M.SmoothPlastic)
		for _, sx in { -8.5, 8.5 } do
			P("Pipe", Vector3.new(14, 2, 2), CFrame.new(sx, 7, 5) * CFrame.Angles(0, 0, math.rad(90)), rgb(90, 100, 130), M.Metal, { shape = Enum.PartType.Cylinder })
			P("PipeTop", Vector3.new(1.4, 3.2, 3.2), CFrame.new(sx, 14.4, 5) * CFrame.Angles(0, 0, math.rad(90)), GOLD, M.SmoothPlastic, { shape = Enum.PartType.Cylinder, nocol = true })
		end
		light(P("TealLight", Vector3.new(1, 1, 1), CFrame.new(0, 28, 2), WHITE, M.Neon, { nocol = true, t = 1, noshadow = true }), rgb(200, 150, 255), 24, 0.8)
		label(pad, "UPGRADE WORKSHOP", "BOOSTS", col, 39, 24)
	end

	do -- Rebirth Shrine: open altar, crystal pool, floating ring
		local col = rgb(160, 110, 245)
		local m, o, P, pad = site("RebirthShrine", "REBIRTH SHRINE", "START AGAIN, STRONGER", col)
		P("Pool", Vector3.new(0.7, 20, 20), CFrame.new(0, 0.4, 2) * CFrame.Angles(0, 0, math.rad(90)), rgb(110, 230, 240), M.Neon, { shape = Enum.PartType.Cylinder, nocol = true, noshadow = true, t = 0.25 })
		for i = 0, 15 do
			local a = math.rad(i * 22.5)
			ball(m, "PoolStone", (o * CFrame.new(math.cos(a) * 10.6, 0.9, 2 + math.sin(a) * 10.6)).Position, 2.6 + (i % 2) * 0.7, i % 2 == 0 and WHITE or rgb(225, 215, 250), M.SmoothPlastic)
		end
		for i = 0, 3 do -- four leaning horn pillars
			local a = math.rad(45 + i * 90)
			local foot = CFrame.new(math.cos(a) * 11.5, 0, 2 + math.sin(a) * 11.5)
			local lean = CFrame.lookAt(foot.Position, Vector3.new(0, 0, 2)) * CFrame.Angles(math.rad(-14), 0, 0)
			P("Horn", Vector3.new(2.8, 13, 2.8), lean * CFrame.new(0, 6.5, 0), WHITE, M.Marble, { refl = 0.05 })
			P("HornTip", Vector3.new(2, 5, 2), lean * CFrame.new(0, 15, 0) * CFrame.Angles(math.rad(-20), 0, 0), col, M.Neon, { nocol = true, noshadow = true })
			P("HornBand", Vector3.new(3.3, 0.9, 3.3), lean * CFrame.new(0, 11.5, 0), GOLD, M.SmoothPlastic, { nocol = true })
		end
		ring(m, "FloatingRing", o * CFrame.new(0, 13.5, 2) * CFrame.Angles(math.rad(90), 0, 0), 7.5, 0, 360, 24, 1.5, 1.5, GOLD, M.Neon, { nocol = true, noshadow = true })
		ring(m, "FloatingRingInner", o * CFrame.new(0, 16, 2) * CFrame.Angles(math.rad(78), 0, math.rad(20)), 5, 0, 360, 18, 0.8, 0.8, rgb(255, 170, 230), M.Neon, { nocol = true, noshadow = true })
		P("Crystal", Vector3.new(3.6, 9, 3.6), CFrame.new(0, 9, 2) * CFrame.Angles(math.rad(35.3), math.rad(45), 0), rgb(235, 150, 255), M.Neon, { nocol = true, noshadow = true })
		P("AltarStep", Vector3.new(1, 7, 7), CFrame.new(0, 0.9, 2) * CFrame.Angles(0, 0, math.rad(90)), WHITE, M.Marble, { shape = Enum.PartType.Cylinder })
		light(P("ShrineLight", Vector3.new(1, 1, 1), CFrame.new(0, 9, 2), WHITE, M.Neon, { nocol = true, t = 1, noshadow = true }), rgb(220, 160, 255), 26, 1)
		label(pad, "REBIRTH SHRINE", "START AGAIN, STRONGER", col, 25, 24)
	end

	do -- Pond Deck: wooden deck toward the pond, quest board, lantern
		local col = rgb(70, 160, 235)
		local m, o, P, pad = site("PondDeck", "POND DECK", "QUESTS", col)
		local WOOD, WOOD_D = rgb(196, 146, 96), rgb(150, 104, 66)
		P("Deck", Vector3.new(24, 1, 16), CFrame.new(0, 1.3, 6), WOOD, M.WoodPlanks)
		for _, sx in { -11, 0, 11 } do for _, sz in { -1, 13 } do P("DeckPost", Vector3.new(1.6, 3.4, 1.6), CFrame.new(sx, 0.4, 6 + sz - 6), WOOD_D, M.Wood) end end
		for _, sx in { -11.4, -5.7, 0, 5.7, 11.4 } do
			P("RailPost", Vector3.new(1, 4, 1), CFrame.new(sx, 3.8, 13.4), WOOD_D, M.Wood)
			ball(m, "RailCap", (o * CFrame.new(sx, 6, 13.4)).Position, 1.6, col, M.SmoothPlastic, { nocol = true })
		end
		P("Rail", Vector3.new(23.8, 0.8, 0.8), CFrame.new(0, 4.8, 13.4), WOOD, M.Wood)
		for _, sz in { 1.5, 8 } do for _, sx in { -11.4, 11.4 } do P("SidePost", Vector3.new(1, 4, 1), CFrame.new(sx, 3.8, sz), WOOD_D, M.Wood) end end
		P("Step", Vector3.new(8, 0.7, 2.4), CFrame.new(0, 0.5, -3), WOOD, M.WoodPlanks)
		-- quest board
		for _, sx in { -4.2, 4.2 } do P("BoardPost", Vector3.new(1, 9, 1), CFrame.new(-6 + sx, 6.3, 9), WOOD_D, M.Wood) end
		local qb = P("QuestBoard", Vector3.new(8.6, 5.6, 0.6), CFrame.new(-6, 8, 9), rgb(250, 240, 214), M.SmoothPlastic)
		P("QuestBoardRoof", Vector3.new(10.4, 0.9, 2.2), CFrame.new(-6, 11.4, 9), col, M.SmoothPlastic, { nocol = true })
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.CanvasSize = Vector2.new(430, 280); sg.LightInfluence = 0; sg.Parent = qb
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 0.34); t.BackgroundColor3 = col; t.BorderSizePixel = 0; t.Text = "QUESTS"; t.Font = Enum.Font.FredokaOne; t.TextScaled = true; t.TextColor3 = WHITE; t.Parent = sg
		local b = Instance.new("TextLabel"); b.Size = UDim2.fromScale(0.9, 0.5); b.Position = UDim2.fromScale(0.05, 0.42); b.BackgroundTransparency = 1; b.Text = "Coming soon"; b.Font = Enum.Font.GothamBold; b.TextScaled = true; b.TextColor3 = rgb(110, 90, 80); b.Parent = sg
		-- bench and lantern
		P("BenchSeat", Vector3.new(7, 0.7, 2.2), CFrame.new(6.5, 3, 11), WOOD, M.WoodPlanks)
		for _, sx in { -2.8, 2.8 } do P("BenchLeg", Vector3.new(0.8, 1.4, 2), CFrame.new(6.5 + sx, 2.3, 11), WOOD_D, M.Wood, { nocol = true }) end
		P("LanternPost", Vector3.new(0.8, 8, 0.8), CFrame.new(10.6, 5.6, 1.5), WOOD_D, M.Wood)
		light(P("Lantern", Vector3.new(2.4, 3, 2.4), CFrame.new(10.6, 10.6, 1.5), rgb(255, 225, 150), M.Neon, { ellipsoid = true, nocol = true, noshadow = true }), rgb(255, 220, 150), 18, 0.8)
		label(pad, "POND DECK", "QUESTS", col, 17)
	end

	---------------------------------------------------------------- Portal Rise
	local rise = model(root, "PortalRise")
	local RZ, TOP, RR = -224, G + 12, 41 -- terrace centre (north = -Z), top height, radius
	-- Round terrace: the flat gap between the two north hills is about 80 studs wide (measured),
	-- so the gates stand on an arc instead of a straight row that ran into the hills.
	local terrace = disc(rise, "Terrace", Vector3.new(0, G + 6, RZ), RR, 12, rgb(214, 196, 168), M.Slate)
	rise.PrimaryPart = terrace
	degrass(terrace)
	disc(rise, "TerraceTop", Vector3.new(0, TOP + 0.05, RZ), RR + 1, 0.6, CREAM, M.Sandstone, { nocol = true, noshadow = true })
	disc(rise, "TerraceBand", Vector3.new(0, TOP - 1.4, RZ), RR + 1.3, 1.2, NAVY, M.SmoothPlastic, { nocol = true })
	disc(rise, "TerraceStar", Vector3.new(0, TOP + 0.4, RZ + 6), 9, 0.2, GOLD, M.SmoothPlastic, { nocol = true, noshadow = true })
	disc(rise, "TerraceStarInner", Vector3.new(0, TOP + 0.45, RZ + 6), 6.5, 0.2, CREAM, M.Sandstone, { nocol = true, noshadow = true })
	table.insert(footprints, { Vector3.new(0, 0, RZ), RR + 14 })
	-- stairs: 12 steps, rise 1, run 2.6, toward the plaza
	local frontZ = RZ + RR - 1.5
	for i = 1, 12 do
		local z = frontZ + (12 - i) * 2.6 + 1.3
		local st = part(rise, "Stair", Vector3.new(26, i, 2.6), CFrame.new(0, G + i / 2, z), i % 2 == 0 and CREAM or CREAM_D, M.Sandstone)
		if i == 1 then degrass(st) end
	end
	for _, sx in { -14, 14 } do
		part(rise, "StairWall", Vector3.new(2, 7, 33), CFrame.new(sx, G + 5.2, frontZ + 15.6) * CFrame.Angles(math.rad(-21), 0, 0), NAVY, M.SmoothPlastic)
		ball(rise, "StairOrb", Vector3.new(sx, G + 2.6, frontZ + 32), 3.4, GOLD, M.Neon, { nocol = true, noshadow = true })
		ball(rise, "StairOrbTop", Vector3.new(sx, TOP + 2.4, frontZ + 0.5), 3.4, GOLD, M.Neon, { nocol = true, noshadow = true })
	end
	label(terrace, "PORTAL RISE", "8 WORLDS", NAVY, 34, 30)

	local WORLDS = {
		{ "GREENLAND", rgb(90, 205, 110), rgb(160, 255, 170) }, { "SKY KINGDOM", rgb(120, 190, 255), WHITE }, { "STRATOSPHERE", rgb(150, 235, 245), rgb(210, 250, 255) },
		{ "OUTER SPACE", rgb(60, 70, 150), rgb(210, 220, 255) }, { "MOON AND PLANETS", rgb(190, 190, 205), rgb(255, 215, 150) }, { "NEBULA GALAXY", rgb(215, 100, 230), rgb(255, 170, 240) },
		{ "MILKY WAY", rgb(250, 240, 210), rgb(255, 225, 130) }, { "INFINITE UNIVERSE", rgb(30, 26, 48), rgb(255, 205, 90) },
	}
	local gates = model(rise, "Gates")
	for k, wd in WORLDS do
		local ga = math.rad(170 + (k - 0.5) * 25) -- 200 degree arc, gate 1 on the west end
		local gp = Vector3.new(math.cos(ga) * 32, TOP + 0.35, RZ + math.sin(ga) * 32)
		local o = CFrame.lookAt(gp, Vector3.new(0, TOP + 0.35, RZ + 14)) -- gates face the head of the stairs
		local gm = model(gates, "Gate" .. k)
		gm:SetAttribute("WorldId", k); gm:SetAttribute("WorldName", wd[1]); gm:SetAttribute("Locked", k ~= 1)
		local c1, c2 = wd[2], wd[3]
		local function P(n, size, lcf, col, mat, opts) return part(gm, n, size, o * lcf, col, mat, opts) end
		local plinth = P("Plinth", Vector3.new(0.7, 13, 13), CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.rad(90)), c1, M.SmoothPlastic, { shape = Enum.PartType.Cylinder })
		gm.PrimaryPart = plinth
		local plane = o * CFrame.new(0, 7, 0) -- gate plane (XY), centre of the opening
		local function pillars(h, dx)
			for _, sx in { -dx, dx } do
				P("Pillar", Vector3.new(2.4, h, 2.4), CFrame.new(sx, h / 2 + 0.3, 0), c1, M.SmoothPlastic)
				P("PillarFoot", Vector3.new(3.4, 1.2, 3.4), CFrame.new(sx, 0.9, 0), c2, M.SmoothPlastic, { nocol = true })
			end
		end
		if k == 1 then -- leafy round arch
			pillars(7, 5); ring(gm, "Arch", plane, 5, 0, 180, 9, 2.4, 2.4, c1, M.SmoothPlastic)
			for i = 0, 4 do local a = math.rad(20 + i * 35); ball(gm, "Leaf", (plane * CFrame.new(math.cos(a) * 6.6, math.sin(a) * 6.6, 0)).Position, 3 - (i % 2) * 0.6, rgb(60, 170, 90), M.SmoothPlastic, { nocol = true }) end
		elseif k == 2 then -- cloud arch
			pillars(7, 5); ring(gm, "Arch", plane, 5, 0, 180, 9, 2.2, 2.2, c1, M.SmoothPlastic)
			for i = 0, 5 do ball(gm, "Cloud", (plane * CFrame.new(-6.5 + i * 2.6, 5.6 + (i % 2) * 1.3, 0)).Position, 4 + (i % 3) * 0.7, WHITE, M.SmoothPlastic, { nocol = true }) end
		elseif k == 3 then -- pointed spire with wings
			pillars(6, 5)
			for _, s in { -1, 1 } do
				P("Beam", Vector3.new(2.2, 9.4, 2.2), CFrame.new(s * 2.6, 10.4, 0) * CFrame.Angles(0, 0, math.rad(s * 33)), c1, M.SmoothPlastic)
				P("Wing", Vector3.new(6, 1.2, 1.6), CFrame.new(s * 8.4, 8.6, 0) * CFrame.Angles(0, 0, math.rad(s * 24)), WHITE, M.SmoothPlastic, { nocol = true })
				P("Wing2", Vector3.new(4.4, 1, 1.4), CFrame.new(s * 8, 6.8, 0) * CFrame.Angles(0, 0, math.rad(s * 12)), c2, M.SmoothPlastic, { nocol = true })
			end
			ball(gm, "SpireOrb", (o * CFrame.new(0, 15.4, 0)).Position, 2.4, c2, M.Neon, { nocol = true, noshadow = true })
		elseif k == 4 then -- full ring with studs
			ring(gm, "Ring", plane, 6.2, 0, 360, 22, 2.2, 2.4, c1, M.SmoothPlastic)
			for i = 0, 7 do local a = math.rad(i * 45 + 22.5); ball(gm, "Stud", (plane * CFrame.new(math.cos(a) * 6.2, math.sin(a) * 6.2, -1.3)).Position, 1.3, c2, M.Neon, { nocol = true, noshadow = true }) end
			P("RingFoot", Vector3.new(7, 1.6, 3.6), CFrame.new(0, 1, 0), c2, M.SmoothPlastic)
		elseif k == 5 then -- crescent with a ringed planet
			ring(gm, "Crescent", plane, 5.8, -50, 230, 16, 2.8, 2.6, c1, M.Slate)
			local pl = (plane * CFrame.new(6.6, 6.8, 0)).Position
			ball(gm, "Planet", pl, 4.2, c2, M.SmoothPlastic, { nocol = true })
			ring(gm, "PlanetRing", CFrame.new(pl) * o.Rotation * CFrame.Angles(math.rad(70), 0, math.rad(18)), 3.4, 0, 360, 14, 0.5, 0.5, WHITE, M.Neon, { nocol = true, noshadow = true })
			P("CrescentFoot", Vector3.new(8, 1.6, 3.6), CFrame.new(0, 1, 0), c1, M.Slate)
		elseif k == 6 then -- double swirl arch
			pillars(5, 5.6); ring(gm, "ArchOuter", plane * CFrame.new(0, -1.6, 0), 5.6, 0, 180, 10, 1.8, 2, c1, M.SmoothPlastic)
			ring(gm, "ArchInner", plane * CFrame.new(1.2, -0.4, -0.3) * CFrame.Angles(0, 0, math.rad(18)), 7.6, 10, 150, 10, 1.2, 1.2, c2, M.Neon, { nocol = true, noshadow = true })
			ring(gm, "ArchSwirl", plane * CFrame.new(-1.2, -0.4, 0.3) * CFrame.Angles(0, 0, math.rad(-18)), 7.6, 30, 170, 10, 1.2, 1.2, rgb(130, 120, 255), M.Neon, { nocol = true, noshadow = true })
		elseif k == 7 then -- hexagon frame with a star
			ring(gm, "Hex", plane, 6, 0, 360, 6, 2.2, 2.4, c1, M.SmoothPlastic)
			for i = 0, 5 do local a = math.rad(i * 60 + 30); ball(gm, "HexNode", (plane * CFrame.new(math.cos(a) * 6.9, math.sin(a) * 6.9, 0)).Position, 2.6, c2, M.Neon, { nocol = true, noshadow = true }) end
			for i = 0, 3 do P("Star", Vector3.new(0.8, 4.6, 0.8), plane.Rotation:Inverse() * CFrame.new(0, 0, 0), c2, M.Neon, { nocol = true, noshadow = true }).CFrame = plane * CFrame.new(0, 9.6, 0) * CFrame.Angles(0, 0, math.rad(i * 45)) end
			P("HexFoot", Vector3.new(7, 1.6, 3.6), CFrame.new(0, 1, 0), c2, M.SmoothPlastic)
		else -- infinity: two linked rings
			ring(gm, "LoopL", plane * CFrame.new(-4.4, 0.5, 0), 4.6, 0, 360, 16, 1.8, 2.2, c1, M.SmoothPlastic)
			ring(gm, "LoopR", plane * CFrame.new(4.4, 0.5, 0), 4.6, 0, 360, 16, 1.8, 2.2, c1, M.SmoothPlastic)
			ring(gm, "LoopGlowL", plane * CFrame.new(-4.4, 0.5, -0.2), 3.5, 0, 360, 14, 0.5, 2.5, c2, M.Neon, { nocol = true, noshadow = true })
			ring(gm, "LoopGlowR", plane * CFrame.new(4.4, 0.5, -0.2), 3.5, 0, 360, 14, 0.5, 2.5, c2, M.Neon, { nocol = true, noshadow = true })
			P("InfFoot", Vector3.new(12, 1.8, 3.6), CFrame.new(0, 1, 0), c2, M.SmoothPlastic)
		end
		-- portal surface: lit for the open world, dormant for locked ones
		local open = k == 1
		local surf = P("PortalSurface", Vector3.new(k == 8 and 6.6 or 8.6, k == 8 and 6.6 or 10.5, 0.5), CFrame.new(k == 8 and -4.4 or 0, k == 8 and 7.5 or 6.6, 0), open and c2 or rgb(70, 74, 96), open and M.Neon or M.Glass, { ellipsoid = true, nocol = true, noshadow = true, t = open and 0.25 or 0.55 })
		if k == 8 then P("PortalSurface2", Vector3.new(6.6, 6.6, 0.5), CFrame.new(4.4, 7.5, 0), rgb(70, 74, 96), M.Glass, { ellipsoid = true, nocol = true, noshadow = true, t = 0.55 }) end
		if open then light(surf, c2, 20, 1) end
		local pad = P("PortalPad", Vector3.new(0.2, 7, 7), CFrame.new(0, 0.4, -9) * CFrame.Angles(0, 0, math.rad(90)), open and c2 or rgb(120, 124, 150), open and M.Neon or M.SmoothPlastic, { shape = Enum.PartType.Cylinder, nocol = true, noshadow = true, t = open and 0.15 or 0.4 })
		pad:SetAttribute("Interact", "Portal" .. k)
		label(plinth, k .. "  " .. wd[1], open and "OPEN" or "LOCKED", open and c1 or rgb(90, 94, 120), 19, 17)
	end
end)

if not ok then
	root:Destroy()
	return "BUILD FAILED - " .. tostring(err) .. " | nothing was installed; terrain grass under already-processed footprints may have changed to LeafyGrass"
end

---------------------------------------------------------------- archive the old hub (move, never delete)
local moved, treesKept, treesMoved = 0, 0, 0
local old = World:FindFirstChild("MainSpawn")
if old then
	local archive = ServerStorage:FindFirstChild("Archive_OldHub")
	if not archive then archive = Instance.new("Folder"); archive.Name = "Archive_OldHub"; archive:SetAttribute("ArchivedBy", BUILDER); archive.Parent = ServerStorage end
	local function blocked(pos)
		local flat = Vector3.new(pos.X, 0, pos.Z)
		for _, f in footprints do if (flat - f[1]).Magnitude < f[2] then return true end end
		local r, ang = flat.Magnitude, math.deg(math.atan2(pos.Z, pos.X)) % 360
		if r > 70 and r < 86 then return true end -- ring path
		local radial = { PORTAL_ANGLE }
		for _, a in FARM_ANGLES do table.insert(radial, a) end
		for _, s in SITES do table.insert(radial, s[1]) end
		for _, a in radial do
			local d = math.abs((ang - a + 180) % 360 - 180)
			local limit = a == PORTAL_ANGLE and 200 or 112
			if r < limit and math.sin(math.rad(math.min(d, 90))) * r < 10 and d < 90 then return true end
		end
		return false
	end
	for _, child in old:GetChildren() do
		if child.Name == "Trees" then
			local keepFolder = archive:FindFirstChild("Trees_moved") or Instance.new("Folder")
			keepFolder.Name = "Trees_moved"; keepFolder.Parent = archive
			for _, tree in child:GetChildren() do
				local pos = tree:IsA("Model") and tree:GetPivot().Position or (tree:IsA("BasePart") and tree.Position) or Vector3.zero
				if blocked(pos) then tree.Parent = keepFolder; treesMoved += 1 else treesKept += 1 end
			end
		else
			child.Parent = archive; moved += 1
		end
	end
end

-- fallback spawn onto the plaza top tier, in front of the egg (farm SpawnPoints are untouched)
local sl = workspace:FindFirstChild("SpawnLocation")
if sl and sl:IsA("SpawnLocation") then
	if sl:GetAttribute("OriginalCFrame") == nil then sl:SetAttribute("OriginalCFrame", sl.CFrame) end
	sl.CFrame = CFrame.lookAt(Vector3.new(0, 17.95, 22), Vector3.new(0, 17.95, 60))
end

-- farm pads and training mats: remove grass blades over them (BUG-013); the farm models themselves are not edited
local farmParts = 0
local farms = workspace:FindFirstChild("Farms")
if farms then
	for _, f in farms:GetChildren() do
		for _, n in { "Pad", "Border" } do local p = f:FindFirstChild(n); if p and p:IsA("BasePart") then degrass(p); farmParts += 1 end end
		local tz = f:FindFirstChild("TrainingZone"); local mat = tz and tz:FindFirstChild("Mat")
		if mat and mat:IsA("BasePart") then degrass(mat); farmParts += 1 end
	end
end

---------------------------------------------------------------- install
if previous then previous:Destroy() end
root.Parent = World

say("RESULT: APPLIED - Workspace.World.Greenland v" .. VERSION .. (previous and " (replaced the previous generated copy)" or " (new)"))
say("parts created: " .. count .. " | descendants: " .. #root:GetDescendants())
for _, c in root:GetChildren() do say("  " .. c.Name .. ": " .. #c:GetDescendants() .. " descendants") end
say("terrain: grass blades removed under " .. degrassed .. " footprints (Grass -> LeafyGrass), including " .. farmParts .. " farm pads / mats")
say("old hub: " .. moved .. " folders moved to ServerStorage.Archive_OldHub | trees kept in place " .. treesKept .. ", trees moved to archive " .. treesMoved)
say("fallback SpawnLocation: " .. (sl and tostring(sl.Position) or "not found"))
return table.concat(report, "\n")
