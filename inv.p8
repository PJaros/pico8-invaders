alien pico-8 cartridge // http://www.pico-8.com
version 33
__lua__
-- general
mid_x = flr((128-7)/2)
--score
score_col = 7
-- box
base_class = {new = function(self, o)
  local mid_x = flr((128-7)/2)-1
  local gap   = 16
  local y_pos = 128-gap-1
  o = o or {}
  o.x=gap       o.y=y_pos
  o.w=128-gap*2 o.h=10
  o.min=o.x-1
  o.max=o.x+o.w-5
  o.lift={x=mid_x, y=y_pos, l=8}
  o.top= {x=mid_x, y=y_pos, l=8}
  o.draw=function(self)
    rect(self.x, self.y, self.x+self.w, self.y+self.h, 12)
    if (self.lift.y ~= self.y) then
      line(self.top.x, self.top.y,  self.top.x+self.top.l, self.top.y,  0)
      line(self.lift.x,self.lift.y, self.lift.x+self.top.l,self.lift.y, 12)
    end
  end
  setmetatable(o, self)
  self.__index = self
  return o
end}
base = base_class:new()
sprite_class = {new = function(self, o)
  -- x, y, spr, flip
  -- lua OOP see https://www.lua.org/pil/16.1.html
  o = o or {}   -- create object if user does not provide one
  o.flip=o.flip or false
  o.draw=function(self)
    spr(self.spr, self.x, self.y, 1, 1, self.flip, false)
  end
  setmetatable(o, self)
  self.__index = self
  return o
end}

tanks_class = {new = function(self, o)
  o = o or {}
  o.etx = base.x+3
  o.elx = base.x+base.w-3-6
  o.esp = 10
  o.etn = 2
  o.extra_tank = {}
  o.moving = sprite_class:new{x=0,y=0,spr=2}
  o.broken_collect = {}
  for n=1,o.etn do
    add(o.extra_tank, sprite_class:new{x=o.etx+(n-1)*o.esp, y=base.y+2, spr=1})
  end
  o.draw = function(self)
    foreach(self.extra_tank, function(e) e:draw() end)
    if (state=="killyou") self.moving:draw()
    foreach(self.broken_collect, function(b) b:draw() end)
  end
  o.update = function(self)
    if (state_k == "to_mid") then
      if (abs(self.moving.x - mid_x) < broken_speed) then
        self.moving.x = mid_x
        state_k = "to_box"
      elseif (self.moving.x > mid_x) then self.moving.x -= broken_speed
      else self.moving.x += broken_speed end
    elseif (state_k == "to_box") then
      if (abs(self.moving.y - (base.y+2)) < broken_speed) then
        self.moving.y = base.y+2
        base.lift.y = self.moving.y+8
        state_k = "to_junk_yard"
      else
        self.moving.y += broken_speed
        base.lift.y = self.moving.y+8
      end
    elseif (state_k == "to_junk_yard") then
      local max_x = self.elx-(#self.broken_collect*self.esp)
      if (abs(self.moving.x - max_x) < broken_speed) then
        self.moving.x = max_x
        local b = sprite_class:new{x=self.moving.x, y=self.moving.y, spr=self.moving.spr, flip=self.moving.flip}
        add(self.broken_collect, b)
        local len_et = #self.extra_tank
        local n_et = self.extra_tank[len_et]
        if (len_et == 0) then
          state_k, state = "", "game_over"
        else
          state_k = "fetch_new_to_mid"
          self.moving = sprite_class:new{x=n_et.x, y=n_et.y, spr=1}
          del(self.extra_tank, n_et)
        end
      else
        self.moving.x += broken_speed
      end
    elseif (state_k == "fetch_new_to_mid") then
      if (abs(self.moving.x - mid_x) < broken_speed) then
        self.moving.x = mid_x
        state_k = "push_new_to_top"
      else self.moving.x += broken_speed end
    elseif (state_k == "push_new_to_top") then
      if (abs(self.moving.y - (base.y-8)) < broken_speed) then
        self.moving = sprite_class:new{x=0,y=0,spr=2}
        state, state_k = "fight", ""
        player.x, player.y = mid_x, base.y-8
      else
        self.moving.y -= broken_speed
        base.lift.y = self.moving.y+8
      end
    end
  end
  setmetatable(o, self)
  self.__index = self
  return o
end}
tanks = tanks_class:new()

ashots = {}
ashot_class = {
  size=6, speed=3, color=7,
  add=function(val)
    add(ashots, ashot_class:new(val))
  end,
  update=function() foreach(ashots, function(a) 
    a:update() 
  end) end,
  draw=function() foreach(ashots, function(a)
    a:draw()
  end) end,
  new=function(self, o)
    -- x, y
    o = o or {}
    o.size=ashot_class.size
    o.draw=function(self) 
      for i=0,self.size-1 do
        pset(self.x+((self.y+i)%2), self.y+i, ashot_class.color)
      end
    end
    o.update=function(self)
      self.y += ashot_class.speed
    end
    setmetatable(o, self)
    self.__index = self
    return o
end}

pshot_class={
  len=4, color=7, speed=5,
  new=function(self, o)
    -- x, y, vis
    if (not o) stop("need parameters to create pshot")
    o.len = pshot_class.len
    o.update=function(self)
      if (not self.vis) return
      if self.y > -self.len then
        self.y -= pshot_class.speed
      else
        self.vis = false
      end
    end
    o.draw=function(self)
      if (self.vis) line(self.x,self.y,self.x,self.y+self.len,pshot_class.color)
    end
    setmetatable(o, self)
    self.__index = self
    return o
end}
pshot = pshot_class:new{x=0,y=0,vis=false}

ascore_class = {
  color=score_col,
  arr={},
  add=function(val)
    add(ascore_class.arr, ascore_class:new(val))
  end,
  update=function() foreach(ascore_class.arr, function(a) 
    a:update()
  end) end, 
  draw=function() foreach(ascore_class.arr, function(a) 
    a:draw()
  end) end,
  new=function(self, o)
    -- x, y, t, tik
    o = o or {}
    o.draw=function(self) 
      print(self.t, self.x, self.y, ascore_class.color)
    end
    o.update=function(self)
      if (self.tik <= 0) del(ascore_class.arr, self)
      self.tik -= 1    
    end
    setmetatable(o, self)
    self.__index = self
    return o
end}

default_atime,default_alen = 10,2
alien = {}
a_lowest = {}
a_class = {
  as=1, atime=default_atime, alen=default_alen,
  ax=0, ay=0,
  axmin=0, axmax=0, aymax=0, aymin=0,
  astate="right", adown=0, adowni=2, adown_len=3,
  a_types={{}, {len=0, points={5,10,15}, spr={10,11}}},
  setup=function()
    -- init_alien
    for row=0,4 do
      for col=0,6 do
        -- local a_2 = {len=0, points={5,10,15}, spr={10,11}}
        local a_2 = a_class.a_types[2]
        add(alien, a_class:new{spr=a_2.spr,points=a_2.points, x=col*14,y=row*11,col=col_free})
      end
    end
    a_class.update_boundary()
  end,
  draw=function()
    -- draw_alien
    if (debug) rect(a_class.axmin+a_class.ax,a_class.aymin+a_class.ay,a_class.axmax+a_class.ax,a_class.aymax+a_class.ay, 7)
    if (debug) foreach(alien, function(a) rect(a.x+a_class.ax,a.y+a_class.ay,a.x+a_class.ax+7,a.y+a_class.ay+7, a.col) end)
    if (debug) foreach(a_lowest, function(a) rect(a.x+a_class.ax,a.y+a_class.ay,a.x+a_class.ax+7,a.y+a_class.ay+7, 9) end)
    foreach(alien, function(a) a:draw() end)
  end,
  update_boundary=function()
    -- init_a_boundary
    if (#alien == 0) then
      a_class.axmin,a_class.axmax,a_class.aymax,a_class.aymin = 0,0,0,0
    else
      a_class.axmin,a_class.aymin,a_class.axmax,a_class.aymax = alien[1].x,alien[1].y,alien[1].x+7,alien[1].y+7
      for am in all(alien) do
        local xmin,ymin,xmax,ymax=am.x,am.y,am.x+7,am.y+7
        if (xmin < a_class.axmin) a_class.axmin = xmin
        if (ymin < a_class.aymin) a_class.aymin = ymin
        if (xmax > a_class.axmax) a_class.axmax = xmax
        if (ymax > a_class.aymax) a_class.aymax = ymax
      end
    end
  end,
  update_lowest=function()
    -- init_a_lowest
    local column={}
    a_lowest={}
    for a in all(alien) do
      if (column[a.x] == nil or column[a.x].y < a.y) column[a.x] = a
    end
    for _,v in pairs(column) do
      add(a_lowest, v)
    end
  end,
  update_speed=function()
    -- update_aline_speed
    if (15 > #alien and #alien > 5) a_class.atime = 5
    if (5 >= #alien and #alien > 3) a_class.atime = 4
    if (3 == #alien) a_class.atime,a_class.alen = 3,3
    if (2 == #alien) a_class.atime,a_class.alen = 2,4
    if (1 == #alien) a_class.atime,a_class.alen = 1,4
    if (0 == #alien) a_class.atime,a_class.alen = default_atime,default_alen
  end,
  update_alien=function()
    -- update_alien
    if (time % a_class.atime == 0) then
      if (a_class.as == 1) a_class.as = 2 else a_class.as = 1
      if (a_class.astate == "right" and a_class.adown == 0) then
        if (a_class.axmax+a_class.ax+a_class.alen > 128) then
          a_class.astate,a_class.adown = "left",a_class.adowni
        else
          a_class.ax += a_class.alen
        end
      elseif (a_class.astate == "left" and a_class.adown == 0) then
        if (a_class.axmin+a_class.ax-a_class.alen+1 < 0) then
          a_class.astate,a_class.adown = "right",a_class.adowni
        else
          a_class.ax -= a_class.alen
        end
      end
      if (a_class.adown > 0) then
        a_class.ay += a_class.adown_len
        a_class.adown-= 1
      end
    end
  end,
  update_generate_shot=function()
    -- update_generate_a_shot
    if (#a_lowest == 0) return
    if (rnd(1) > 0.05) return
    local k = flr(rnd(#a_lowest)+1)
    local v = a_lowest[k]
    ashot_class.add{x=v.x+a_class.ax+3, y=v.y+a_class.ay+3}
  end,
  new=function(self, o)
    -- x, y, col, len, spr{}, points{}
    o = o or {}
    o.draw=function(self) 
      spr(self.spr[a_class.as], self.x+a_class.ax, self.y+a_class.ay)
    end
    setmetatable(o, self)
    self.__index = self
    return o
  end}

shield_class = {
  shields = {},
  row=64,
  gap_h=4,
  init=function()
    shield_class.add({spridx=16,x=base.x+shield_class.gap_h,y=base.y-15-16,w=21,h=16})
    shield_class.add({spridx=19,x=64-(20/2),y=base.y-15-16,w=21,h=16})
    shield_class.add({spridx=22,x=base.x+base.w-21-shield_class.gap_h,y=base.y-15-16,w=21,h=16})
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
      if (x >= self.w or x < 0) return
      if (y >= self.h or y < 0) return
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
      if (x >= self.w or x < 0) return 0
      if (y >= self.h or y < 0) return 0
      local x_d=x/2
      local x_r=x%2
      local pos = self.start+x_d+(y*shield_class.row)
      local val = peek(pos)
      if x_r == 0 then 
        return band(val,0x0f)
      else
        return band(val,0xf0) >> 4
      end
    end
    o.corner=function(self)
      return {x0=self.x,y0=self.y,x1=self.x+self.w-1,y1=self.y+self.h-1}
    end
    o.draw=function(self)
      spr(self.spridx,self.x,self.y,self.w/8,self.h/8)
      local c = self:corner()
      if (debug) then 
        rect(c.x0,c.y0,c.x1,c.y1,9)
        local a = alien[1]
        local ca = {x0=a.x+a_class.ax,  y0=a.y+a_class.ay,
                    x1=a.x+a_class.ax+7,y1=a.y+a_class.ay+7}
        local bool = do_touch(c, ca)
        -- local bool = do_touch(ca, c)
        cursor(0, self.y-32)
        print(tostring(c).."\n"..tostring(ca).."\n"..tostr(bool))
      end
    end
    -- create shield sprite
    local height = 16 -- height = 16 pixels
    local w = 21      -- width  = 21 pixels
    local mid = flr(w/2)
    local notch = 0
    for n=0,w-1 do
      local top = 0
      if (n < 3)    top=3-n   -- corner = 3 steps
      if (n >= w-3) top=4-(w-n)
      local d_mid = abs(n - mid)
      local buldge = 0
      if (d_mid == 3) then buldge=3
      elseif (d_mid <= 2) then buldge=4 
      end
      -- if (n == mid) then notch=3 else notch=0 end
      for y=top,height+notch-buldge-1 do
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

-- player
player = sprite_class:new({spr=1, x=mid_x+1, y=base.y-8})
-- shot: length, color, speed
broken_speed = 1
col_free,col_touch = 3,10
point_tik = 8
-- bonus ship
bship = {x=0, y=0, vis=true}
--Score
score,highscore,score_width = 0,0,5
-- game_state
state,state_k,state_b="fight","",""
-- debug
debug,debug_shot=false,false
-- debug,debug_shot=true,false

function _init()
  time = 0
  cartdata("pi_invaders_1")
  highscore = dget(0)
  if (alt_init ~= nil) then
    alt_init()
    return
  else
    a_class.setup()
    a_class.update_boundary()
    a_class.update_lowest()
  end
  shield_class.init()
  if (add_init ~= nil) add_init()
end

function _update()
  time += 1
  if (alt_update ~= nil) then
    alt_update(state, time)
    return
  end

  if (state== "stop") then
  elseif (state=="fight") then
    update_read_keys()
    a_class.update_speed()
    a_class.update_alien()
    update_shot_tank_hit()
    a_class.update_generate_shot()
    update_std()
  elseif (state=="killyou") then
    tanks:update()
    update_std()
  elseif (state=="gameover") then
    update_std()
  end

  if (add_update ~= nil) add_update(state)
end
function update_std()
  pshot:update()
  ashot_class.update()
  update_shot_ground_hit()
  update_shot_shot_hit()
  update_alien_hit()
  ascore_class.update()
  update_pshot_shield_hit()
  update_ashot_shield()
  update_alien_shield_touch()
end

function update_read_keys()
  if (btn(⬅️) and player.x>base.min) player.x-=1
  if (btn(➡️) and player.x<base.max) player.x+=1
  if ((btn(🅾️) or btn(❎)) and not pshot.vis) then
    pshot.vis,pshot.x,pshot.y = true,player.x+3,player.y
  end
end

function _draw()
  if (alt_draw ~= nil) then
    alt_draw()
    return
  end

  cls()
  base:draw()
  tanks:draw()
  if (state!="killyou") then
    player:draw()
  end 
  pshot:draw()
  if (debug_shot) then
    draw_shot2()
    draw_shot3()
  end

  if (state=="game_over") then
    --nothing yet
  end

  ashot_class.draw()
  a_class.draw()
  ascore_class.draw()
  shield_class.draw()
  draw_score()
  if (add_draw ~= nil) add_draw()
end
function draw_bonus_ship()
  if (not bship.vis) return
  if (debug) rectfill(bship.x,bship.y,bship.x+14,bship.y+8,1)
  spr(4, bship.x, bship.y)
  spr(4, bship.x+7, bship.y, 1, 1, true, false)
  for i=0,flr(15/4) do
    if (i < 16) pset(bship.x+((time/4)%4)+(i*4), bship.y+5, 0)
  end
end

function fill_num(n,w)
  local str_n = tostr(n)
  for i=1,w-(#str_n) do
    str_n = "0"..str_n
  end
  return str_n
end
function draw_score()
  print("score "..fill_num(score, score_width).. "      highscore "..fill_num(highscore, score_width),0,128-5,score_col)
  print("",0,0)
end
function calc_points(points, sx, ax)
  local zones = {}
  for i = 1,#points*2 do
    if (i <= #points) then add(zones, points[i])
    else add(zones, points[#points-(i-#points)]) end
  end
  printh("sx - ax:"..tostr(sx - ax)..", ((sx - ax) / 8: "..tostr((sx - ax) / 8)..", flr(((sx - ax) / 8): "..tostr(flr(((sx - ax) / 8))))
  local zone = flr(((sx - ax) / 8) * #zones) + 1
  -- printh("zones: "..tostring(zones))
  return zones[zone]
end

function update_alien_hit()
  local does_touch = false
  if (pshot.vis == false) return
  for a in all(alien) do
    if ((a_class.ax+a.x <= pshot.x and pshot.x < a_class.ax+a.x+8)
        and ((a_class.ay+a.y <= pshot.y and pshot.y <= a_class.ay+a.y+8)
         or  (a_class.ay+a.y <= pshot.y+pshot.len and pshot.y+pshot.len <= a_class.ay+a.y+8)))
    then
      does_touch = true
      local points = a.points
      local zones = {}
      for i = 1,#points*2 do
        if (i <= #points) then add(zones, points[i])
        else add(zones, points[#points-(i-#points)]) end
      end
      local zone = flr(((pshot.x - (a_class.ax+a.x)) / 8) * #zones) + 1
      -- printh("zones: "..tostring(zones))
      local point = zones[zone]
      local i = (a_class.ax+a.x+(8/2)-((#tostr(point)*4)/2)) + 1
      local j = a_class.ay+a.y
      if (astate == "right") j += 1
      ascore_class.add{x=i, y=j, t=tostr(point), tik=point_tik}
      -- printh("point: "..tostr(point)..", i: "..i..", j: "..j)
      score += point
      if (highscore < score) then
        highscore = score
        dset(0, highscore)
      end
      -- if (not debug) then
      del(alien, a)
      pshot.vis = false
      -- ende
      if (debug) a.col = col_touch
      if (#alien == 0) state="mid"
      -- init_a_lowest()
      a_class.update_lowest()
      --  init_a_boundary()
      a_class.update_boundary()
      if (not debug) return
    elseif (debug) then
      a.col = col_free
    end
  end
end
function update_shot_ground_hit()
  foreach(ashots, function(a)
    if (base.x <= a.x+1 and a.x <= base.x+base.w) then
      if (a.y+a.size-1 >= base.y) del(ashots, a) -- printh("shot ground1")
    else
      if (a.y+a.size-1 >= 128) del(ashots, a) -- printh("shot ground2")
    end
  end)
end
function update_shot_shot_hit()
  if (not pshot.vis) return
  foreach(ashots, function(a)
    -- printh("a.x: "..a.x..", a.y: "..a.y..", x: "..x..", a.size: ".. a.size)
    -- printh(" s.x: "..pshot.x..",  s.y: "..pshot.y..", s.len: "..pshot.len)
    -- printh("a.y+a.size: "..a.y+a.size..", s.y+s.len: "..pshot.y+pshot.len)
    if (a.x == pshot.x or a.x+1 == pshot.x) then
      if ((a.y+a.size >= pshot.y and a.y+a.size <= pshot.y+pshot.len)
          or (a.y >= pshot.y and a.y+a.size <= pshot.y)) then
        -- printh("killshot!")
        del(ashots, a)
        pshot.vis = false
      end
    end
  end)
end
function update_shot_tank_hit()
  foreach(ashots, function(a)
    if ((a.x >= player.x and a.x <= player.x+7) or
        (a.x+1 >= player.x and a.x+1 <= player.x+7))
    then
      if ((a.y+a.size >= player.y+3 and a.y+a.size <= player.y+8)
          or (a.y >= player.y+3 and a.y <= player.y+8)) then
        del(ashots, a)
        if (#tanks.extra_tank == 0) then
          state = "gameover"
        else
          state,state_k="killyou","to_mid"
          local p = a.x-player.x
          tanks.moving = sprite_class:new{x=player.x, y=player.y, spr=3}
          if (2 <= p and p < 4) then
            tanks.moving.spr = 2
            if (rnd(1) < 0.5) tanks.moving.flip = true
          elseif (p >= 4) then tanks.moving.flip = true end
        -- printh("killyou!, p: "..p..", spr: "..tanks.moving.spr..", flip: "..tostr(tanks.moving. flip))
        end
      end
    end
  end)
end
function update_bonus_hit()
  if (not bship.vis) return
  if (debug) rectfill(bship.x,bship.y,bship.x+14,bship.y+8,1)
  if ((bship.x <= pshot.x and pshot.x < bship.x+14)
      and ((bship.y <= pshot.y and pshot.y <= bship.y+8)
       or  (bship.y <= pshot.y+pshot.len and pshot.y+pshot.len <= bship.y+8)))
  then
    bship.vis = False
    pshot.vis = False
    local point = 100
    local i = (bship.x+(16/2)-((#tostr(point)*4)/2))
    local j = bship.y
    ascore_class.add{x=i, y=j, t=tostr(point), tik=point_tik}
  end
end
function update_pshot_shield_hit()
  if (not pshot.vis) return
  foreach(shield_class.shields, function(s) 
    if ((s.x <= pshot.x and pshot.x <= s.x+s.w)
        and (s.y <= pshot.y and pshot.y <= s.y+s.h)) then
      local found = -1
      local s_x = pshot.x-s.x
      for y=s.y-pshot.y-pshot.len,s.h do 
        if (s:get(s_x, y) ~= 0) then
          found = max(found, y)
          f_min = found
        end
      end
      if (found > -1) then
        wipe_st = found-4
        if (wipe_st < 0) wipe_st = 0
        wipe_end = found
        for y=wipe_st,wipe_end do
          s:set(s_x, y, 0)
          s:set(s_x+rnd({-1,0,0,0,0,1}), y, 0)
        end
        pshot.vis = false
      end
    end
  end)
end
function update_ashot_shield()
  foreach(ashots, function(a)
    foreach(shield_class.shields, function(s)
      if (((s.x <= a.x and a.x <= s.x+s.w)
            or (s.x <= a.x+1 and a.x+1 <= s.x+s.w))
          and ((s.y <= a.y and a.y <= s.y+s.h)
            or (s.y <= a.y+a.size-1 and a.y+a.size-1 <= s.y+s.h))) then
        local found = -1
        local s_x = a.x-s.x
        local s_y = a.y+a.size-s.y-1
        for y=0,s_y do
          if (s:get(s_x, y) ~= 0 or
              s:get(s_x+1, y) ~= 0) then
            found = y
            break
          end
        end
        if (found == -1) return
        local wipe_st = found
        local wipe_end = found+4
        if (wipe_st < 0) wipe_y = 0
        if (wipe_end > s.h-1) wipe_end = s.h-1
        for w_y=wipe_st,wipe_end do
          s:set(s_x, w_y, 0)
          s:set(s_x+1, w_y, 0)
          local r = rnd({-1,0,0,0,0,2})
          if (r ~= 0) s:set(s_x+r, w_y, 0)
        end
        del(ashots, a)
      end
    end)
  end)
end
function update_alien_shield_touch()
  for a in all(alien) do
    -- if (debug) foreach(alien, function(a) rect(a.x+a_class.ax,a.y+a_class.ay,a.x+a_class.ax+7,a.y+a_class.ay+7, a.col) end)
    -- rect(a.x+a_class.ax,a.y+a_class.ay,a.x+a_class.ax+7,a.y+a_class.ay+7, a.col) end)
    local ca = {x0=a.x+a_class.ax,  y0=a.y+a_class.ay,
                x1=a.x+a_class.ax+7,y1=a.y+a_class.ay+7}
    for s in all(shield_class.shields) do
      local cb = s:corner()
      if (do_touch(ca, cb)) then
        -- hier die überlappenden Pixel im Shield löschen
        local x0 = max(ca.x0, cb.x0)
        local x1 = min(ca.x1, cb.x1)
        local y0 = max(ca.y0, cb.y0)
        local y1 = min(ca.y1, cb.y1)
        -- if (y0>y1) y0,y1 = y1,y0
        -- if (x0>x1) x0,x1 = x1,x0
        for xn=x0,x1 do
          for yn=y0,y1 do
            s:set(xn-s.x,yn-s.y,0)
          end
        end
      end
    end
  end
end

function do_touch(ca, cb)
  -- local ca,cb = box_a:corner(),box_b:corner()
  return (((ca.x0 <= cb.x0 and cb.x0 <= ca.x1)
        or (ca.x0 <= cb.x1 and cb.x1 <= ca.x1))
      and ((ca.y0 <= cb.y0 and cb.y0 <= ca.y1)
        or (ca.y0 <= cb.y1 and cb.y1 <= ca.y1)))
end

function draw_shot2()
  if (pshot.vis) then
    line(0,pshot.y,128,pshot.y,8)
    line(0,pshot.y+pshot.len,128,pshot.y+pshot.len,10)
  end
end
function draw_shot3()
  foreach(ashots, function(a)
    line(a.x,0,a.x,128,14)
    line(a.x+1,0,a.x+1,128,15)
    line(0,a.y,128,a.y,8)
    line(0,a.y+a.size,128,a.y+a.size,10)
  end)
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

__gfx__
00000000000c00000000000000000000000000000000000008000080aaaaaaaa0000000000000000e000000e0000000008000080000000000000000000000000
00000000000c0000000000000000e0000000000a0e0000e088888888aaaaaaaa00000000000000000e0000e00e0000e088888888000000000000000000000000
00700700000c0000000000000000e000000000aae0eeee0e80088008aaaaaaaa000000000000000000eeee00e0eeee0e80088008000000000000000000000000
00077000000c000000000000000e000000aaaaaae0eeee0e88888888aaaaaaaa000000000000000000eeee00e0eeee0e88888888000000000000000000000000
000770000ccccc000e000000000eee00aaaaaaaa0e0ee0e088888888aaaaaaaa00000000000000000e0ee0e00e0ee0e088888888000000000000000000000000
00700700ccccccc0e0000ee00000eee0aaaaaaaa0eeeeee000800800aaaaaaaa00000000000000000eeeeee00eeeeee000800800000000000000000000000000
00000000ccccccc0eee0eee0e00eeee00aaaaaaa0e0000e008000080aaaaaaaa0000000000000000e000000e0e0000e008000080000000000000000000000000
000000000ccccc000eeeee000eeeee000000aaaa00e00e0080000008aaaaaaaa00000000000000000e0000e000e00e0080000008000000000000000000000000
__label__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000080000008000000800000080000008000000800000080000008000000800000080000008000000800000000
00000000000000000000000000000000000000000008000080000000080000800000000800008000000008000080000000080000800000000800008000000000
00000000000000000000000000000000000000000000888800000000008888000000000088880000000000888800000000008888000000000088880000000000
00000000000000000000000000000000000000000000888800000000008888000000000088880000000000888800000000008888000000000088880000000000
00000000000000000000000000000000000000000008088080000000080880800000000808808000000008088080000000080880800000000808808000000000
00000000000000000000000000000000000000000008888880000000088888800000000888888000000008888880000000088888800000000888888000000000
00000000000000000000000000000700000000000080000008000000800000080000008000000800000080000008000000800000080000008000000800000000
00000000000000000000000000000700000000000008000080000000080000800000000800008000000008000080000000080000800000000800008000000000
00000000000000000000000000000700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000080000008000000800000080000000000000000000080000008000000800000080000008000000800000000
00000000000000000000000000000000000000000008000080000000080000800000000000000000000008000080000000080000800000000800008000000000
00000000000000000000000000000000000000000000888800000000008888000000000000000000000000888800000000008888000000000088880000000000
00000000000000000000000000000000000000000000888800000000008888000000000000000000000000888800000000008888000000000088880000000000
00000000000000000000000000000000000000000008088080000000080880800000000000000000000008088080000000080880800000000808808000000000
00000000000000000000000000000000000000000008888880000000088888800000000000000000000008888880000000088888800000000888888000000000
00000000000000000000000000000000000000000080000008000000800000080000000000000000000080000008000000800000080000008000000800000000
00000000000000000000000000000000000000000008000080000000080000800000000000000000000008000080000000080000800000000800008000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000080000008000000000000000000000000000000000080000008000000800000080000008000000800000000
00000000000000000000000000000000000000000008000080000000000000000000000000000000000008000080000000080000800000000800008000000000
00000000000000000000000000000000000000000000888800000000000000000000000000000000000000888800000000008888000000000088880000000000
00000000000000000000000000000000000000000000888800000000000000000000000000000000000000888800000000008888000000000088880000000000
00000000000000000000000000000000000000000008088080000000000000000000000000000000000008088080000000080880800000000808808000000000
00000000000000000000000000000000000000000008888880000000000000000000000000000000000008888880000000088888800000000888888000000000
00000000000000000000000000000000000000000080000008000000000000000000000000000000000080000008000000800000080000008000000800000000
00000000000000000000000000000000000000000008000080000000000000000000000000000000000008000080000000080000800000000800008000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000080000008000000000000000000000000000000000080000008000000800000080000008000000800000000
00000000000000000000000000000000000000000008000080000000000000000000000000000000000008000080000000080000800000000800008000000000
00000000000000000000000000000000000000000000888800000000007000000000000000000000000000888800000000008888000000000088880000000000
00000000000000000000000000000000000000000000888800000000070000000000000000000000000000888800000000008888000000000088880000000000
00000000000000000000000000000000000000000008088080000000007000000000000000000000000008088080000000080880800000000808808000000000
00000000000000000000000000000000000000000008888880000000070000000000000000000000000008888880000000088888800000000888888000000000
00000000000000000000000000000000000000000080000008000000007000000000000000000000000080000008000000800000080000008000000800000000
00000000000000000000000000000000000000000008000080000000070000000000000000000000000008000080000000080000800000000800008000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000070000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000007000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000070000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000007000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000070000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000007000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000070000000000000000
000000000000000000000000000000000000c0000000000000000000000000000000000000000000000000000000000000000000000000007000000000000000
000000000000000000000000000000000000c0000000000000000000000000000000000000000000000000000000000000000000000000070000000000000000
000000000000000000000000000000000000c0000000000000000000000000000000000000000000000000000000000000000000000000007000000000000000
000000000000000000000000000000000000c0000000000000000000000000000000000000000000000000000000000000000000000000070000000000000000
0000000000000000000000000000000000ccccc00000000000000000000000000000000000000000000000000000000000000000000000007000000000000000
000000000000000000000000000000000ccccccc0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000000000000000000000000000000000ccccccc0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000000ccccc00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc000000000000000
0000000000000000c00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000c000000000000000
0000000000000000c00000c00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000c000000000000000
0000000000000000c00000c000000000000000000000000000000000000000000000000000000000000000000000000000000000000e0000c000000000000000
0000000000000000c00000c000000000000000000000000000000000000000000000000000000000000000000000000000000000000e0000c000000000000000
0000000000000000c00000c00000000000000000000000000000000000000000000000000000000000000000000000000000000000e00000c000000000000000
0000000000000000c000ccccc000000000000000000000000000000000000000000000000000000000000000000000000000000000eee000c000000000000000
0000000000000000c00ccccccc000000000000000000000000000000000000000000000000000000000000000000000000000000000eee00c000000000000000
0000000000000000c00ccccccc00000000000000000000000000000000000000000000000000000000000000000000000000000e00eeee00c000000000000000
0000000000000000c000ccccc0000000000000000000000000000000000000000000000000000000000000000000000000000000eeeee000c000000000000000
0000000000000000ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000

__sfx__
010f0000040200602007020080200a0200c0200f0201002011020130201402016020180201a0201c0201f020210202302026020280202a0202c0202f02031020330203402036020380203a0203c0203e0203f020
000100000605008050090500810006500035000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
