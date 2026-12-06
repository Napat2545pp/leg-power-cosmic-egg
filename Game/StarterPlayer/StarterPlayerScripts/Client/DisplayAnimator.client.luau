--!strict
-- DisplayAnimator — PROTOTYPE procedural motion for display models and equipment details.
-- Purely cosmetic and client-only: reads tags, never talks to the server, owns no gameplay state.
-- Not a finished animation asset (see Documentation/ANIMATION_MANIFEST.md).
--
-- Tags (CollectionService):
--   LPDisplay  Model with an anchored PrimaryPart   attrs SpinSpeed, FloatAmp, FloatPeriod, Phase
--   LPPulse    BasePart (Transparency) or Light (Brightness)   attrs Amp, Speed, Phase
--   LPSpin     BasePart holding a Weld named "SpinWeld"; spins about its local Y   attrs Speed, Phase

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

type Display = { base: CFrame?, part: BasePart? }
local displays: { [Instance]: Display } = {}
local pulses: { [Instance]: number } = {} -- instance -> base value
local spins: { [Instance]: { weld: Weld, base: CFrame } } = {}

local function watch(tagName: string, add: (Instance) -> (), remove: (Instance) -> ())
	for _, inst in CollectionService:GetTagged(tagName) do
		task.spawn(add, inst)
	end
	CollectionService:GetInstanceAddedSignal(tagName):Connect(add)
	CollectionService:GetInstanceRemovedSignal(tagName):Connect(remove)
end

watch("LPDisplay", function(inst)
	if inst:IsA("Model") then
		displays[inst] = {}
	end
end, function(inst)
	displays[inst] = nil
end)

watch("LPPulse", function(inst)
	if inst:IsA("BasePart") then
		pulses[inst] = inst.Transparency
	elseif inst:IsA("Light") then
		pulses[inst] = inst.Brightness
	end
end, function(inst)
	pulses[inst] = nil
end)

watch("LPSpin", function(inst)
	local weld = inst:WaitForChild("SpinWeld", 5)
	if weld and weld:IsA("Weld") then
		spins[inst] = { weld = weld, base = weld.C0 }
	end
end, function(inst)
	spins[inst] = nil
end)

local function num(inst: Instance, name: string, default: number): number
	local v = inst:GetAttribute(name)
	return if type(v) == "number" then v else default
end

RunService.Heartbeat:Connect(function()
	local t = os.clock()

	for model, d in displays do
		-- With StreamingEnabled the Model arrives long before its parts, and parts can stream
		-- out and back in, so the anchored root is resolved lazily here, not at tag time.
		if d.part == nil or d.part.Parent == nil then
			d.part = nil
			local root = (model :: Model).PrimaryPart
			if root and root.Anchored then
				d.part = root
				d.base = root.CFrame -- the server never moves it, so this is the rest pose
			end
		end
		if d.part and d.base and d.part:IsDescendantOf(workspace) then
			local phase = num(model, "Phase", 0)
			local bob = num(model, "FloatAmp", 0.25) * math.sin(t * 2 * math.pi / num(model, "FloatPeriod", 3) + phase)
			d.part.CFrame = CFrame.new(d.base.Position + Vector3.new(0, bob, 0))
				* CFrame.Angles(0, t * num(model, "SpinSpeed", 0.5) + phase, 0)
				* d.base.Rotation
		end
	end

	for inst, base in pulses do
		if inst:IsDescendantOf(workspace) then
			local wave = 0.5 + 0.5 * math.sin(t * num(inst, "Speed", 3) + num(inst, "Phase", 0))
			local amp = num(inst, "Amp", 0.3)
			if inst:IsA("BasePart") then
				inst.Transparency = math.clamp(base + amp * wave, 0, 1)
			elseif inst:IsA("Light") then
				inst.Brightness = base * (1 - amp * wave)
			end
		end
	end

	for inst, s in spins do
		if inst:IsDescendantOf(workspace) then
			s.weld.C0 = s.base * CFrame.Angles(0, t * num(inst, "Speed", 1) + num(inst, "Phase", 0), 0)
		end
	end
end)
