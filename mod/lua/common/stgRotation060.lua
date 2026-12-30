-- A short history per board. Offers remember their own voice number so
-- reading a card again never advances the rotation, even after a reload.
local M={}
local lines=extensions and require("stgComplaints060") or dofile("mod/lua/common/stgComplaints060.lua")
function M.say(page,key,id,fallback)
 local v=id and lines[page][key]
 return v and #v>0 and v[1+(id-1)%#v] or fallback
end
function M.voice(n)
 return n==nil or type(n)=="number" and n%1==0 and n>=1 and n<=16
end
-- The last few people to call each board. Older saves start without a list.
function M.meet(c,cust)
 local q=c.callers141 or {}
 c.callers141=q
 for i,v in ipairs(q) do if v==cust then table.remove(q,i);break end end
 table.insert(q,1,cust)
 if #q>6 then table.remove(q) end
end
function M.met(c,cust)
 for i,v in ipairs(c.callers141 or {}) do if v==cust then return i end end
 return 7
end
local function validCallers(q)
 if q==nil then return true end
 if type(q)~="table" or #q>6 then return false end
 for i,v in pairs(q) do
  if type(i)~="number" or i%1~=0 or i<1 or i>#q or type(v)~="number" or v%1~=0 or v<1 or v>12 then return false end
 end
 return true
end
function M.valid(c)
 if not validCallers(c.callers141) then return false end
 if not c.queue060 then return c.queue060==nil end
 local q=c.queue060
 if type(q)~="table" or type(q.last)~="table" or type(q.count)~="table" or #q.last>24 then return false end
 local count=0
 for key,v in pairs(q.count) do
  count=count+1
  if count>40 or type(key)~="string" or #key>16 or not M.voice(v) then return false end
 end
 for i,key in pairs(q.last) do
  if type(i)~="number" or i%1~=0 or i<1 or i>#q.last or not q.count[key] then return false end
 end
 return true
end
function M.next(c,key)
 local q=c.queue060 or {last={},count={}}
 c.queue060=q
 key=tostring(key)
 for i,k in ipairs(q.last) do if k==key then table.remove(q.last,i);break end end
 table.insert(q.last,1,key)
 if #q.last>24 then table.remove(q.last) end
 local size=(key:match("^case%d+$") or key:match("^group%d+$")) and 16 or 8
 q.count[key]=((q.count[key] or c.seed)%size)+1
 return q.count[key]
end
-- Higher is better. Exhaust unseen options before the oldest previously
-- offered one. Break ties by a seed-dependent start in the stable list.
function M.age(c,key)
 key=tostring(key)
 if c.queue060 then
  for i,k in ipairs(c.queue060.last) do if k==key then return i end end
 end
 return 25
end
return M
