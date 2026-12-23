import sys
from PIL import Image
out,n,*f=sys.argv[1:]; n=int(n); ims=[Image.open(x).convert('RGB').resize((640,360),1) for x in f]
o=Image.new('RGB',(n*644,-(-len(ims)//n)*364),'#1a1622')
for i,m in enumerate(ims): o.paste(m,(i%n*644+2,i//n*364+2))
o.save(out)
