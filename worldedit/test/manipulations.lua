---------------------
local air = "air"
---------------------

worldedit.register_test("Manipulations")

worldedit.register_test("worldedit.set", function()
	local pos1, pos2 = area.get(3, 3, 3)
	local m = area.margin(1)

	local count = worldedit.set(pos1, pos2, testnode1)
	assert(count == 27)

	check.filled(pos1, pos2, testnode1)
	check.filled2(m, air)
end)

worldedit.register_test("worldedit.set_param2", function()
	local pos1, pos2 = area.get(3, 3, 3)
	local m = area.margin(1)

	worldedit.set(pos1, pos2, testnode1)
	local count = worldedit.set_param2(pos1, pos2, 13)
	assert(count == 27)

	for x = pos1.x, pos2.x do
	for y = pos1.y, pos2.y do
	for z = pos1.z, pos2.z do
		local node = minetest.get_node(vector.new(x, y, z))
		assert(node.name == testnode1)
		assert(node.param2 == 13)
	end
	end
	end

	check.filled2(m, air)
end)

worldedit.register_test("worldedit.set_with_param2", function()
	local pos1, pos2 = area.get(3, 3, 3)
	local m = area.margin(1)

	local count = worldedit.set_with_param2(pos1, pos2, testnode2, 42)
	assert(count == 27)

	for x = pos1.x, pos2.x do
	for y = pos1.y, pos2.y do
	for z = pos1.z, pos2.z do
		local node = minetest.get_node(vector.new(x, y, z))
		assert(node.name == testnode2)
		assert(node.param2 == 42)
	end
	end
	end

	check.filled2(m, air)
end)

worldedit.register_test("worldedit.replace", function()
	local pos1, pos2 = area.get(3, 3, 3)
	local m = area.margin(1)

	worldedit.set(pos1, pos2, testnode1)
	local count = worldedit.replace(pos1, pos2, testnode1, testnode2)
	assert(count == 27)

	check.filled(pos1, pos2, testnode2)
	check.filled2(m, air)
end)

worldedit.register_test("worldedit.ruin_area", function()
	local pos1, pos2 = area.get(3, 3, 3)

	worldedit.set(pos1, pos2, testnode1)
	local count = worldedit.ruin_area(pos1, pos2, 0.5, false)
	assert(count >= 0)
end)