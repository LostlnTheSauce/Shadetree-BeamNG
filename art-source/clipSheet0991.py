import sys
from PIL import Image,ImageFilter,ImageDraw,ImageFont
d,o=sys.argv[1:3]
b=Image.open(o+'/board.png').convert('RGBA')
near=Image.open(d+'/wall0991-1-1.jpg').convert('RGB');far=Image.open(d+'/wall0991-1-2.jpg').convert('RGB')
# close: 3000 px/m in the render, about 434 in the photo
k=.86;B=b.resize((int(b.width*k),int(b.height*k)),Image.LANCZOS)
s=3000*k/434;w,h=1150,1240;cx,cy=700,585
c=near.crop((int(cx-w/s/2),int(cy-h/s/2),int(cx+w/s/2),int(cy+h/s/2))).resize((w,h),Image.BICUBIC).filter(ImageFilter.GaussianBlur(4)).convert('RGBA')
c.alpha_composite(B,((w-B.width)//2,(h-B.height)//2+10))
# far: hang from the thin rail left of the post
m=far.convert('RGBA');q=176/3000*1.0
z=b.resize((int(b.width*q),int(b.height*q)),Image.LANCZOS)
x0,y0=620,424
t=z.transform(z.size,Image.AFFINE,(1,0,0,.035,1,0),Image.BICUBIC);m.alpha_composite(t,(x0,y0))
fw=1240;crop=(240,90,240+827,90+630);m2=m.crop(crop).resize((int(827*h/630),h),Image.LANCZOS)
S=Image.new('RGB',(m2.width+w+12,h),(15,20,22));S.paste(m2.convert('RGB'),(0,0));S.paste(c.convert('RGB'),(m2.width+12,0))
S.save(o+'/clipboard-idea.png');print(S.size)
