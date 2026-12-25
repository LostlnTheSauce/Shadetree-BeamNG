-- Garage records are plain tables. A change is a list of small edits:
--   {path,value}      set
--   {path}            remove
--   {path,delta,"+"}  add, so two people can spend from one till
local M={}
local function copy(t)
 if type(t)~="table" then return t end
 local c={}
 for k,v in pairs(t) do c[k]=copy(v) end
 return c
end
M.copy=copy
-- 1.1.1: text from another player's game. These signs never occur in a real
-- garage and are the ones markup or a script would need.
local SIGNS="[%c<=;`\\]"
local function wash(v,deep)
 if type(v)=="string" then return (v:gsub(SIGNS,"")) end
 if type(v)~="table" then return v end
 local c={}
 if deep<40 then for k,x in pairs(v) do c[wash(k,deep)]=wash(x,deep+1) end end
 return c
end
function M.wash(v) return wash(v,0) end
-- Values about to be joined into a command for a car: numbers, true, false,
-- nil and closed quotes only, whoever's record they came from.
-- Tables go through serialize, which escapes its own text.
function M.plain(s)
 s=tostring(s)
 if s:find("[\\%c]") then return false end
 for x in s:gsub('"[^"]*"'," 0 "):gmatch("[^,%s]+") do
  if not tonumber(x) and x~="true" and x~="false" and x~="nil" and not x:match("^%-?nan$") and not x:match("^%-?inf$") then return false end
 end
 return true
end
local function same(a,b)
 if a==b then return true end
 if type(a)=="number" and type(b)=="number" then return math.abs(a-b)<1e-9 end
 if type(a)~="table" or type(b)~="table" then return false end
 for k,v in pairs(a) do if not same(v,b[k]) then return false end end
 for k in pairs(b) do if a[k]==nil then return false end end
 return true
end
M.same=same
local sums={["business.cash"]=true}
local function walk(a,b,path,out)
 -- A list whose length changed travels whole. Shifting entries one by one
 -- could interleave with the other player's edit.
 if #a~=#b then out[#out+1]={copy(path),copy(b)};return end
 for k,v in pairs(b) do
  local o=a[k]
  if o~=v and not same(o,v) then
   path[#path+1]=k
   if type(o)=="table" and type(v)=="table" then walk(o,v,path,out)
   elseif type(o)=="number" and type(v)=="number" and sums[table.concat(path,".")] then out[#out+1]={copy(path),v-o,"+"}
   else out[#out+1]={copy(path),copy(v)} end
   path[#path]=nil
  end
 end
 for k in pairs(a) do
  if b[k]==nil then path[#path+1]=k;out[#out+1]={copy(path)};path[#path]=nil end
 end
end
function M.diff(old,new)
 local out={}
 walk(old,new,{},out)
 return out
end
local function okPath(p)
 if type(p)~="table" or #p<1 or #p>24 then return false end
 for i=1,#p do local t=type(p[i]);if t~="string" and t~="number" then return false end end
 return true
end
-- Edits are made in place, because the open workshop holds references into
-- the record. The returned list puts everything back.
function M.apply(d,ops)
 local undo={}
 for i=1,#ops do
  local op=ops[i]
  local p=type(op)=="table" and op[1]
  if not okPath(p) then M.undo(undo);return nil,"bad edit" end
  local t=d
  for j=1,#p-1 do
   t=type(t)=="table" and t[p[j]] or nil
   if t==nil then break end
  end
  if type(t)=="table" then
   local k=p[#p]
   undo[#undo+1]={t,k,t[k]}
   if op[3]=="+" then
    if type(op[2])~="number" or type(t[k])~="number" then M.undo(undo);return nil,"bad sum" end
    t[k]=t[k]+op[2]
   elseif type(op[2])=="table" and type(t[k])=="table" then
    -- Keep the table itself, replace what is in it.
    undo[#undo]={t[k],false,copy(t[k])}
    local at=t[k]
    for n in pairs(at) do at[n]=nil end
    for n,v in pairs(op[2]) do at[n]=copy(v) end
   else t[k]=copy(op[2]) end
  elseif op[2]~=nil then M.undo(undo);return nil,"missing branch" end
 end
 return undo
end
function M.undo(list)
 for i=#list,1,-1 do
  local u=list[i]
  if u[2]==false then
   for n in pairs(u[1]) do u[1][n]=nil end
   for n,v in pairs(u[3]) do u[1][n]=v end
  else u[1][u[2]]=u[3] end
 end
end
function M.key(op) return table.concat(op[1],"\1") end
-- Does either path contain the other?
function M.touches(a,b)
 return a==b or a:sub(1,#b+1)==b.."\1" or b:sub(1,#a+1)==a.."\1"
end
-- After a change of ours leaves, the owner's older edits to the same place
-- must not flash over it. Drop those until the owner answers.
function M.filter(ops,pending)
 if not next(pending) then return ops end
 local out={}
 for _,op in ipairs(ops) do
  local k,hit=M.key(op),false
  if op[3]~="+" then for _,set in pairs(pending) do for q in pairs(set) do if M.touches(k,q) then hit=true;break end end if hit then break end end end
  if not hit then out[#out+1]=op end
 end
 return out
end
-- One number for a whole record, the same in every game whatever order the
-- entries sit in. Yields as it goes so a big garage never costs a frame.
local BIG=4294967291
local function hash(s) local h=5381;for i=1,#s do h=(h*33+s:byte(i))%BIG end;return h end
function M.tally(d,pause)
 local total,n=0,0
 local function go(t,p,deep)
  if deep>30 then return end
  for k,v in pairs(t) do
   local q=(p*31+hash(wash(tostring(k),0)))%BIG
   if type(v)=="table" then go(v,q,deep+1)
   else
    local leaf=hash(type(v)=="number" and string.format("%.5g",v+0) or wash(tostring(v),0))
    total=(total+(q*65599+leaf)%BIG)%BIG
    n=n+1;if pause and n%600==0 then pause() end
   end
  end
 end
 go(d,7,1)
 return total
end
return M
