local playerModule = {}

local player = {
  x = 100,
  y = 100,
  width = 30,
  height = 50,
  speed = 200,
  velocity = {x = 0, y = 0},
  gravity = 106.8,
  jumpForce = 2820
}

local coyoteGauge = 0.0
local coyoteTimeFill = 1.0
local platform = {
  x = 100,
  y = 400,
  width  = 700,
  height = 20,
}

local wall = {
  x = 0,
  y = 200,
  width  = 20,
  height = 250,
}

local ceiling = {
  x = 150,
  y = 300,
  width  = 600,
  height = 20,
}

local tiles = {}

function collisionCheck(aa, bb)
  return aa.x + aa.width > bb.x and
    aa.x < bb.x + bb.width and
    aa.y + aa.height > bb.y and
    aa.y < bb.y + bb.height
end

function addGravity()
  -- !! important to modify velocity instead of assigning a constant to it for sake of velocity detection in tiles collisions !!
  player.velocity.y =  player.velocity.y + player.gravity
end

function limitMaxSpeedDown(maxSpeedDown)
  if player.velocity.y >= maxSpeedDown then
    player.velocity.y = maxSpeedDown
  end
end

function limitMaxSpeedUp(maxSpeedUp)
  if player.velocity.y < maxSpeedUp then
    player.velocity.y = maxSpeedUp
  end

end

function movePlayer(dt)
  local oldX = player.x
  local oldY = player.y
  
  if love.keyboard.isDown("a") then
    player.x = player.x - player.speed * dt
  end
  
  if love.keyboard.isDown("d") then
    player.x = player.x + player.speed * dt
  end
  
  -- horizontal collision check
  for _, tile in ipairs(tiles) do
    if collisionCheck(player, tile) then
      player.x = oldX
      break
    end
  end
  
  addGravity() -- !! must run before updating player.y so ground collision detects contact and resets velocity.y !!
  
  player.y = player.y + player.velocity.y * dt
  
  -- vertical collision check
  for _, tile in ipairs(tiles) do
    if collisionCheck(player, tile) then
      if player.velocity.y < 0 then -- hit the ceiling
        player.y = tile.y + tile.height
        player.velocity.y = 0
        break
      elseif player.velocity.y >= 0 then -- hit the floor
        player.y = oldY
        player.velocity.y = 0
        
        coyoteGauge = coyoteTimeFill
        break
      end
    else
       -- important to also check coyote gauge meter here
       -- if no vertical collision then check gauge and diminish it
        if coyoteGauge > 0 then
          coyoteGauge = coyoteGauge - dt
        elseif coyoteGauge <= 0 then -- if gauge is less or equal to zero set it to zero while no collision only to prevent value fluctuation
          coyoteGauge = 0
        end
        
    end
  end
  
  limitMaxSpeedDown(80)
  
  limitMaxSpeedUp(-1220) -- !! WARNING must be a negative value otherwise this parameter value will replace gravity forever !!
end

function playerJump()
  if coyoteGauge > 0 then
    player.velocity.y = - player.jumpForce -- set jump as a constant
  end
  
  coyoteGauge = 0
end

function playerModule.load()
  table.insert(tiles, 1, platform)
  table.insert(tiles, 2, wall)
  table.insert(tiles, 3, ceiling)
end

function playerModule.update(dt)
  movePlayer(dt)
end

function playerModule.draw()
  for _, tile in ipairs(tiles) do
    love.graphics.rectangle("line", tile.x, tile.y, tile.width, tile.height)
  end
  love.graphics.rectangle("line", player.x, player.y, player.width, player.height)
  love.graphics.print("vel y : " .. player.velocity.y, 300, 300)
  
  -- display gauge
  love.graphics.print("gauge : " .. coyoteGauge, 300, 400)
end

function love.keypressed(key, scan, isrepeat)
  if key == "space" then
    playerJump()
  end
  
  if key == "r" then
    player.x = 100
    player.y = 100
  end
end

return playerModule