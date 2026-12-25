local tilesMod = {}

local wallTile = {
  x = 0,
  y = 200,
  width = 10,
  height = 150,
}

local lowerTile = {
  x = 100,
  y = 300,
  width = love.graphics.getWidth() - 100,
  height = 10,
}

local upperTile = {
  x = 150,
  y = 200,
  width = love.graphics.getWidth() - 150,
  height = 10,
}

local tiles = {}

function tilesMod.load()
  table.insert(tiles, 1, wallTile)
  table.insert(tiles, 2, lowerTile)
  table.insert(tiles, 3, upperTile)
end

function tilesMod.getTiles()
  return tiles
end


function tilesMod.draw()
  for i, tile in ipairs(tiles) do
    love.graphics.rectangle("line", tile.x, tile.y, tile.width, tile.height)
  end
end

return tilesMod