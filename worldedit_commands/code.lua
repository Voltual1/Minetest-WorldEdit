local S = minetest.get_translator("worldedit_commands")

local function check_region(name)
	return worldedit.volume(worldedit.pos1[name], worldedit.pos2[name])
end


worldedit.register_command("lua", {
	params = "<code>",
	description = S("Executes <code> as a Lua chunk in the global namespace"),
	category = S("Code"),
	privs = {worldedit=true, server=true},
	parse = function(param)
		if param == "" then
			return false
		end
		return true, param
	end,
	func = function(name, param)
		-- shorthand like in the Lua interpreter
		if param:sub(1, 1) == "=" then
			param = "return " .. param:sub(2)
		end
		local err, ret = worldedit.lua(param, name)
		if err == nil then
			minetest.log("action", name .. " executed " .. param)
			if ret ~= "nil" then
				worldedit.player_notify(name, "code successfully executed, returned " .. ret, "info")
			else
				worldedit.player_notify(name, "code successfully executed", "ok")
			end
		else
			minetest.log("action", name .. " tried to execute " .. param)
			worldedit.player_notify(name, "code error: " .. err, "error")
		end
	end,
})

worldedit.register_command("runscript", {
	params = "<filename>",
	description = S("Executes a Lua script file located in (worldpath)/scripts/<filename>.lua"),
	category = S("Code"),
	privs = {worldedit=true, server=true},
	parse = function(param)
		if param == "" then
			return false
		end
		return true, param
	end,
	func = function(name, param)
		local script_name = param
		if not script_name:find("%.lua$") then
			script_name = script_name .. ".lua"
		end

		local script_path = minetest.get_worldpath() .. "/scripts/" .. script_name
		local file = io.open(script_path, "r")
		if not file then
			return false, S("Script not found at @1", script_path)
		end
		local content = file:read("*a")
		file:close()

		local player = minetest.get_player_by_name(name)
		local pos = player and vector.round(player:get_pos()) or vector.new(0, 0, 0)
		local pos1 = worldedit.pos1[name] or pos
		local pos2 = worldedit.pos2[name] or pos

		local chunk, load_err = loadstring(content, "@" .. script_name)
		if not chunk then
			return false, S("Script compile error: @1", load_err)
		end

		local env = setmetatable({
			name = name,
			player = player,
			pos = pos,
			pos1 = pos1,
			pos2 = pos2,
			origin = pos1,
			worldedit = worldedit,
			minetest = minetest,
			vector = vector,
		}, {__index = _G})

		if setfenv then
			setfenv(chunk, env)
		end

		local ok, run_err = pcall(chunk)
		if ok then
			worldedit.marker_update(name)
			return true, S("Script @1 executed successfully", script_name)
		else
			return false, S("Script execution error: @1", run_err)
		end
	end,
})

worldedit.register_command("luatransform", {
	params = "<code>",
	description = S("Executes <code> as a Lua chunk in the global namespace with the variable pos available, for each node in the current WorldEdit region"),
	category = S("Code"),
	privs = {worldedit=true, server=true},
	require_pos = 2,
	parse = function(param)
		return true, param
	end,
	nodes_needed = check_region,
	func = function(name, param)
		local err = worldedit.luatransform(worldedit.pos1[name], worldedit.pos2[name], param)
		if err then
			worldedit.player_notify(name, "code error: " .. err, "error")
			minetest.log("action", name.." tried to execute luatransform "..param)
		else
			worldedit.player_notify(name, "code successfully executed", "ok")
			minetest.log("action", name.." executed luatransform "..param)
		end
	end,
})