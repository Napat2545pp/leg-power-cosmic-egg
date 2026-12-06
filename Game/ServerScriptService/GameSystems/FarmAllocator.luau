--!strict
-- Pure bookkeeping for "N plots, one owner each". No instances, so it can be unit-tested.

local FarmAllocator = {}
FarmAllocator.__index = FarmAllocator

export type FarmAllocator = typeof(setmetatable(
	{} :: { count: number, ownerByFarm: { [number]: number }, farmByOwner: { [number]: number } },
	FarmAllocator
))

function FarmAllocator.new(count: number): FarmAllocator
	return setmetatable({ count = count, ownerByFarm = {}, farmByOwner = {} }, FarmAllocator)
end

-- Returns the farm index, or nil when every farm is taken. Idempotent per user.
function FarmAllocator.Assign(self: FarmAllocator, userId: number): number?
	local existing = self.farmByOwner[userId]
	if existing then
		return existing
	end
	for index = 1, self.count do
		if self.ownerByFarm[index] == nil then
			self.ownerByFarm[index] = userId
			self.farmByOwner[userId] = index
			return index
		end
	end
	return nil
end

function FarmAllocator.Release(self: FarmAllocator, userId: number): number?
	local index = self.farmByOwner[userId]
	if index then
		self.farmByOwner[userId] = nil
		self.ownerByFarm[index] = nil
	end
	return index
end

function FarmAllocator.GetFarm(self: FarmAllocator, userId: number): number?
	return self.farmByOwner[userId]
end

function FarmAllocator.GetOwner(self: FarmAllocator, index: number): number?
	return self.ownerByFarm[index]
end

function FarmAllocator.FreeCount(self: FarmAllocator): number
	local free = 0
	for index = 1, self.count do
		if self.ownerByFarm[index] == nil then
			free += 1
		end
	end
	return free
end

return FarmAllocator
