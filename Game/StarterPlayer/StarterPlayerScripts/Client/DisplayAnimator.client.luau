--!strict
-- DisplayAnimator — PROTOTYPE procedural motion for display models and equipment details.
-- Purely cosmetic and client-only: reads tags, never talks to the server, owns no gameplay state.
-- Not a finished animation asset (see Documentation/ANIMATION_MANIFEST.md, AN-D01..03).
--
-- Tags (CollectionService):
--   LPDisplay  Model with an anchored PrimaryPart     attrs SpinSpeed, FloatAmp, FloatPeriod, Phase
--   LPPulse    BasePart (Transparency) / Light (Brightness)   attrs Amp, Speed, Phase, Sharp, Invert
--   LPSpin     BasePart holding a Weld named "SpinWeld"; spins about its local Y   attrs Speed, Phase
--
-- Design notes
-- * One Heartbeat connection for everything.
-- * StreamingEnabled: a Model arrives before its parts, and parts stream out and back in. Nothing is
--   waited for. Each entry is resolved lazily in the cull pass and re-resolved if its part went away.
--   No task is spawned per instance, so a part that never arrives costs one table entry, not a thread.
-- * Cull pass (every CULL_INTERVAL): keeps only entries that are in Workspace and within MAX_DISTANCE
--   of the camera. The per-frame loops run over those short arrays only.
-- * Pulses are cosmetic and update at PULSE_HZ; spin and float update every frame (they look steppy otherwise).
-- * Registry: only instances that are inside Workspace are registered. Tagged templates kept in
--   ReplicatedStorage are never referenced. The tag-removed signal (fired on destroy and on stream-out)
--   drops the entry; a slow rescan (RESCAN_INTERVAL) picks up an instance that was moved into Workspace
--   after it was tagged and drops any entry that left Workspace. Registry size is therefore bounded by
--   what is currently in Workspace on this client.
-- * Measured cost is published as attributes on this script once per second (see STATS below).

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local PULSE_HZ = 20
local CULL_INTERVAL = 0.5
local MAX_DISTANCE = 220
local RESCAN_INTERVAL = 5

type DisplayEntry = { model: Model, part: BasePart?, base: CFrame?, spin: number, amp: number, period: number, phase: number }
type PulseEntry = { inst: Instance, isPart: boolean, base: number, amp: number, speed: number, phase: number, sharp: number, invert: boolean }
type SpinEntry = { hub: BasePart, weld: Weld?, base: CFrame?, speed: number, phase: number }

local displays: { [Instance]: DisplayEntry } = {}
local pulses: { [Instance]: PulseEntry } = {}
local spins: { [Instance]: SpinEntry } = {}

local activeDisplays: { DisplayEntry } = {}
local activePulses: { PulseEntry } = {}
local activeSpins: { SpinEntry } = {}

local function num(inst: Instance, name: string, default: number): number
	local v = inst:GetAttribute(name)
	return if type(v) == "number" then v else default
end

local watched: { { tag: string, add: (Instance) -> () } } = {}
local function watch(tagName: string, add: (Instance) -> (), remove: (Instance) -> ())
	local function addIfLive(inst: Instance)
		if inst:IsDescendantOf(workspace) then add(inst) end
	end
	for _, inst in CollectionService:GetTagged(tagName) do
		addIfLive(inst)
	end
	CollectionService:GetInstanceAddedSignal(tagName):Connect(addIfLive)
	CollectionService:GetInstanceRemovedSignal(tagName):Connect(remove)
	table.insert(watched, { tag = tagName, add = addIfLive })
end

watch("LPDisplay", function(inst)
	if inst:IsA("Model") and not displays[inst] then
		displays[inst] = {
			model = inst, part = nil, base = nil,
			spin = num(inst, "SpinSpeed", 0.5), amp = num(inst, "FloatAmp", 0.25),
			period = math.max(num(inst, "FloatPeriod", 3), 0.1), phase = num(inst, "Phase", 0),
		}
	end
end, function(inst)
	displays[inst] = nil
end)

watch("LPPulse", function(inst)
	local isPart = inst:IsA("BasePart")
	if (isPart or inst:IsA("Light")) and not pulses[inst] then
		pulses[inst] = {
			inst = inst, isPart = isPart,
			base = if isPart then (inst :: BasePart).Transparency else (inst :: Light).Brightness,
			amp = num(inst, "Amp", 0.3), speed = num(inst, "Speed", 3), phase = num(inst, "Phase", 0),
			sharp = math.max(num(inst, "Sharp", 1), 1), invert = inst:GetAttribute("Invert") == true,
		}
	end
end, function(inst)
	pulses[inst] = nil
end)

watch("LPSpin", function(inst)
	if inst:IsA("BasePart") and not spins[inst] then
		spins[inst] = { hub = inst, weld = nil, base = nil, speed = num(inst, "Speed", 1), phase = num(inst, "Phase", 0) }
	end
end, function(inst)
	spins[inst] = nil
end)

local function near(position: Vector3, cameraPosition: Vector3): boolean
	return (position - cameraPosition).Magnitude <= MAX_DISTANCE
end

local function cull()
	local camera = workspace.CurrentCamera
	local camPos = if camera then camera.CFrame.Position else Vector3.zero
	table.clear(activeDisplays)
	table.clear(activePulses)
	table.clear(activeSpins)

	for _, d in displays do
		if d.part == nil or d.part.Parent == nil then
			d.part, d.base = nil, nil
			local root = d.model.PrimaryPart
			if root and root.Anchored then
				d.part = root
				d.base = root.CFrame -- the server never moves it, so this is the rest pose
			end
		end
		if d.part and d.base and d.part:IsDescendantOf(workspace) and near(d.base.Position, camPos) then
			table.insert(activeDisplays, d)
		end
	end

	for _, p in pulses do
		local inst = p.inst
		if inst:IsDescendantOf(workspace) then
			local part: Instance? = if p.isPart then inst else inst.Parent
			if part and part:IsA("BasePart") and near(part.Position, camPos) then
				table.insert(activePulses, p)
			end
		end
	end

	for _, s in spins do
		if s.weld == nil or s.weld.Parent == nil then
			s.weld, s.base = nil, nil
			local w = s.hub:FindFirstChild("SpinWeld") -- no waiting: tried again on the next cull pass
			if w and w:IsA("Weld") then
				s.weld = w
				s.base = w.C0
			end
		end
		if s.weld and s.base and s.hub:IsDescendantOf(workspace) and near(s.hub.Position, camPos) then
			table.insert(activeSpins, s)
		end
	end
end

-- Slow safety net, not the main path: register tagged instances that entered Workspace without a new
-- tag signal, and forget entries that are no longer in Workspace.
local function rescan()
	for _, w in watched do
		for _, inst in CollectionService:GetTagged(w.tag) do
			w.add(inst)
		end
	end
	for inst in displays do
		if not inst:IsDescendantOf(workspace) then displays[inst] = nil end
	end
	for inst in pulses do
		if not inst:IsDescendantOf(workspace) then pulses[inst] = nil end
	end
	for inst in spins do
		if not inst:IsDescendantOf(workspace) then spins[inst] = nil end
	end
end

-- STATS: read with script:GetAttribute(...) from a test, or in the Properties panel.
-- RunningCopies counts how many copies of this script have connected to Heartbeat on this client (want 1).
local runningCopies = ((shared :: any).LPDisplayAnimatorCopies or 0) + 1;
(shared :: any).LPDisplayAnimatorCopies = runningCopies
local statFrames, statMs, statMaxMs, statUpdates, statClock = 0, 0, 0, 0, os.clock()
local statCullMs, statCullPasses, statPulseMs, statPulsePasses = 0, 0, 0, 0
local lastRescanMs, maxRescanMs = 0, 0 -- the rescan runs once per RESCAN_INTERVAL, so it is reported on its own
local function publishStats(now: number)
	local span = now - statClock
	script:SetAttribute("ActiveDisplays", #activeDisplays)
	script:SetAttribute("ActivePulses", #activePulses)
	script:SetAttribute("ActiveSpins", #activeSpins)
	script:SetAttribute("Registered", (function()
		local n = 0
		for _ in displays do n += 1 end
		for _ in pulses do n += 1 end
		for _ in spins do n += 1 end
		return n
	end)())
	script:SetAttribute("AvgMsPerFrame", if statFrames > 0 then statMs / statFrames else 0)
	script:SetAttribute("MaxMsPerFrame", statMaxMs)
	script:SetAttribute("UpdatesPerFrame", if statFrames > 0 then statUpdates / statFrames else 0)
	script:SetAttribute("FramesPerSecond", if span > 0 then statFrames / span else 0)
	script:SetAttribute("CullMsPerPass", if statCullPasses > 0 then statCullMs / statCullPasses else 0)
	script:SetAttribute("PulseMsPerPass", if statPulsePasses > 0 then statPulseMs / statPulsePasses else 0)
	script:SetAttribute("PulsePassesPerSecond", if span > 0 then statPulsePasses / span else 0)
	script:SetAttribute("RunningCopies", (shared :: any).LPDisplayAnimatorCopies)
	script:SetAttribute("RescanMsLast", lastRescanMs)
	script:SetAttribute("RescanMsMax", maxRescanMs)
	statFrames, statMs, statMaxMs, statUpdates, statClock = 0, 0, 0, 0, now
	statCullMs, statCullPasses, statPulseMs, statPulsePasses = 0, 0, 0, 0
end

local cullClock, pulseClock, rescanClock = 0, 0, RESCAN_INTERVAL

RunService.Heartbeat:Connect(function(dt: number)
	local started = os.clock()
	local t = started
	local updates = 0

	cullClock -= dt
	if cullClock <= 0 then
		cullClock = CULL_INTERVAL
		rescanClock -= CULL_INTERVAL
		if rescanClock <= 0 then
			rescanClock = RESCAN_INTERVAL
			local rescanStarted = os.clock()
			rescan()
			lastRescanMs = (os.clock() - rescanStarted) * 1000
			if lastRescanMs > maxRescanMs then maxRescanMs = lastRescanMs end
		end
		cull()
		statCullMs += (os.clock() - started) * 1000
		statCullPasses += 1
	end

	for _, d in activeDisplays do
		local part, base = d.part, d.base
		if part and base and part.Parent then
			local bob = d.amp * math.sin(t * 2 * math.pi / d.period + d.phase)
			part.CFrame = CFrame.new(base.Position + Vector3.new(0, bob, 0)) * CFrame.Angles(0, t * d.spin + d.phase, 0) * base.Rotation
			updates += 1
		end
	end

	for _, s in activeSpins do
		local weld, base = s.weld, s.base
		if weld and base and weld.Parent then
			weld.C0 = base * CFrame.Angles(0, t * s.speed + s.phase, 0)
			updates += 1
		end
	end

	pulseClock -= dt
	if pulseClock <= 0 then
		pulseClock = 1 / PULSE_HZ
		local pulseStarted = os.clock()
		for _, p in activePulses do
			local inst = p.inst
			if inst.Parent then
				local wave = (0.5 + 0.5 * math.sin(t * p.speed + p.phase)) ^ p.sharp
				if p.invert then wave = 1 - wave end
				if p.isPart then
					(inst :: BasePart).Transparency = math.clamp(p.base + p.amp * wave, 0, 1)
				else
					(inst :: Light).Brightness = p.base * (1 - p.amp * wave)
				end
				updates += 1
			end
		end
		statPulseMs += (os.clock() - pulseStarted) * 1000
		statPulsePasses += 1
	end

	local ms = (os.clock() - started) * 1000
	statFrames += 1
	statMs += ms
	statUpdates += updates
	if ms > statMaxMs then statMaxMs = ms end
	if started - statClock >= 1 then publishStats(started) end
end)
