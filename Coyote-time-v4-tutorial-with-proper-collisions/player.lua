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
local coyoteTimeFill = 0.4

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
  -- need to add acceleration which is modifying velocity in order to detect ceiling or floor collisions by checking velocity sign
  -- !! important to modify velocity instead of assigning a constant to it for sake of velocity detection in tiles collisions !!
    -- otherwise velocity will be instant and player will traverse tiles without collision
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
  
  -- !! must run before updating player.y (y = y + velocity times dt) 
    -- so ground collision detects contact and resets velocity.y !!
    -- otherwise velocity will vary and change depending on different tiles in the tiles list
  -- if you add gravity after updating, moving player.y it will also screw player falling speed
  addGravity()
  
  player.y = player.y + player.velocity.y * dt
  
  local isGrounded = false
  -- vertical collision check
  for _, tile in ipairs(tiles) do
    if collisionCheck(player, tile) then
      -- velocity with acceleration lets you check if player is moving up or down
      if player.velocity.y < 0 then -- hit the ceiling
        player.y = tile.y + tile.height
        player.velocity.y = 0
        break
      elseif player.velocity.y >= 0 then -- hit the floor
        player.y = oldY
        player.velocity.y = 0
        
        -- check if grounded here for all tiles to keep coyote time reaction outside of the for loop
        isGrounded = true
        break
      end
    end
  end
  
  if isGrounded then -- get is grouded out of the for loop to avoid filling the gauge for every tile in the list
    coyoteGauge = coyoteTimeFill
    
  -- important to also check coyote gauge meter here
  elseif coyoteGauge > 0 then
    coyoteGauge = coyoteGauge - dt
  end
  
  
  limitMaxSpeedDown(80)
  
  limitMaxSpeedUp(-1220) -- !! WARNING must be a negative value otherwise this parameter value will replace gravity forever !!
end

function playerJump()
  if coyoteGauge > 0 then -- check if coyote gauge is not empty before to allow jumping
    player.velocity.y = - player.jumpForce -- set jump as a constant but velocity.y has acceleration so it will not stay constant in the end
  end
  
  coyoteGauge = 0 -- reset gauge after jump to avoid multiple jumps and only allow coyote jump when falling from a platform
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
