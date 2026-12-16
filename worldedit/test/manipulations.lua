local pos1 = vector.new(0, 0, 0)
local pos2 = vector.new(2, 2, 2)

-- test worldedit.set
local count = worldedit.set(pos1, pos2, "default:stone")
assert(count == 27)
for x = 0, 2 do
for y = 0, 2 do
for z = 0, 2 do
	local node = minetest.get_node(vector.new(x, y, z))
	assert(node.name == "default:stone")
end
end
end

-- test worldedit.set_param2
count = worldedit.set_param2(pos1, pos2, 13)
assert(count == 27)
for x = 0, 2 do
for y = 0, 2 do
for z = 0, 2 do
	local node = minetest.get_node(vector.new(x, y, z))
	assert(node.name == "default:stone")
	assert(node.param2 == 13)
end
end
end

-- test worldedit.set_with_param2
count = worldedit.set_with_param2(pos1, pos2, "default:glass", 42)
assert(count == 27)
for x = 0, 2 do
for y = 0, 2 do
for z = 0, 2 do
	local node = minetest.get_node(vector.new(x, y, z))
	assert(node.name == "default:glass")
	assert(node.param2 == 42)
end
end
end

-- test worldedit.replace
count = worldedit.replace(pos1, pos2, "default:glass", "default:dirt")
assert(count == 27)
for x = 0, 2 do
for y = 0, 2 do
for z = 0, 2 do
	local node = minetest.get_node(vector.new(x, y, z))
	assert(node.name == "default:dirt")
end
end
end

-- test worldedit.ruin_area
count = worldedit.ruin_area(pos1, pos2, 0.5, false)
assert(count > 0)

-- reset test area
worldedit.set(pos1, pos2, "air")