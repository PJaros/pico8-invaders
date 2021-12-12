pico-8 cartridge // http://www.pico-8.com
version 33
__lua__

function set(x,y,c)
  local row=64
  local start=8*row -- zweite Sprite-Reihe
  local x_d=x/2
  local x_r=x%2
  local pos = start+x_d+(y*row)
  local val = peek(pos)
  if x_r == 1 then 
    local m_val = band(val,0x0f)
    poke(pos, bor((c << 4), m_val))
  else
    local m_val = band(val,0xf0)
    poke(pos, bor(c, m_val))
  end
end

function get(x,y)
  local row=64
  local start=8*row -- zweite Sprite-Reihe
  local x_d=x/2
  local x_r=x%2
  local pos = start+x_d+(y*row)
  local val = peek(pos)
  if x_r == 1 then 
    return band(val,0x0f)
  else
    return band(val,0xf0) >> 4
  end
end

function alt_init() 
  local x,y = base.x,base.y+base.h-30  -- gap to base 30
  local n,top,w = 0,y-15+4,20  -- height = 15
  local mid = w/2
  local notch = 0
  local buldge = 0
  while n <= w do
    for iy=buldge,y-top do
      set(n,15-iy,7)
    end
    n += 1
    if (n <= 4) top -= 1   -- corner = 4 steps
    if (n > w-4) top += 1
    local d_mid = (abs(n - mid))
    if (d_mid == 3) then buldge=3
    elseif (d_mid <= 2) then buldge=4 
    else buldge=0 
    end
  end
end

function add_draw()
  spr(16,base.x, base.y-30,21/8,17/8)
end

function add_draw_proto()
  -- draw with line prototype
  local x,y = base.x,base.y+base.h-30  -- gap to base 30
  local n,top,w = 0,y-15+4,20  -- height = 15
  local mid = w/2
  local notch = 0
  local buldge = 0
  while n <= w do
    line(x+n, y+notch-buldge, x+n, top, 3)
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
