pico-8 cartridge // http://www.pico-8.com
version 33
__lua__

box_class = {
  new=function(self,o)
    -- x,y,w,h
    o = o or {}
    o.x = o.x or 0
    o.y = o.y or 0
    o.w = o.w or 8
    o.h = o.h or 8
    o.draw=function(self, c)
      c = c or 7
      rect(self.x,self.y,self.x+self.w-1,self.y+self.h-1,c)
    end
    o.corner=function(self)
      -- corners
      return {x0=self.x,         y0=self.y,
              x1=self.x+self.w-1,y1=self.y+self.h-1}
    end
    -- oo stuff
    setmetatable(o, self)
    self.__index = self
    return o  
  end
}

box1 = box_class:new{x=8,y=8,w=10,h=9}
box2 = box_class:new{x=8,y=0,w=5,h=6}

function do_touch(ca, cb)
  return (((ca.x0 <= cb.x0 and cb.x0 <= ca.x1)
        or (ca.x0 <= cb.x1 and cb.x1 <= ca.x1))
      and ((ca.y0 <= cb.y0 and cb.y0 <= ca.y1)
        or (ca.y0 <= cb.y1 and cb.y1 <= ca.y1)))
    or   (((cb.x0 <= ca.x0 and ca.x0 <= cb.x1)
        or (cb.x0 <= ca.x1 and ca.x1 <= cb.x1))
      and ((cb.y0 <= ca.y0 and ca.y0 <= cb.y1)
        or (cb.y0 <= ca.y1 and ca.y1 <= cb.y1)))
end

function _init()
end

function _draw()
  cls()
  local c = 7
  local ca,cb = box1:corner(),box2:corner()
  -- if do_touch(ca, cb) then c = 8 end
  if do_touch(cb, ca) then c = 8 end
  box1:draw(c)
  box2:draw(c)
  local x0 = max(ca.x0, cb.x0)
  local x1 = min(ca.x1, cb.x1)
  local y0 = max(ca.y0, cb.y0)
  local y1 = min(ca.y1, cb.y1)
  if do_touch(ca, cb) then 
    -- rectfill(x0,y0,x1,y1,14)
    for xn=x0,x1 do
      for yn=y0,y1 do
        pset(xn,yn,13)
      end
    end
  end
  cursor(0, 64)
  print(tostring(ca).."\n"..tostring(cb), 14)
  -- print(spr1:get(-1,0)..spr1:get(-1,1)..spr1:get(-1,3)..spr1:get(-1,4))
end

function _update()
  if (btn(0)) box2.x -=1
  if (btn(1)) box2.x +=1
  if (btn(2)) box2.y -=1
  if (btn(3)) box2.y +=1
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