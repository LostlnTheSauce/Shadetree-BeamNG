"""Integrate stand1000 projection switching into workshop.lua (and fleet globals).

Run from the Shadetree folder:  python linkstand1000.py
Every replacement must match exactly once or nothing is written.
Already patched files are left alone.
"""
import os
import sys

ROOT = os.path.dirname(os.path.abspath(__file__))
EXT = os.path.join(ROOT, "mod", "lua", "ge", "extensions", "shadetree")
MARK = "link1000"

WORKSHOP = [
    # Projection helpers. One local table keeps chunk locals and upvalues low.
    ("""local function flushMeter()
 if dirty and record and persist(record) then dirty=false end
end
""", """local function flushMeter()
 if dirty and record and not (S and S.primary1000) and persist(record) then dirty=false end
end
-- Stand1000 projection: S.data is a rack engine, S.primary1000 the car's engine.
-- S.base1000 is the last committed copy, restored when a forced exit cannot commit.
local link1000={}
function link1000.copy(t)
 if type(t)~="table" then return t end
 local c={}
 for k,v in pairs(t) do c[k]=link1000.copy(v) end
 return c
end
-- A stand that is indexed or a full hand cannot commit yet. Keep it in memory.
function link1000.store()
 local d=S.primary1000
 if not A.valid(S.data) then return false end
 if not shadetree_stand1000.commit(d,S.data) then S.held1000=true;return true end
 if not persist(d) then return false end
 S.held1000=nil;S.base1000=link1000.copy(d)
 return true
end
function link1000.leave(force)
 local d=S.primary1000
 local ok,msg=shadetree_stand1000.commit(d,S.data)
 if ok and not persist(d) then ok,msg=false,"Save failed" end
 if not ok then
  if not force then return false,msg end
  for k in pairs(d) do d[k]=nil end
  for k,v in pairs(S.base1000) do d[k]=v end
  note("Stand project changes discarded / "..(msg or "save failed"))
 end
 shadetree_stand.finish(S,nil)
 S.data,S.primary1000,S.base1000,S.held1000=d,nil,nil,nil
 return true
end
"""),
    # Never write the projected engine as the workshop save.
    ("""local function persist(data)
""", """local function persist(data)
  if S and S.primary1000 and data==S.data then return false end
"""),
    # Never push the projected engine to the car.
    ("""local function sync()
  local d=S.data
""", """local function sync()
  if S.primary1000 then return end
  local d=S.data
"""),
    ("""  if not persist(S.data) then return false end
  sync()
""", """  if S.primary1000 then return link1000.store() end
  if not persist(S.data) then return false end
  sync()
"""),
    # Any close restores the car's engine first and remembers to resume.
    ("""local function finish()
 M.stop806()
""", """local function finish()
 M.stop806()
 if S and S.primary1000 then link1000.resume=S.data.serial;link1000.leave(true) end
"""),
    # Checkpoints write the last committed state only.
    (""" local data=S and S.data or record
""", """ local data=S and (S.base1000 or S.data) or record
"""),
    (""" local v,d,out=vehicle(),S.data,S.transfer
""", """ if S.primary1000 then
  local serial=S.data.serial
  local ok,msg=link1000.leave(false)
  if not ok then return false,msg end
  link1000.resume=serial
 end
 local v,d,out=vehicle(),S.data,S.transfer
"""),
    # begin(): project on request or resume, car engine must be installed.
    ("""  if not data then return false,status or "Cannot load workshop / check saved files" end
""", """  if not data then return false,status or "Cannot load workshop / check saved files" end
  local primary1000
  local serial1000=link1000.want or link1000.resume
  link1000.want,link1000.resume=nil,nil
  if serial1000 and garage and shadetree_stand1000 and data.service.stage=="vehicle" and shadetree_stand1000.selected(data)==serial1000 then
    local x=shadetree_stand1000.project(data)
    if x and A.valid(x) then
      primary1000,data=data,x
      if activeId==v:getID() then record=primary1000 end
    end
  end
"""),
    ("""data=data,bench=b+z*(.9-depth),rot=rot}
""", """data=data,bench=b+z*(.9-depth),rot=rot}
  S.primary1000=primary1000;S.base1000=primary1000 and link1000.copy(primary1000)
"""),
    # The rack engine rides the stand without masking the car's motor.
    ("""  local ready,why=shadetree_stand.resume(S,v)
""", """  local ready,why=shadetree_stand.resume(S,not S.primary1000 and v or nil)
"""),
    ("""  v:setMeshAlpha(0,mesh,false)
""", """  if not S.primary1000 then v:setMeshAlpha(0,mesh,false) end
"""),
    ("""shadetree_installed.apply(v,S.data,true) end
""", """shadetree_installed.apply(v,S.primary1000 or S.data,true) end
"""),
    # Tab (bind to shadetree_workshop.secondary1000) switches car engine / stand project.
    ("""-- The mode owns one address per named save. Never repoint the normal Freeroam pin.
""", """function M.secondary1000()
 local v=vehicle()
 if not shadetree_stand1000 or not S or not S.centre or not v or S.truck700 then note("Open the full garage first");return false end
 if S.hand or S.carry or S.spray or S.under or S.lifting or S.liftBase or S.settling or S.test806 then note("Free your hands first");return false end
 if S.primary1000 then
  if not save() then note("Save failed");return false end
  local ok,msg=link1000.leave(false)
  if not ok then note(msg or "Settle the stand project first");return false end
 else
  local serial=shadetree_stand1000.selected(S.data)
  if not serial then note("Choose a rack engine for the stand first");return false end
  if S.data.service.stage~="vehicle" then note("Reinstall the active engine first");return false end
  if not save() then finish();return false end
  link1000.want=serial
 end
 closeTools();finish()
 local ok,msg=begin(v,true)
 link1000.want=nil
 note(ok and (S and S.primary1000 and "Stand project   /   Tab returns to the car" or "Car engine") or msg or "Reopen the garage")
 return ok
end
-- The mode owns one address per named save. Never repoint the normal Freeroam pin.
"""),
    ("""  local ok,msg,swapped=provider.buy(d,a.i,page)
""", """  local ok,msg,swapped=provider.buy(d,a.i,page)
  if ok and provider==shadetree_stand1000 then
    if not save() then finish();return false end
    closeTools();return M.secondary1000()
  end
"""),
    ("""  if not S or not vehicle() then note("Open the garage first");return false end
""", """  if not S or not vehicle() then note("Open the garage first");return false end
  if S.primary1000 then note("Stand project   /   Tab returns to the car");return false end
"""),
]

FLEET = [
    # A save without business keeps its stand record at the top level.
    ("local globals={sheets900=true,", "local globals={stand1000=true,sheets900=true,"),
]


def plan(path, edits, marker):
    with open(path, "rb") as f:
        text = f.read().decode("utf-8")
    if marker in text:
        print("already patched:", os.path.relpath(path, ROOT))
        return None
    crlf = "\r\n" in text
    for old, new in edits:
        if crlf:
            old, new = old.replace("\n", "\r\n"), new.replace("\n", "\r\n")
        count = text.count(old)
        if count != 1:
            sys.exit("%s: expected 1 match, found %d for:\n%s" % (os.path.relpath(path, ROOT), count, old.strip()))
        text = text.replace(old, new, 1)
    return text


def main():
    jobs = [
        (os.path.join(EXT, "workshop.lua"), WORKSHOP, MARK),
        (os.path.join(EXT, "fleet.lua"), FLEET, "stand1000=true"),
    ]
    results = [(path, plan(path, edits, marker)) for path, edits, marker in jobs]
    for path, text in results:
        if text is None:
            continue
        with open(path, "wb") as f:
            f.write(text.encode("utf-8"))
        print("patched:", os.path.relpath(path, ROOT))


if __name__ == "__main__":
    main()
