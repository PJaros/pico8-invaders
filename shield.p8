pico-8 cartridge // http://www.pico-8.com
version 33
__lua__

function alt_init()
  local a_2 = a_class.a_types[2]
  a_class.ax,a_class.ay = player.x,player.y-30
  add(alien, a_class:new{spr={10,11}, points=a_2.points, x=0, y=-10, col=col_free})
  a_class.update_boundary()
  a_class.update_lowest()
  -- local v = a_lowest[1]
  -- ashot_class.add{x=v.x+a_class.ax+3, y=v.y+a_class.ay+3} -- alien shot
end

function alt_update()
  local v = a_lowest[1]
  if (time > 49) return
  if (time % 10 == 0) ashot_class.add{x=v.x+a_class.ax+3, y=v.y+a_class.ay+3} -- alien shot
  ashot_class.update()
  update_shot_ground_hit()
  update_ashot_shield()
end

function add_init()
end

function add_draw()
  -- cursor(0, 0)
  -- print("f_min: "..f_min)
end

-- f_min = 0
function update_ashot_shield()
  foreach(ashots, function(a)
    foreach(shield_class.shields, function(s) 
      if (((s.x <= a.x and a.x <= s.x+s.w)
            or (s.x <= a.x+1 and a.x+1 <= s.x+s.w))
          and ((s.y <= a.y and a.y <= s.y+s.h)
            or (s.y <= a.y+a.size-1 and a.y+a.size-1 <= s.y+s.h))) then
        local found = -1
        local s_x = a.x-s.x
        local s_y = a.y+a.size-s.y-1
        for y=0,s_y do
          if (s:get(s_x, y) ~= 0 or
              s:get(s_x+1, y) ~= 0) then
            found = y
            break
          end
        end
        if (found == -1) return
        local wipe_st = found
        local wipe_end = found+4
        if (wipe_st < 0) wipe_y = 0
        if (wipe_end > s.h-1) wipe_end = s.h-1
        for w_y=wipe_st,wipe_end do
          s:set(s_x, w_y, 0)
          s:set(s_x+1, w_y, 0)
          local r = rnd({-1,0,0,0,0,2})
          if (r ~= 0) s:set(s_x+r, w_y, 0)
        end
        del(ashots, a)
      end
    end)
  end)
end

function add_draw_proto()
  -- draw with line prototype
  local height = 15 -- height = 16 pixels
  local w = 20      -- width  = 21 pixels
  local mid = w/2
  local notch = 0
  for n=0,w do
    local top = 0
    if (n <= 3)   top=4-n   -- corner = 3 steps
    if (n >= w-3) top=4-(w-n)
    local d_mid = abs(n - mid)
    local buldge = 0
    if (d_mid == 3) then buldge=3
    elseif (d_mid <= 2) then buldge=4 
    end
    -- if (n == mid) then notch=3 else notch=0 end
    local gap = 15
    line(base.x+n, base.y-gap-height-1+top, base.x+n, base.y-gap-1+notch-buldge, 3)
    -- line(n, top, n, height+notch-buldge, 3)
  end
  -- add_draw_spr()
end

#include inv.p8
-- debug = true
__gfx__
00000000000c00000000000000000000000000000000000008000080aaaaaaaa0000000000000000e000000e0000000008000080000000000000000000000000
00000000000c0000000000000000e0000000000a0e0000e088888888aaaaaaaa00000000000000000e0000e00e0000e088888888000000000000000000000000
00700700000c0000000000000000e000000000aae0eeee0e80088008aaaaaaaa000000000000000000eeee00e0eeee0e80088008000000000000000000000000
00077000000c000000000000000e000000aaaaaae0eeee0e88888888aaaaaaaa000000000000000000eeee00e0eeee0e88888888000000000000000000000000
000770000ccccc000e000000000eee00aaaaaaaa0e0ee0e088888888aaaaaaaa00000000000000000e0ee0e00e0ee0e088888888000000000000000000000000
00700700ccccccc0e0000ee00000eee0aaaaaaaa0eeeeee000800800aaaaaaaa00000000000000000eeeeee00eeeeee000800800000000000000000000000000
00000000ccccccc0eee0eee0e00eeee00aaaaaaa0e0000e008000080aaaaaaaa0000000000000000e000000e0e0000e008000080000000000000000000000000
000000000ccccc000eeeee000eeeee000000aaaa00e00e0080000008aaaaaaaa00000000000000000e0000e000e00e0080000008000000000000000000000000
