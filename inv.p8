pico-8 cartridge // http://www.pico-8.com
version 18
__lua__
-- box
bx,by=16,128-16-1
bw,bh=128-bx*2,10
-- player
x,y = (128-7)/2,by-8
-- boundary
bmin,bmax=bx,bx+bw-5
-- shot: length, color, speed
slen,scol,sspeed=4,7,3
-- extra tank: first location, space, remaining
etx,esp,etn=bx+3,10,3
-- alien_step
as,atime,alen = 1,10,4
ax,ay = 0,0
axmin,axmax,aymax,aymin = 0,0,0,0
astate,adown,adowni = "right",0,1

debug=true

function _init()
  s = new_shot()
  time = 0
  init_alien()
end

function init_alien()
  alien = {}
  for row=0,4 do
    for col=0,6 do
      local xmin,xmax,ymin,ymax=col*14,col*14+7,row*11,row*11+7
      if (xmax > axmax) axmax = xmax
      if (ymax > aymax) aymax = ymax
      add(alien, {spr={2,3}, x=xmin,y=ymin})
    end
  end
end

function _update()
  time += 1
  if (btn(⬅️) and x>bmin) x-=1
  if (btn(➡️) and x<bmax) x+=1
  if (btn(🅾️) and not s.vis) then
    s.vis,s.x,s.y = true,x+3,y
  end

  update_shot()
  update_alien()
end

function _draw()
  cls()
  draw_box()
  draw_extra()
  draw_shot()
  draw_tank()
  draw_alien()
end

function draw_tank() spr(1,x,y) end
function draw_box() rect(bx,by,bx+bw,by+bh,12) end
function draw_extra()
  for n=1,etn do
    spr(1, etx+(n-1)*esp, by+2)
  end
end
function draw_alien()
  if (debug) rect(axmin+ax,aymin+ay,axmax+ax,aymax+ay)
  foreach(alien, function(a) spr(a.spr[as],a.x+ax,a.y+ay) end)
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
      if (axmin+ax-alen < 0) then
        astate,adown = "right",adowni
      else
        ax -= alen
      end
    end
    if (adown > 0) then
      ay += alen
      adown-= 1
    end
  end
end
function new_shot() return {x=x,y=y,vis=false} end
function draw_shot()
  if s.vis then
    line(s.x,s.y,s.x,s.y+slen,scol)
  end
end
function update_shot()
  if (not s.vis) return
  if s.y > -slen then
    s.y -= sspeed
  else
    s.vis = false
  end
end

--[[
todo:
- enemy beeing killed
- enemy shooting back
- shields
- shields collision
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
00010000060500705007050090500b050090500605009000000000200000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
