--!strict
-- Places to live, and the colours you can buy. Positions in metres.
export type Home = { name: string, price: number, text: string, x: number, z: number, yaw: number, y: number?, style: number }
local homes: { [string]: Home } = {
	hut = { name = "Beach hut", price = 400, text = "On the sand by the promenade.", x = -212, z = 1046.4, yaw = 0, style = 8 },
	cabin = { name = "Lake cabin", price = 1400, text = "Wake up beside the Frozen Lake.", x = 640 + math.sin(1.2) * 6.4, z = -640 + math.cos(1.2) * 6.4, yaw = 1.2, style = 13 },
	pent = { name = "Skyline penthouse", price = 4500, text = "The top of the tower. Parachute not included.", x = -37, z = -42, yaw = 0, y = 134, style = 24 },
}
return {
	homes = homes,
	order = { "hut", "cabin", "pent" },
	colours = {
		{ "Coral", 0xf2745a },
		{ "Mustard", 0xf2b53b },
		{ "Teal", 0x36a398 },
		{ "Blue", 0x3f7fd0 },
		{ "Plum", 0x7c4c7d },
		{ "Red", 0xe2483d },
		{ "Cream", 0xf8e6c6 },
		{ "Ink", 0x3a3350 },
	} :: { { any } },
	-- what can be painted, and the price. "top" and "legs" are your clothes.
	paint = {
		top = { "Shirt", 20 },
		legs = { "Trousers", 20 },
		bike = { "Bicycle", 30 },
		bmx = { "BMX", 30 },
		moto = { "Motorcycle", 45 },
		car = { "Car", 60 },
		truck = { "Truck", 70 },
		boat = { "Motorboat", 70 },
		plane = { "Plane", 90 },
	} :: { [string]: { any } },
	dyes = { "top", "legs", "bike", "bmx", "moto", "car", "truck", "boat", "plane" },
	BAG = 6, -- how much food you can carry
}
