--!strict
-- 1234 -> "1.23K", 1.5e15 -> "1.5Qa". Truncates (never rounds up) so a value is never shown as more than it is.

local NumberFormat = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

function NumberFormat.Short(value: number): string
	if value ~= value then
		return "0"
	end
	local sign = if value < 0 then "-" else ""
	value = math.abs(value)
	if value < 1000 then
		return sign .. tostring(math.floor(value))
	end
	local tier = math.floor(math.log10(value) / 3)
	if tier >= #SUFFIXES then
		return sign .. string.format("%.2e", value)
	end
	local scaled = value / 10 ^ (tier * 3)
	if scaled >= 1000 then -- log10 edge case just below a power of 1000
		tier += 1
		scaled /= 1000
	end
	local truncated = math.floor(scaled * 100) / 100
	local text = string.format("%.2f", truncated):gsub("%.?0+$", "")
	return sign .. text .. SUFFIXES[tier + 1]
end

function NumberFormat.Commas(value: number): string
	local text = tostring(math.floor(math.abs(value)))
	local out = text:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if out:sub(1, 1) == "," then
		out = out:sub(2)
	end
	return (if value < 0 then "-" else "") .. out
end

return NumberFormat
