pico-8 cartridge // http://www.pico-8.com
version 33
__lua__

-- sprgen - generate spritesheet
-- by micahcowan
-- https://www.lexaloffle.com/bbs/?tid=30253

-- -- copy this function! --
-- setsprites fn
--  copy screen memory into
--  sprite sheets
function setsprites(
 x,y        -- where on the screen
                                 -- to start copy (x8)
                                
,w,h     -- size to copy (x8)
,idx     -- starting sprite idx
)
 x=flr(x) y=flr(y)
 w=flr(w) h=flr(h)
 idx=flr(idx)
 
 local gfx_end=0x2000
 local scr_start=0x6000
 local scr_end=scr_start+0x2000
 local rowlen=64 -- 128 px
 
 -- 8 pixels == 4 bytes
 local start=0x6000+x*4+y*8*rowlen
 local strip=w*4
 local numstr=h*8 -- 8 rows
 local ix=idx%16
 local iy=flr(idx/16)
 local dest=0+ix*4+iy*8*rowlen
 
 -- return on error
 if
     x<0 or x>15
  or y<0 or y>15
  or w<1 or x+w>16
  or h<1 or y+h>16
  or ix<0 or ix>15
  or iy<0 or iy>15
  or ix+w>16 or iy+h>16
 then return end
 
 while numstr>0 do
  memcpy(dest,start,strip)
  numstr-=1
  dest+=rowlen
  start+=rowlen
 end
end

-- ceiling function
function ceil(n)
 local x=n local f=flr(n)
 if (n~=f) x=f+1
 return x
end

-- calc the hypotenuse
function hypot(a,b)
 return sqrt(a*a + b*b)
end

-- replacement circfill fn,
-- more accurate
function circfill(x,y,r,c)
 -- determine whether to draw,
 -- based on _middle_ of pixels
 for i=flr(x-r)+0.5,ceil(x+r)-0.5 do
 for j=flr(y-r)+0.5,ceil(y+r)-0.5 do
  if (hypot(i-x,j-y) < r) then
   pset(i,j,c)
  end
 end
 end
end

-- black out the 2nd row sprites
-- (to prove that running this
-- program creates new sprites)
function clrspr()
 -- erase the sprite memory there:
 memset(0x200,0,0x200)
 -- write sprite memory ram
 -- to cartridge rom:
 cstore(0x0200, 0x0200, 0x0200)
end

cls()
r=3
-- generate 16 circle sprites
-- with a rotating "turret" line
for i=0,15 do
 x=i*8+4 y=4
 circfill(x,y,r,6)
 for xx=x-1,x do
 for yy=y-1,y do
 line(
  xx,yy,
  xx+r*-sin(i/16),
  yy+r*-cos(i/16),
  5
 )
 end
 end
end

setsprites(0,0,16,1,16)
-- cstore()

--move prompt after graphics:
cursor(0,32)
palt(0,false) --draw blk pxls

-- test-draw generated sprites
for s=16,32 do
spr(16+s%16,0,16)
flip()
end

print "sprites generated!"
print "type `clrspr()' at the prompt"
print "and then examine sprites,"
print "then run this program and"
print "examine them again!"
