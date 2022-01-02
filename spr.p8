pico-8 cartridge // http://www.pico-8.com
version 33
__lua__

spr_class = {
  row=64,
  gap_h=4,
  new=function(self,o)
    -- spridx, w, h, c
    o = o or {}
    o.spridx = o.spridx or 16
    o.w = o.w or 8
    o.h = o.h or 8
    o.c = o.c or 7
    local r_idx = o.spridx / 16
    local c_idx = o.spridx % 16
    o.start = o.start or 8*spr_class.row+(c_idx*4)
    o.set=function(self, x, y, c)
      if (x >= self.w or x < 0) return
      if (y >= self.h or y < 0) return
      local x_d=x/2
      local x_r=x%2
      local pos = self.start+x_d+(y*spr_class.row)
      local val = peek(pos)
      if x_r == 1 then 
        local m_val = band(val,0x0f)
        poke(pos, bor((c << 4), m_val))
      else
        local m_val = band(val,0xf0)
        poke(pos, bor(c, m_val))
      end
    end
    o.get=function(self, x, y)
      if (x >= self.w or x < 0) return 0
      if (y >= self.h or y < 0) return 0
      local x_d=x/2
      local x_r=x%2
      local pos = self.start+x_d+(y*spr_class.row)
      local val = peek(pos)
      if x_r == 0 then 
        return band(val,0x0f)
      else
        return band(val,0xf0) >> 4
      end
    end
    o.draw=function(self)
      spr(self.spridx,self.x,self.y,self.w/8,self.h/8)
      if (debug) rect(self.x, self.y,self.x+self.w-1,self.y+self.h,9)
    end
    -- oo stuff
    setmetatable(o, self)
    self.__index = self
    return o
  end
  -- draw=function(self)
  --   foreach(spr_class.shields,function(s) s:draw() end)
  -- end
}

spr1 = spr_class:new{spridx=16,x=0,y=0}
spr2 = spr_class:new{spridx=17,x=8,y=8}
spr3 = spr_class:new{spridx=32,x=16,y=16}
-- spr4 = spr_class:new{spridx=17,x=8,y=8}
function _init()
  for i=0,8 do spr1:set(i, 1, 1) end
  for i=0,10 do spr1:set(1, i, 1) end
end

function _draw()
  cls()
  spr1:draw()
  spr2:draw()
  spr3:draw()
  -- spr4:draw()
  cursor(0, 64)
  print(spr1:get(-1,0)..spr1:get(-1,1)..spr1:get(-1,3)..spr1:get(-1,4))
  print(spr1:get(0,0)..spr1:get(0,1)..spr1:get(0,3)..spr1:get(0,4))
  print(spr1:get(1,0)..spr1:get(1,1)..spr1:get(1,3)..spr1:get(1,4))
end

-- function alt_init()
-- end
-- function alt_update(state, time)
-- end
-- function alt_draw()
-- end
-- #include inv.p8