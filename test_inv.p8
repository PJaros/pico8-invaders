pico-8 cartridge // http://www.pico-8.com
version 33
__lua__

test_proc = 5

function alt_init()
  local a_2 = a_class.a_types[2]
  if (test_proc == 1) then
    a_class.ax,a_class.ay = player.x,player.y-30
    add(alien, a_class:new{spr={10,11}, points=a_2.points, x=0, y=0, col=col_free})
    a_class.update_boundary()
    a_class.update_lowest()
    local v = a_lowest[1]
    ashot_class.add{x=v.x+a_class.ax+3, y=v.y+a_class.ay+3} -- alien shot
    pshot.vis,pshot.x,pshot.y = true,player.x+3,player.y -- tank shoot
  elseif (test_proc == 2) then
    a_class.ax,a_class.ay = player.x,player.y-30
    add(alien, a_class:new{spr={10,11}, points=a_2.points, x=-4, y=0, col=col_free})
    a_class.update_boundary()
    a_class.update_lowest()
    local v = a_lowest[1]
    pshot.vis,pshot.x,pshot.y = true,player.x+3,player.y -- tank shoot
  elseif (test_proc == 3) then
    a_class.ax,a_class.ay = player.x,player.y-30
    add(alien, a_class:new{spr={10,11}, points=a_2.points, x=4-7, y=0, col=col_free})
    a_class.update_boundary()
    a_class.update_lowest()
    local v = a_lowest[1]
    pshot.vis,pshot.x,pshot.y = true,player.x+3,player.y -- tank shoot
  elseif (test_proc == 4) then
    a_class.ax,a_class.ay = player.x,player.y-30
    add(alien, a_class:new{spr={10,11}, points=a_2.points, x=0, y=0, col=col_free})
    a_class.update_boundary()
    a_class.update_lowest()
    local v = a_lowest[1]
    ashot_class.add{x=v.x+a_class.ax+3, y=v.y+a_class.ay+3} -- alien shot
  elseif (test_proc == 5) then
  elseif (test_proc == 6) then
    bship = {x=mid_x, y=0, vis=true}
    pshot.vis,pshot.x,pshot.y = true,player.x+3,player.y -- tank shoot
    -- a_class.setup()
    -- a_class.update_boundary()
    -- a_class.update_lowest()
  elseif (test_proc == 7) then
    shield_class.add({spridx=22,x=base.x+base.w-21-shield_class.gap_h,y=base.y-15-16,w=21,h=16})
    a_class.ax,a_class.ay = player.x,player.y-22
    add(alien, a_class:new{spr={10,11}, points=a_2.points, x=0, y=0, col=col_free})
    a_class.update_boundary()
    a_class.update_lowest()
    a_class.update_speed()
  end
end

function alt_update(state, time)
  if (test_proc == 1 and time < 5) then
    std_test_update()
  elseif (test_proc == 2 and time < 6) then
    std_test_update()
  elseif (test_proc == 3 and time < 6) then
    std_test_update()
  elseif (test_proc == 4 and time < 8) then
    std_test_update()
  elseif (test_proc == 5) then
  elseif (test_proc == 6) then
    pshot:update()
    update_bonus_hit()
    ascore_class.update()
  elseif (test_proc == 7 and time < 30) then
    std_test_update()
    a_class.update_alien()
    update_alien_shield_touch()
  end
end

function std_test_update()
    pshot:update()
    ashot_class.update()
    update_shot_shot_hit()
    update_shot_tank_hit()
    update_alien_hit()
end

if (test_proc == 5) then
  alt_draw = function()
    cls()
    cursor(0,64)
    for i=0,9 do
      print("i: "..tostr(i)..", points: "..tostr(calc_points({5, 10, 15}, i, 1)))
    end
  end
end

if (test_proc == 6) then
  add_draw = function()
    draw_bonus_ship()
  end
end

#include inv.p8
-- debug=true
__gfx__
00000000000c00000000000000000000000000000000000008000080aaaaaaaa0000000000000000e000000e0000000008000080000000000000000000000000
00000000000c0000000000000000e0000000000a0e0000e088888888aaaaaaaa00000000000000000e0000e00e0000e088888888000000000000000000000000
00700700000c0000000000000000e000000000aae0eeee0e80088008aaaaaaaa000000000000000000eeee00e0eeee0e80088008000000000000000000000000
00077000000c000000000000000e000000aaaaaae0eeee0e88888888aaaaaaaa000000000000000000eeee00e0eeee0e88888888000000000000000000000000
000770000ccccc000e000000000eee00aaaaaaaa0e0ee0e088888888aaaaaaaa00000000000000000e0ee0e00e0ee0e088888888000000000000000000000000
00700700ccccccc0e0000ee00000eee0aaaaaaaa0eeeeee000800800aaaaaaaa00000000000000000eeeeee00eeeeee000800800000000000000000000000000
00000000ccccccc0eee0eee0e00eeee00aaaaaaa0e0000e008000080aaaaaaaa0000000000000000e000000e0e0000e008000080000000000000000000000000
000000000ccccc000eeeee000eeeee000000aaaa00e00e0080000008aaaaaaaa00000000000000000e0000e000e00e0080000008000000000000000000000000
