pico-8 cartridge // http://www.pico-8.com
version 33
__lua__

function tostring(any)
  if (type(any)~="table") return tostr(any)
  local str = "{"
  for k,v in pairs(any) do
    if (str~="{") str=str..","
    str=str..tostring(k).."="..tostring(v)
  end
  return str.."}"
end

base_class = {new = function(self, val)
  val = val or {}
  self.x = val.x or 0
  self.t = {}
  for n=1,2 do
    local e = n * 10
    add(self.t, e)
    -- print(e)
  end
  return self
end}

b = base_class:new({x=10})
print(b.x)
c = base_class:new()
print(c.x)
printh(tostring(c))
