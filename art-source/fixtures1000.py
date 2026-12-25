from pathlib import Path
# 0.10.0 bench fixtures. Use only the mesh primitives and write only new stg_fg10* meshes.
src=Path('models.py').read_text(encoding='utf8')
exec(src[:src.index("(out/'main.materials.json')")]+src[src.index("verts=[]"):src.index("def ring(")])
# Head cradle, long axis along Y like stg_head*. Cradle top at z .062.
box("dark",0,0,0,.2,.56,.012)
for y in [-.22,.22]:
 box("alloy",0,y,.012,.18,.05,.05)
 box("rubber",0,y,.059,.15,.05,.003)
save('fg10cradle')
# Rod vise for one rod/piston subassembly. Jaw tops at z .072.
box("dark",0,0,0,.08,.08,.012)
cyl("alloy",.012,.012,.03)
for x in [-.018,.018]:box("blue",x,0,.03,.016,.05,.042)
save('fg10vise')
# Station tag. Scroll target sits on the plate face.
box("dark",0,0,0,.2,.04,.012)
box("ivory",0,0,.012,.18,.012,.07)
box("red",0,-.007,.07,.18,.003,.012)
save('fg10tag')
