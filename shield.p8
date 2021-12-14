pico-8 cartridge // http://www.pico-8.com
version 33
__lua__

shield_class = {
  shields = {},
  row=64,
  gap_h=10,
  init=function()
    shield_class.add({spridx=16,x=base.x+shield_class.gap_h,y=base.y-15-16,w=21,h=16})
    shield_class.add({spridx=19,x=base.x+base.w-21-shield_class.gap_h,y=base.y-15-16,w=21,h=16})
  end,
  add=function(val) 
    add(shield_class.shields, shield_class:new(val))
  end,
  new=function(self,o)
    -- spridx, w, h, c
    o = o or {}
    o.spridx = o.spridx or 16
    o.w = o.w or 8
    o.h = o.h or 8
    o.c = o.c or 7
    local r_idx = o.spridx / 16
    local c_idx = o.spridx % 16
    o.start = o.start or 8*shield_class.row+(c_idx*4)
    o.set=function(self, x, y, c)
      local x_d=x/2
      local x_r=x%2
      local pos = self.start+x_d+(y*shield_class.row)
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
      local x_d=x/2
      local x_r=x%2
      local pos = self.start+x_d+(y*row)
      local val = peek(pos)
      if x_r == 1 then 
        return band(val,0x0f)
      else
        return band(val,0xf0) >> 4
      end
    end
    o.draw=function(self)
      spr(self.spridx,self.x,self.y,self.w/8,self.h/8)
      if (debug) rect(self.x, self.y,self.x+self.w-1,self.y+self.h,9)
    end
    -- create shield sprite
    local height = 15 -- height = 16 pixels
    local w = 20      -- width = 21 pixels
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
      for y=top,height+notch-buldge do
        o:set(n,y,o.c)
      end
    end
    -- oo stuff
    setmetatable(o, self)
    self.__index = self
    return o
  end,
  draw=function(self)
    foreach(shield_class.shields,function(s) s:draw() end)
end}

function add_init()
  shield_class.init()
end

function add_draw()
  shield_class.draw()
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
debug = true
__gfx__
00000000000c00000000000000000000000000000000000008000080aaaaaaaa0000000000000000e000000e0000000008000080000000000000000000000000
00000000000c0000000000000000e0000000000a0e0000e088888888aaaaaaaa00000000000000000e0000e00e0000e088888888000000000000000000000000
00700700000c0000000000000000e000000000aae0eeee0e80088008aaaaaaaa000000000000000000eeee00e0eeee0e80088008000000000000000000000000
00077000000c000000000000000e000000aaaaaae0eeee0e88888888aaaaaaaa000000000000000000eeee00e0eeee0e88888888000000000000000000000000
000770000ccccc000e000000000eee00aaaaaaaa0e0ee0e088888888aaaaaaaa00000000000000000e0ee0e00e0ee0e088888888000000000000000000000000
00700700ccccccc0e0000ee00000eee0aaaaaaaa0eeeeee000800800aaaaaaaa00000000000000000eeeeee00eeeeee000800800000000000000000000000000
00000000ccccccc0eee0eee0e00eeee00aaaaaaa0e0000e008000080aaaaaaaa0000000000000000e000000e0e0000e008000080000000000000000000000000
000000000ccccc000eeeee000eeeee000000aaaa00e00e0080000008aaaaaaaa00000000000000000e0000e000e00e0080000008000000000000000000000000
