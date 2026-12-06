--!strict
-- Per-player, per-action token bucket. Every remote handler calls Check first.

local RateLimiter = {}

type Bucket = { tokens: number, last: number }
local buckets: { [Player]: { [string]: Bucket } } = {}

function RateLimiter.Check(player: Player, action: string, burst: number, perSecond: number): boolean
	local now = os.clock()
	local playerBuckets = buckets[player]
	if not playerBuckets then
		playerBuckets = {}
		buckets[player] = playerBuckets
	end
	local bucket = playerBuckets[action]
	if not bucket then
		bucket = { tokens = burst, last = now }
		playerBuckets[action] = bucket
	end
	bucket.tokens = math.min(burst, bucket.tokens + (now - bucket.last) * perSecond)
	bucket.last = now
	if bucket.tokens < 1 then
		return false
	end
	bucket.tokens -= 1
	return true
end

function RateLimiter.Clear(player: Player)
	buckets[player] = nil
end

return RateLimiter
