local stepup_range = 0.658
local stepup_offset = 0.2
local stepup_players = {}

local function below_pos(playerid)
	local x, y, z = player.get_pos(playerid)
	return math.floor(x), math.ceil(y-1.93), math.floor(z) -- 1.93 = player height
end

local function step_calc(playerid)
	local bx, by, bz = below_pos(playerid) -- cords of block below player
	
	if not block.is_solid_at(bx, by, bz) or (block.is_solid_at(bx, by+3, bz)) then
		return -- must be solid below player and not solid above to work
	end

	local x, y, z = player.get_pos(playerid)
    local xpos, xneg = x % 1.0, x % -1.0 * -1
    local zpos, zneg = z % 1.0, z % -1.0 * -1
    -- print("xpos:", xpos, "xneg:", xneg, "zpos:", zpos, "zneg:", zneg, "shit:", x*(-1) % 1.0)
    if xpos > stepup_range then -- X++
		if block.is_solid_at(bx+1, by+1, bz) and not block.is_solid_at(bx+1, by+2, bz) and not block.is_solid_at(bx+1, by+3, bz) then
			player.set_pos(playerid, x+stepup_offset, y+1, z)
		end
	elseif xneg > stepup_range then -- X--
		if block.is_solid_at(bx-1, by+1, bz) and not block.is_solid_at(bx-1, by+2, bz) and not block.is_solid_at(bx-1, by+3, bz) then
			player.set_pos(playerid, x-stepup_offset, y+1, z)
		end
	elseif zpos > stepup_range then -- Z++
		if block.is_solid_at(bx, by+1, bz+1) and not block.is_solid_at(bx, by+2, bz+1) and not block.is_solid_at(bx, by+3, bz+1) then
			player.set_pos(playerid, x, y+1, z+stepup_offset)
		end
	elseif zneg > stepup_range then -- Z--
		if block.is_solid_at(bx, by+1, bz-1) and not block.is_solid_at(bx, by+2, bz-1) and not block.is_solid_at(bx, by+3, bz-1) then
			player.set_pos(playerid, x, y+1, z-stepup_offset)
		end
	end
end

function on_world_open()
	console.add_command(
    "stepup mode:[on|off] playerid:sel=$player",
    "Enable StepUp (syntax: stepup [on|off])",
    function (args, kwargs)
		local mode, playerid = unpack(args)
		if mode == "on" then
			stepup_players[playerid] = true
		else
			stepup_players[playerid] = false
    	end
        console.log("[StepUp] is", mode, "for current player")
    end, false
	)
end

function on_player_tick(playerid, tps)
	if tps / 4 then
		if stepup_players[playerid] == true then
			step_calc(playerid)
		end
	end
end