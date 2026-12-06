--!strict
-- AssetValidationConfig — limits used by asset builder scripts (tools/builders/*) when they validate
-- generated models. Data only: no gameplay code reads this, and nothing here affects a running game.
--
-- Structure
--   Shared    rules that hold for every generated asset family
--   Families  limits per family. A family never inherits another family's part count or dimensions.
--
-- Status per family: "IN USE" = a builder validates against it today.
--                    "PROPOSAL" = numbers written ahead of time; no builder, no asset, not measured.

export type FamilyLimits = {
	Status: string,
	MinParts: number,
	MaxParts: number,
	MaxEmitters: number,
	MaxEmitterRate: number,
	MaxLights: number,
	[string]: any,
}

local Config = {
	Version = 1,

	Shared = {
		-- structure
		RequireSingleWeldGraph = true, -- every part reachable from the root part through enabled welds
		RequireJointsInsideModel = true, -- Part0 and Part1 of every joint belong to the same model
		AllowAnchoredParts = false, -- inside the stored asset; display copies anchor their root themselves
		AllowCollision = false, -- CanCollide / CanQuery / CanTouch off, Massless on
		-- lights (DESIGN_STANDARD.md section 2.8)
		AllowedLightClass = "PointLight",
		AllowLightShadows = false,
		MaxLightRange = 12,
		MaxLightBrightness = 1.0, -- above this a held item washed out its holder (BUG-019)
		-- emitters
		RequireEmittersEnabled = true,
		-- hold values stored on equipment
		HoldScaleMin = 0.5,
		HoldScaleMax = 1.5,
		HoldOffsetMaxAbs = 0.5,
	},

	Families = {
		Dumbbell = {
			Status = "IN USE", -- tools/builders/build_dumbbells_v2.luau
			RootName = "Handle",
			RootAttachment = "Grip",
			-- Exact classes; subclasses are not implied. Anything else that is a JointInstance, Constraint,
			-- WeldConstraint or NoCollisionConstraint fails validation. Motor6D and RigidConstraint are rigid
			-- too, but nothing in a dumbbell needs them, so they stay off the list until an asset does.
			AllowedJointClasses = { "Weld", "WeldConstraint" },
			MinParts = 20,
			MaxParts = 150,
			MinLength = 3.0, -- along the bar (model X)
			MaxLength = 6.2,
			MaxAcross = 2.7, -- height and depth
			MaxEmitters = 4,
			MaxEmitterRate = 40, -- particles per second, whole item
			MaxLights = 2,
			GripHalfLength = 0.55, -- nothing but the handle and its one sleeve inside |x| < this
			MaxSleeveDiameter = 0.45,
			ExpectedCount = 10,
		},

		-- Egg and Pet: PER-ASSET limits, status PROPOSAL (revised after the fourth review, 2026-12-06).
		-- No egg or pet exists, no builder reads these blocks, nothing here was measured on an asset.
		-- TargetParts is what a normal asset should use; MaxParts is the hard validation ceiling.
		Egg = {
			Status = "PROPOSAL",
			RootName = "Shell",
			RootAttachment = "HatchPoint",
			AllowedJointClasses = { "Weld", "WeldConstraint" },
			MinParts = 1,
			TargetPartsMax = 15, -- target 1-15
			MaxParts = 30,
			MaxHeight = 5.0,
			MaxAcross = 4.0,
			MaxEmitters = 2,
			TargetEmitterRate = 10, -- target 10-20 particles per second for the whole egg
			MaxEmitterRate = 20,
			MaxLights = 1, -- 0-1
			ExpectedCount = 12, -- egg types planned (library size, not a count of eggs on screen)
		},

		Pet = {
			Status = "PROPOSAL",
			RootName = "Root",
			RootAttachment = "FollowPoint",
			AllowedJointClasses = { "Weld", "WeldConstraint" }, -- to be revisited if pets get a skeleton (Motor6D)
			MinParts = 1,
			TargetPartsMax = 20, -- target 1-20
			MaxParts = 30,
			MaxHeight = 4.0,
			MaxAcross = 4.0,
			MaxEmitters = 1,
			TargetEmitterRate = 4, -- target 4-8 particles per second for the whole pet
			MaxEmitterRate = 8,
			MaxLights = 1, -- 0-1
			ExpectedCount = 100, -- species in the LIBRARY. This is not how many pets are active at once.
		},
	},

	-- Runtime budgets: how much may be ACTIVE at once. Separate from the per-asset limits above.
	-- Status PROPOSAL. No game system enforces these and no pet system exists.
	-- Basis for the animated-model numbers: the DisplayAnimator stress test of 2026-12-06
	-- (Documentation/DUMBBELLS_V2.md section 10.4): about 0.04-0.07 ms of script time per simulated
	-- 12-part model per Heartbeat on a render-throttled Studio client. Frame rate itself is NOT measured.
	ActiveBudgets = {
		Status = "PROPOSAL",
		PerPlayer = {
			FollowingPets = 3, -- pets walking with the player
			FarmDisplayPets = 5, -- pets shown on the player's farm platforms
			ActivePets = 8, -- FollowingPets + FarmDisplayPets
		},
		PerServer = {
			Players = 5, -- GameConfig.MaxPlayers
			ActivePets = 40, -- PerPlayer.ActivePets x Players
		},
		PerClient = {
			AnimatedModelsTarget = 25, -- tag-animated models inside the cull distance at once
			AnimatedModelsMax = 50, -- above this the animator must be grouped or simplified first
		},
		VFX = { -- totals, all asset families together
			EmitterRatePerPlayer = 104, -- 1 held item (40) + 8 pets x 8
			EmitterRatePerServer = 520, -- x 5 players; eggs being hatched are extra and short-lived
			LightsPerPlayer = 4, -- held item 2 + at most 2 pet lights lit at once
			LightsPerServer = 20,
		},
	},
}

return Config