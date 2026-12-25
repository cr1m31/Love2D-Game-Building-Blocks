local playerMod = {}

local tilesModule = require("tiles")

local player = {
  x = 100,
  y = 100,
  width = 30,
  height = 45,
  speed = 200,
  gravity = 200,
  velocity = {
    x = 0,
    y = 0,
  },
  jumpForce = 210,
}

function playerJump()
  player.velocity.y = - player.jumpForce
end

function addGravity(dt)
  -- IMPORTANT !!
  -- do not assign a constant to velocity but rather alter its value
  -- this will add acceleration (gravitational acceleration)
  -- and let us detect velocity before collision happens
  player.velocity.y = player.velocity.y + player.gravity * dt
end

function checkCollisions(aa, bb)
  return aa.x + aa.width > bb.x and
    aa.x < bb.x + bb.width and
    aa.y + aa.height > bb.y and
    aa.y < bb.y + bb.height
end

local tilesImport = {}

function movePlayer(dt)
  local oldPlayerX = player.x
  local oldPlayerY = player.y -- to remove after acceleration implemented and tile snapping
  
  if love.keyboard.isDown("a") then
    player.x = player.x - player.speed * dt -- constant velocity, speed
  end
  
  if love.keyboard.isDown("d") then
    player.x = player.x + player.speed * dt
  end
  
  -- check horizontal collisions after moving it horizontally
  for i, tile in ipairs(tilesImport) do
    if checkCollisions(player, tile) then
      player.x = oldPlayerX
    end
  end
  
  -- add force to push or pull object before moving it
  addGravity(dt) -- exactly before moving player pos vertically
  
  player.y = player.y + player.velocity.y * dt
  
  -- check vertical collisions after moving player vertically
  for i, tile in ipairs(tilesImport) do
    if checkCollisions(player, tile) then
      
      player.velocity.y = 0
      
      player.y = oldPlayerY
    end
  end
  
end

function playerMod.load()
  tilesImport = tilesModule.getTiles()
end

function playerMod.update(dt)
  
  
  movePlayer(dt)
end

function playerMod.draw()
  love.graphics.rectangle("line", player.x, player.y, player.width, player.height)
  
  -- debug forces
  love.graphics.print("y vel : " .. player.velocity.y, 200, 100)
end

function playerMod.handleKeypressed(key)
  if key == "space" then
    playerJump()
  end
end

return playerMod