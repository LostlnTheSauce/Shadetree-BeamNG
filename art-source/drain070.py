"""Blender Python. Threaded brass drain with a wing grip, based on Dorman 61106.
https://www.dormanproducts.com/p-28546-61106.aspx
"""
from pathlib import Path
exec(Path("cradle064.py").read_text().split("for i in [-1,1]:")[0])
drum('dark',(0,0,.024),(0,0,.039),.016)
drum('brass',(0,0,.009),(0,0,.028),.014,6)
drum('alloy',(0,0,.006),(0,0,.010),.011)
drum('brass',(0,0,-.006),(0,0,.008),.006)
for sign in (-1,1):
 rail('brass',(0,0,.001),(.021*sign,0,-.006),.011,.004,.001)
 drum('brass',(.020*sign,-.002,-.006),(.020*sign,.002,-.006),.006)
drum('brass',(0,0,-.012),(0,0,-.004),.005)
drum('dark',(0,0,-.0125),(0,0,-.012),.0034)
export('drain070')
bpy.ops.wm.save_as_mainfile(filepath=str(Path('drain070.blend').resolve()))
