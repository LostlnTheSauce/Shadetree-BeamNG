-- Direct connection between games. Length-prefixed JSON over TCP, one host
-- and up to two guests. Nothing received here is ever run as code.
local M={}
local LIMIT=6*1024*1024
local function lib() return require("socket.socket") end
local encode=function(t) return jsonEncode(t) end
local decode=function(s) return jsonDecode(s) end
function M.codec(e,d) encode,decode=e,d end
local Y=extensions and require("stgSync100") or dofile("mod/lua/common/stgSync100.lua")
local function link(sock)
 sock:settimeout(0)
 pcall(function() sock:setoption("tcp-nodelay",true) end)
 return {sock=sock,out={},at=1,head=1,buf={},have=0,idle=0,up=true,sent=0,got=0}
end
M.link=link
function M.send(l,msg)
 if not l or l.dead then return false end
 local ok,s=pcall(encode,msg)
 if not ok or type(s)~="string" then return false end
 l.out[#l.out+1]=string.format("%08x",#s)..s
 return true
end
local function flush(l)
 while l.out[l.head] do
  local s=l.out[l.head]
  local n,e,p=l.sock:send(s,l.at)
  local last=n or p or l.at-1
  l.sent=l.sent+math.max(0,last-l.at+1)
  if n and n>=#s then l.out[l.head]=nil;l.head=l.head+1;l.at=1
  else
   l.at=last+1
   if e=="closed" then l.dead="closed" end
   return
  end
 end
 l.out={};l.head=1;l.at=1
end
local function pull(l,fn)
 for _=1,64 do
  local a,e,p=l.sock:receive(65536)
  local s=a or p
  if s and #s>0 then l.buf[#l.buf+1]=s;l.have=l.have+#s;l.got=l.got+#s;l.idle=0 end
  if e=="closed" then l.dead="closed" end
  if not a then break end
 end
 if l.have<8 then return end
 if l.need and l.have<l.need then return end
 local all=table.concat(l.buf);local at=1
 l.need=nil
 while #all-at+1>=8 do
  local n=tonumber(all:sub(at,at+7),16)
  if not n or n>LIMIT then l.dead="bad data";break end
  if #all-at+1<8+n then l.need=8+n;break end
  local ok,msg=pcall(decode,all:sub(at+8,at+7+n))
  at=at+8+n
  if ok and type(msg)=="table" then fn(Y.wash(msg)) end
 end
 l.buf={all:sub(at)};l.have=#l.buf[1]
end
-- One pass: hand over what arrived, push what waits.
function M.step(l,dt,fn)
 if l.dead then return end
 -- A long frame here says nothing about the other end.
 l.idle=l.idle+math.min(dt,.5)
 pull(l,fn)
 if not l.dead then flush(l) end
 if l.idle>(l.patience or 20) then l.dead="timed out" end
end
function M.close(l)
 if not l then return end
 pcall(flush,l)
 pcall(function() l.sock:close() end)
 l.dead=l.dead or "closed"
end
function M.listen(port,at)
 local ok,s,why=pcall(function() return lib().bind(at or "*",port,4) end)
 if not ok or not s then return nil,tostring(why or s or "Port "..port.." is in use") end
 s:settimeout(0)
 return s
end
function M.accept(server)
 local c=server:accept()
 if c then return link(c),(c:getpeername()) end
end
-- Name lookup can block, so numbers go straight through.
function M.dial(address,port)
 local s=lib().tcp()
 s:settimeout(0)
 local ip=address
 if not address:match("^%d+%.%d+%.%d+%.%d+$") then
  ip=lib().dns.toip(address)
  if not ip then return nil,"No computer called "..address end
 end
 s:connect(ip,port)
 return {sock=s,wait=0}
end
function M.dialing(d,dt)
 d.wait=d.wait+dt
 local _,w,e=lib().select({},{d.sock},0)
 if w and (w[d.sock] or w[1]) then
  if d.sock:getpeername() then return link(d.sock) end
  return nil,"No answer"
 end
 if d.wait>9 then return nil,"No answer" end
end
-- Garages on the same network announce themselves.
function M.beacon()
 local u=lib().udp();u:settimeout(0);pcall(function() u:setsockname("*",0);u:setoption("broadcast",true) end)
 return u
end
function M.shout(u,port,msg) pcall(function() u:sendto(encode(msg),"255.255.255.255",port) end) end
function M.ears(port)
 local u=lib().udp();u:settimeout(0)
 pcall(function() u:setoption("reuseaddr",true) end)
 if not u:setsockname("*",port) then return end
 return u
end
function M.hear(u,fn)
 for _=1,16 do
  local s,ip=u:receivefrom(1024)
  if not s then return end
  local ok,m=pcall(decode,s)
  if ok and type(m)=="table" then fn(Y.wash(m),ip) end
 end
end
function M.address()
 local ok,ip=pcall(function()
  local u=lib().udp();u:setpeername("10.255.255.255",9);local a=u:getsockname();u:close();return a
 end)
 return ok and ip or nil
end
return M
