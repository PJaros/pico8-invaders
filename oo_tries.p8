pico-8 cartridge // http://www.pico-8.com
version 33
__lua__
base_class = {
all = "text",
col = {},
print = function() foreach(base_class.col, function(c) c:print() end) end,
add = function(val) add(base_class.col, base_class:new(val)) end,
new = function(self, o)
  o = o or {}
  o.x=o.x or 0
  o.y=o.y or 0
  o.print=function(self)
    print("x: "..self.x..", y: "..self.x..", all: "..base_class.all)
  end
  setmetatable(o, self)
  self.__index = self
  return o
end}
base1 = base_class:new()
base1:print()
base_class.all = "new text"
base2 = base_class:new{x=2, y=3}
base2:print()

base_class.add{x=10, y=11}
base_class.add{x=20, y=21}
base_class.print()

