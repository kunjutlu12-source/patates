#!/usr/bin/env python3
# Generates logo.svg, wall.svg and the installer option images into the given folder.
import random, sys, os
out = sys.argv[1]; random.seed(7)
rows = [
"................","................",".......ooooo....",".....oolllllo...",
"....olllllllmo..","...ollhhlllmmmo.","...olhhllllmmmo.","..ollllllsmmmmdo",
"..olllllmmmmmmdo","..ollsmmmmmmmddo","..olmmmmmmmsmddo","..ommmmmmmmmdddo",
"..ommmsmmmmddddo","...ommmmmdddddo.","....odddddddoo..",".....ooooooo....",
]
C={'o':'#5b3b14','h':'#f0d58c','l':'#dcb05c','m':'#c08e3e','d':'#95672a','s':'#765020'}
def potato(x0,y0,px):
    return ''.join(f'<rect x="{x0+x*px}" y="{y0+y*px}" width="{px}" height="{px}" fill="{C[c]}"/>' for y,r in enumerate(rows) for x,c in enumerate(r) if c!='.')
ns='xmlns="http://www.w3.org/2000/svg" shape-rendering="crispEdges"'
def write(name, s): open(os.path.join(out,name),'w').write(s)
write('logo.svg', f'<svg {ns} width="512" height="512">{potato(-16,-16,32)}</svg>')
b=[f'<svg {ns} width="1920" height="1080"><rect width="1920" height="1080" fill="#241a12"/>']
T=40
for x in range(0,1920,T):
    top = 880 + T*random.choice([0,0,1])
    for y in range(top,1080,T):
        c = random.choice(['#4a2f1b','#533620','#432a17','#5b3c24']) if y>top else random.choice(['#4f7a2e','#5b8a35','#466d28'])
        b.append(f'<rect x="{x}" y="{y}" width="{T}" height="{T}" fill="{c}"/>')
b.append(potato(960-16*13,150,26))
F={'P':["1110","1001","1110","1000","1000"],'A':["0110","1001","1111","1001","1001"],'T':["11111","00100","00100","00100","00100"],'O':["0110","1001","1001","1001","0110"]}
w="POTATO";p=20
W=sum(len(F[c][0])+1 for c in w)-1
for off,col in ((8,'#0f0a06'),(0,'#f0dfae')):
    x=960-W*p//2
    for c in w:
        for j,r in enumerate(F[c]):
            for i,v in enumerate(r):
                if v=='1': b.append(f'<rect x="{x+i*p+off}" y="{650+j*p+off}" width="{p}" height="{p}" fill="{col}"/>')
        x+=(len(F[c][0])+1)*p
write('wall.svg', ''.join(b)+'</svg>')
write('splash-logo.svg', f'<svg {ns} width="192" height="192">{potato(-6,-6,12)}</svg>')
for n,c in (('track','#4a4a4a'),('fill','#ffffff')):
    write(f'splash-{n}.svg', f'<svg {ns} width="260" height="6"><rect width="260" height="6" fill="{c}"/></svg>')
def card(name, title, color):
    write(f'opt-{name}.svg', f'<svg xmlns="http://www.w3.org/2000/svg" width="480" height="270"><rect width="480" height="270" fill="#2f343f"/><rect y="262" width="480" height="8" fill="{color}"/><text x="240" y="152" font-family="DejaVu Sans" font-size="48" fill="#eceff4" text-anchor="middle">{title}</text></svg>')
for a in [('firefox','Firefox','#ff7139'),('opera','Opera','#ff1b2d'),('chrome','Google Chrome','#4285f4'),('yes','PotatoMC','#5b8a35'),('no','No thanks','#6b7280'),('wine','Wine','#8b1e3f'),('lutris','Lutris','#ff9900'),('virtualbox','VirtualBox','#2f61b4')]:
    card(*a)
