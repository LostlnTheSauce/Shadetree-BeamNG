-- Saves without the wait. A garage record is around 450 KB of indented JSON.
-- Writing it, reading it back and decoding it three times stopped the game for
-- a tenth of a second, every two seconds with the engine running.
-- Same guarantees: every value is checked before it is written and the bytes on
-- disk are compared after. Anything unusual returns nil and the caller takes
-- the original decode-and-compare path.
local M={}
local known={}
local ok,lib=pcall(require,"string.buffer")
local buffer=ok and lib.new and lib.new()
local floor=math.floor
local escapes={['"']='\\"',["\\"]="\\\\",["\n"]="\\n",["\t"]="\\t",["\r"]="\\r"}
local seen,kinds={},0
local function plain(s)
 -- Field names repeat by the thousand
 if seen[s] then return s end
 if not s:find('[%c"\\]') then
  if #s<48 then
   kinds=kinds+1;if kinds>4000 then seen,kinds={},1 end
   seen[s]=true
  end
  return s
 end
 s=s:gsub('["\\\n\t\r]',escapes)
 if s:find("%c") then error("control character",0) end
 return s
end
local out
local function number(n)
 -- Fourteen digits must bring back the same value.
 if not (n>-1e14 and n<1e14) or n~=floor(n) and (n>1e6 or n<-1e6) then error("number",0) end
 return n
end
local function put(v,depth)
 local t=type(v)
 if t=="number" then out:put(number(v))
 elseif t=="string" then out:put('"',plain(v),'"')
 elseif t=="boolean" then out:put(v and "true" or "false")
 elseif t=="table" then
  if depth>64 then error("depth",0) end
  local n=#v
  if n>0 then
   -- A list, or nothing JSON can hold
   local count=0
   for k in pairs(v) do count=count+1;if type(k)~="number" then error("mixed keys",0) end end
   if count~=n then error("holes",0) end
   for i=1,n do out:put(i==1 and "[" or ",");put(v[i],depth+1) end
   out:put("]")
  else
   local mark='{"'
   for k,x in pairs(v) do
    if type(k)~="string" then error("keys",0) end
    out:put(mark,plain(k),'":');put(x,depth+1);mark=',"'
   end
   out:put(mark=='{"' and "{}" or "}")
  end
 else error("type",0) end
end
-- Without the engine's buffers (offline tests) a table does the same job.
local list={}
function list:put(...) for i=1,select("#",...) do local x=select(i,...);self[#self+1]=type(x)=="number" and string.format("%.14g",x) or x end end
function M.encode(d)
 if type(d)~="table" then return end
 out=buffer or setmetatable({},{__index=list})
 if buffer then buffer:reset() end
 local good=pcall(put,d,0)
 if not good then return end
 return buffer and buffer:tostring() or table.concat(out)
end
local function disk() return type(rawget(_G,"readFile"))=="function" and type(rawget(_G,"writeFile"))=="function" end
-- readFile gathers a file in small pieces and took 9 ms for this one. When the
-- length is known one read does it. One byte more shows a longer file.
local function bytes(path,want)
 if want then
  local good,s=pcall(function() local f=io.open(path,"r");if not f then return end;local s=f:read(want+1);f:close();return s end)
  if good and type(s)=="string" then return s end
 end
 local good,s=pcall(readFile,path)
 return good and type(s)=="string" and s or nil
end
M.bytes=function(path) return disk() and bytes(path) or nil end
local function store(path,s)
 known[path]=nil
 local good,r=pcall(writeFile,path,s)
 if not good or not r or bytes(path,#s)~=s then return false end
 known[path]=s
 return true
end
-- true or false once written, nil when the record needs the long way round.
function M.write(path,d)
 if not disk() then return end
 local s=M.encode(d)
 if not s then known[path]=nil;return end
 return store(path,s)
end
-- The file must still hold exactly what this session last wrote there. It then
-- needs no decoding to be known good, and becomes the backup as it stands.
function M.advance(path,backup,d)
 if not known[path] or not disk() then return end
 local before=bytes(path,#known[path])
 if before~=known[path] then known[path]=nil;return end
 local s=M.encode(d)
 if not s then return end
 if s==before then return true end
 return store(backup,before) and store(path,s)
end
return M
