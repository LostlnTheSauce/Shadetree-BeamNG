from pathlib import Path
# Use only the mesh primitives. Leave all existing artwork and materials intact.
src=Path('models.py').read_text(encoding='utf8')
exec(src[:src.index("(out/'main.materials.json')")]+src[src.index("verts=[]"):src.index("def ring(")])
def block(x,y,w,d,h):
 box("dark",x,y,.015,w,d,h)
for x in [-3.35,5.0]:block(x,.1,.22,9.32,3.55)
block(.825,4.69,8.5,.22,3.55)
block(-2.91,-4.49,.82,.22,3.55)
block(3.75,-4.49,2.5,.22,3.55)
# Leave a clear route between the fenders and the parts benches.
block(4.48,-.65,.63,1.62,1.52)
block(1.10,3.6,1.29,.61,.91)
block(-.75,3.65,1.47,.44,2.36)
block(-6,-6,2.36,.89,.89)
block(-7.8,-6,.77,.55,.89)
block(-2.61,-3.19,.59,.54,1.1)
block(3.63,-1.84,.55,.55,1.28)
save('walls901')
block(0,0,.9,1.37,.88)
save('bench901')
block(0,-4.42,5,.084,2.65)
save('door901')

