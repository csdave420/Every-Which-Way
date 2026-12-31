--!nonstrict
local Season = {}
Season.YR = { k = 1, w = { [0] = 0, 1, 0, 0 } }
function Season.winter()
	return Season.YR.k == 3
end
return Season
