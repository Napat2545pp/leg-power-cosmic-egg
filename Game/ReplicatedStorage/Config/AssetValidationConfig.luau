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

		Egg = {
			Status = "PROPOSAL", -- no egg exists; do not treat as a tested budget
			RootName = "Shell",
			RootAttachment = "HatchPoint",
			MinParts = 8,
			MaxParts = 90,
			MaxHeight = 5.0,
			MaxAcross = 4.0,
			MaxEmitters = 3,
			MaxEmitterRate = 30,
			MaxLights = 1,
			ExpectedCount = 12,
		},

		Pet = {
			Status = "PROPOSAL", -- no pet exists; 100+ species are planned, so the per-pet budget is tight
			RootName = "Root",
			RootAttachment = "FollowPoint",
			MinParts = 6,
			MaxParts = 60,
			MaxHeight = 4.0,
			MaxAcross = 4.0,
			MaxEmitters = 2,
			MaxEmitterRate = 16,
			MaxLights = 1,
			ExpectedCount = 100,
		},
	},
}

return Config
