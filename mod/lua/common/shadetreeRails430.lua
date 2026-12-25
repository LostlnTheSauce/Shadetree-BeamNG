return function(nodes)
 local ids={}
 for _,n in pairs(nodes) do if n.name then ids[n.name]=n.cid end end
 local lines={}
 local function span(a,b)
  if ids[a] and ids[b] then lines[#lines+1]={ids[a],ids[b]} end
 end
 local function chain(...)
  local t={...}
  for i=2,#t do span(t[i-1],t[i]) end
 end
 -- Barstow. Skip missing members on alternative suspension configurations.
 for _,s in ipairs({"l","r"}) do
  local d=s..s
  chain("b1"..d,"b2"..d,"b3"..d,"b4"..d,"b5"..d)
  chain("b1"..s,"b2"..s,"b3"..s,"b4"..s,"b5"..s)
  chain("s1"..d,"s2"..d,"s3"..d,"s4"..s,"s5"..s)
  chain("s1","s2"..s,"s3"..s,"fx2"..s,"fx1"..s,"s4")
  chain("s3"..d,"fx2"..s,"s4")
  span("s4","s4"..s)
  span("s2"..s,"s2"..d)
  span("ax1","ax1"..s)
  span("ax1","ax3"..s)
  chain("b5"..s,"rx1"..s,"b6"..d,"b7"..d,"b8"..d,"b9"..d)
  span("b5"..d,"rx1"..s)
 end
 span("fx2l","fx2r")
 span("fx1l","fx1r")
 span("s2l","s2r")
 return lines
end
