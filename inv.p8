pico-8 cartridge // http://www.pico-8.com
version 18
__lua__
-- box
bx,by=16,128-16-1
bw,bh=128-bx*2,10
-- player
x,y = flr((128-7)/2),by-8
-- boundary
bmin,bmax=bx,bx+bw-5
-- shot: length, color, speed
slen,scol,sspeed=4,7,5
-- extra tank: first location, space, remaining
etx,esp,etn=bx+3,10,3
-- alien_step
default_atime,default_alen = 10,2
as,atime,alen = 1,default_atime,default_alen
ax,ay = 0,0
axmin,axmax,aymax,aymin = 0,0,0,0
astate,adown,adowni,adown_len = "right",0,2,3
col_free,col_touch = 3,10
a_shot,a_shot_size,a_shot_speed,a_shot_col = {},6,3,7
a_lowest = {}
-- game_state
state="fight"
-- debug
debug,debug_shot=false,false


function _init()
  s = new_shot()
  time = 0
  init_alien()
  init_a_boundary()
  init_a_lowest()
end
function init_alien()
  alien = {}
  for row=0,4 do
    for col=0,6 do
      add(alien, {spr={2,3}, x=col*14,y=row*11,col=col_free})
    end
  end
end
function init_a_boundary()
  if (#alien == 0) then
    axmin,axmax,aymax,aymin = 0,0,0,0
  else
    axmin,aymin,axmax,aymax = alien[1].x,alien[1].y,alien[1].x+7,alien[1].y+7
    for am in all(alien) do
      local xmin,ymin,xmax,ymax=am.x,am.y,am.x+7,am.y+7
      if (xmin < axmin) axmin = xmin
      if (ymin < aymin) aymin = ymin
      if (xmax > axmax) axmax = xmax
      if (ymax > aymax) aymax = ymax
    end
  end
end
function init_a_lowest()
  local column = {}
  a_lowest = {}
  if (#alien == 0) return
  for a in all(alien) do
    if (column[a.x] == nil or column[a.x].y < a.y) column[a.x] = a
  end
  for _,v in pairs(column) do
    add(a_lowest, v)
  end
end

function _update()
  time += 1
  if (btn(⬅️) and x>bmin) x-=1
  if (btn(➡️) and x<bmax) x+=1
  if (btn(🅾️) and not s.vis) then
    s.vis,s.x,s.y = true,x+3,y
  end

  if (state ~= "stop") then
    update_shot()
    update_move_a_shot()
  end
  if (state=="fight") then
    update_aline_speed()
    update_alien()
    detect_shot_ground_hit()
    detect_shot_shot_hit()
    detect_shot_tank_hit()
    detect_alien_hit()
    update_generate_a_shot()
  end
end

function _draw()
  cls()
  draw_extra()
  draw_shot()
  if (debug_shot) then
    draw_shot2()
    draw_shot3()
  end
  draw_tank()
  draw_alien_shot()
  draw_alien()
  draw_box()
end
function draw_tank() spr(1,x,y) end
function draw_box() rect(bx,by,bx+bw,by+bh,12) end
function draw_extra()
  for n=1,etn do
    spr(1, etx+(n-1)*esp, by+2)
  end
end
function draw_alien_shot()
  for as in all(a_shot) do
    for i=0,a_shot_size-1 do
      pset(as.x+((as.y+i)%2), as.y+i, a_shot_col)
    end
  end
end
function draw_alien()
  if (debug) rect(axmin+ax,aymin+ay,axmax+ax,aymax+ay, 7)
  if (debug) foreach(alien, function(a) rect(a.x+ax,a.y+ay,a.x+ax+7,a.y+ay+7, a.col) end)
  if (debug) foreach(a_lowest, function(a) rect(a.x+ax,a.y+ay,a.x+ax+7,a.y+ay+7, 9) end)
  foreach(alien, function(a) spr(a.spr[as],a.x+ax,a.y+ay) end)
end

function update_aline_speed()
  if (15 > #alien and #alien > 5) atime = 5
  if (5 >= #alien and #alien > 3) atime = 4
  if (3 == #alien) atime,alen = 3,3
  if (2 == #alien) atime,alen = 2,4
  if (1 == #alien) atime,alen = 1,4
  if (0 == #alien) atime,alen = default_atime,default_alen
end
function update_alien()
  if (time % atime == 0) then
    if (as == 1) as = 2 else as = 1
    if (astate == "right" and adown == 0) then
      if (axmax+ax+alen > 128) then
        astate,adown = "left",adowni
      else
        ax += alen
      end
    elseif (astate == "left" and adown == 0) then
      if (axmin+ax-alen+1 < 0) then
        astate,adown = "right",adowni
      else
        ax -= alen
      end
    end
    if (adown > 0) then
      ay += adown_len
      adown-= 1
    end
  end
end
function update_move_a_shot()
  foreach(a_shot, function(a) a.y += a_shot_speed end)
end
function update_generate_a_shot()
  if (#a_lowest == 0) return
  if (rnd(1) > 0.05) return
  local k = flr(rnd(#a_lowest)+1)
  local v = a_lowest[k]
  add(a_shot, {x=v.x+ax+3, y=v.y+ay+3})
  draw_shot()
  -- state="stop"
end

function detect_alien_hit()
  local does_touch = false
  if (s.vis == false) return
  for a in all(alien) do
    if ((ax+a.x <= s.x and s.x <= ax+a.x+8)
        and ((ay+a.y <= s.y and s.y <= ay+a.y+8)
         or  (ay+a.y <= s.y+slen and s.y+slen <= ay+a.y+8)))
    then
       does_touch = true
       if (not debug) then
         del(alien, a)
         s.vis = false
       end
       if (debug) a.col = col_touch
       if (#alien == 0) state="mid"
       init_a_lowest()
       init_a_boundary()
       if (not debug) return
    elseif (debug) then
      a.col = col_free
    end
  end
end
function detect_shot_ground_hit()
  foreach(a_shot, function(a)
    if (bx <= a.x+1 and a.x <= bx+bw) then
      if (a.y+a_shot_size-1 >= by) del(a_shot, a)
    else
      if (a.y+a_shot_size-1 >= 128) del(a_shot, a)
    end
  end)
end
function detect_shot_shot_hit()
  foreach(a_shot, function(as)
    if (as.x == s.x or as.x+1 == s.x) then
      if ((as.y+a_shot_size >= s.y+slen and as.y+a_shot_size <= s.y+slen)
          and (as.y >= s.y and as.y+a_shot_size <= s.y)) then
        printh("killyou!")
        del(a_shot, as)
        s.vis = false
      end
    end
  end)
end
function detect_shot_tank_hit()
  foreach(a_shot, function(as)
    if ((as.x >= x and as.x <= x+7) or
        (as.x+1 >= x and as.x+1 <= x+7))
    then
      if ((as.y+a_shot_size >= y and as.y+a_shot_size <= y+8)
          or (as.y >= y and as.y <= y+8)) then
        printh("killyou!")
        del(a_shot, as)
        state="killyou"
      end
    end
  end)
end
function new_shot() return {x=x,y=y,vis=false} end
function draw_shot() if (s.vis) line(s.x,s.y,s.x,s.y+slen,scol) end
function draw_shot2()
  if (s.vis) then
    line(0,s.y,128,s.y,8)
    line(0,s.y+slen,128,s.y+slen,10)
  end
end
function draw_shot3()
  foreach(a_shot, function(as)
    line(as.x,0,as.x,128,14)
    line(as.x+1,0,as.x+1,128,15)
    line(0,as.y,128,as.y,8)
    line(0,as.y+a_shot_size,128,as.y+a_shot_size,10)
  end)
end
function update_shot()
  if (not s.vis) return
  if s.y > -slen then
    s.y -= sspeed
  else
    s.vis = false
  end
end

function tostring(any)
  if (type(any)~="table") return tostr(any)
  local str = "{"
  for k,v in pairs(any) do
    if (str~="{") str=str..","
    str=str..tostring(k).."="..tostring(v)
  end
  return str.."}"
end

--[[
todo:
- tank replacement
- shields
- shields collision
. sound steps, shot
- extra_tank replacement
]]
__gfx__
00000000000c00008000000800000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000c00000800008008000080000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700000c00000088880080888808000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00077000000c00000088880080888808000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000770000ccccc000808808008088080000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700ccccccc00888888008888880000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000ccccccc08000000808000080000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000000000ccccc000800008000800800000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__sfx__
010f0000040200602007020080200a0200c0200f0201002011020130201402016020180201a0201c0201f020210202302026020280202a0202c0202f02031020330203402036020380203a0203c0203e0203f020
000100000605008050090500810006500035000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
