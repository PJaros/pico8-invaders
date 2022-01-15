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
    o.draw=function(self, color)
      local c = self:corner()
      rect(c.x0,c.y0,c.x1,c.y1,color)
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
box2 = box_class:new{x=8,y=0,w=5,h=15}

function overlap(ca, cb)
  return {x0=max(ca.x0, cb.x0),
          x1=min(ca.x1, cb.x1),
          y0=max(ca.y0, cb.y0),
          y1=min(ca.y1, cb.y1)}
end 

function do_touch(ca, cb)
  local o = overlap(ca,cb)
  return o.x0<=o.x1 and o.y0<=o.y1
end

function _init()
end

function _draw()
  cls()
  local c = 7
  local ca,cb = box1:corner(),box2:corner()
  local o = overlap(ca,cb)
  local do_overlap = (o.x0<=o.x1 and o.y0<=o.y1)
  if (do_overlap) c = 8
  box1:draw(c)
  box2:draw(c)
  if (do_overlap) then 
    -- rectfill(o.x0,o.y0,o.x1,o.y1,14)
    for xn=o.x0,o.x1 do
      for yn=o.y0,o.y1 do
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