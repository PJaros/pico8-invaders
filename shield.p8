pico-8 cartridge // http://www.pico-8.com
version 33
__lua__

shield = {}  
function alt_init()
  local x,y = base.x,base.y+base.h-30  -- gap to base 30
  local n,top,w = 0,y-15+4,20  -- height = 15
  local mid = w/2
  local notch = 0
  local buldge = 0
  while n <= w do
    column = {}
    -- line(x+n, y+notch-buldge, x+n, top, 3)
    -- pixel_line(x+n, y+notch-buldge, top)
    -- function pixel_line(x,y,my)
    --   for iy=my,y do pset(x,iy,7) end
    -- end
    for iy=buldge,y-top do 
      column[iy] = true
      -- pset(x,iy,7)
    end
    n += 1
    if (n <= 4) top -= 1   -- corner = 4 steps
    if (n > w-4) top += 1
    local d_mid = (abs(n - mid))
    if (d_mid == 3) then buldge=3
    elseif (d_mid <= 2) then buldge=4 
    else buldge=0 
    end
    -- if (n == mid) then notch=3 else notch=0 end
    shield[n] = column
  end
end

function add_init()
end

function add_draw()
  cursor(0, 0)
  print(tostring(shield))
  for x=0,21 do
    for y=0,15 do
      local column = shield[x]
      if (column ~= nil and column[y] ~= nil) pset(base.x+x, base.y-30-y, 7)
    end
  end
end

-- function add_draw_text()
--   cursor(0, 0)
--   print("hallo\nwelcome")
-- end

function add_draw_proto()
  -- draw with line and pixel prototype
  local x,y = base.x,base.y+base.h-30  -- gap to base 30
  local n,top,w = 0,y-15+4,20  -- height = 15
  local mid = w/2
  local notch = 0
  local buldge = 0
  while n <= w do
    line(x+n, y+notch-buldge, x+n, top, 3)
    pixel_line(x+n, y+notch-buldge, top)
    n += 1
    if (n <= 3) top -= 1   -- corner = 3 steps
    if (n > w-3) top += 1
    local d_mid = (abs(n - mid))
    if (d_mid == 3) then buldge=3
    elseif (d_mid <= 2) then buldge=4 
    else buldge=0 
    end
    -- if (n == mid) then notch=3 else notch=0 end
  end
end

function pixel_line(x,y,my)
  for iy=my,y do pset(x,iy,7) end
end

#include inv.p8

__gfx__
00000000000c00000000000000000000000000000000000008000080aaaaaaaa0000000000000000e000000e0000000008000080000000000000000000000000
00000000000c0000000000000000e0000000000a0e0000e088888888aaaaaaaa00000000000000000e0000e00e0000e088888888000000000000000000000000
00700700000c0000000000000000e000000000aae0eeee0e80088008aaaaaaaa000000000000000000eeee00e0eeee0e80088008000000000000000000000000
00077000000c000000000000000e000000aaaaaae0eeee0e88888888aaaaaaaa000000000000000000eeee00e0eeee0e88888888000000000000000000000000
000770000ccccc000e000000000eee00aaaaaaaa0e0ee0e088888888aaaaaaaa00000000000000000e0ee0e00e0ee0e088888888000000000000000000000000
00700700ccccccc0e0000ee00000eee0aaaaaaaa0eeeeee000800800aaaaaaaa00000000000000000eeeeee00eeeeee000800800000000000000000000000000
00000000ccccccc0eee0eee0e00eeee00aaaaaaa0e0000e008000080aaaaaaaa0000000000000000e000000e0e0000e008000080000000000000000000000000
000000000ccccc000eeeee000eeeee000000aaaa00e00e0080000008aaaaaaaa00000000000000000e0000e000e00e0080000008000000000000000000000000
