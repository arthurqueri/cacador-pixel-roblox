--!strict
-- Format.luau (Shared)
-- Formatação de números exibidos ao jogador: 999, 1.2K, 3.4M, 5.6B, 7.8T...

local Format = {}

local SUFFIXES = { "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

function Format.number(value: number): string
	if value ~= value then -- NaN
		return "0"
	end
	if value == math.huge then
		return "∞"
	elseif value == -math.huge then
		return "-∞"
	end
	local sign = ""
	if value < 0 then
		sign = "-"
		value = -value
	end
	if value < 1000 then
		return sign .. tostring(math.floor(value))
	end
	local tier = math.floor(math.log(value, 10) / 3)
	if tier > #SUFFIXES then
		tier = #SUFFIXES
	end
	local scaled = value / (10 ^ (tier * 3))
	-- 3 dígitos significativos: 1.23K / 12.3K / 123K
	local text: string
	if scaled >= 100 then
		text = string.format("%.0f", scaled)
	elseif scaled >= 10 then
		text = string.format("%.1f", scaled)
	else
		text = string.format("%.2f", scaled)
	end
	-- remove zeros à direita desnecessários (1.20K -> 1.2K, 1.00K -> 1K)
	text = string.gsub(text, "(%.%d-)0+$", "%1")
	text = string.gsub(text, "%.$", "")
	return sign .. text .. SUFFIXES[tier]
end

-- Tempo legível para ganhos offline / timers: "2h 15min", "45min", "30s"
function Format.duration(totalSeconds: number): string
	local seconds = math.max(0, math.floor(totalSeconds))
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	if hours > 0 then
		return hours .. "h " .. minutes .. "min"
	elseif minutes > 0 then
		return minutes .. "min"
	end
	return seconds .. "s"
end

return Format
