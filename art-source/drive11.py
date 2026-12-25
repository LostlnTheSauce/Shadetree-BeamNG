import math
from math import sin, cos, pi, asin

def build(box, cyl, save, pipe):
    def rod(m, y0, y1, r, x=0, z=0, s=32): pipe(m, [(x, y0, z), (x, y1, z)], r, s)
    def ring(m, R, y, r, cz=0, n=40):
        P = [(R*cos(2*pi*i/n), y, cz+R*sin(2*pi*i/n)) for i in range(n)]; pipe(m, P+[P[0]], r, 10)
    def loop(R, r, d, y, st=.008):
        t = asin((R-r)/d); P = []
        for cz, q, a0, a1 in ((0, R, -t, pi+t), (-d, r, pi+t, 2*pi-t)):
            k = max(3, int(q*(a1-a0)/st))
            P += [(q*cos(a0+(a1-a0)*i/k), y, cz+q*sin(a0+(a1-a0)*i/k)) for i in range(k+1)]
        return P+[P[0]]
    def teeth(m, n, r0, r1, w, ys, tw=0):
        for i in range(n):
            for j, y in enumerate(ys):
                a = 2*pi*(i+tw*j)/n; pipe(m, [(r0*cos(a), y, r0*sin(a)), (r1*cos(a), y, r1*sin(a))], w, 8)
    def holes(m, n, rr, y0, y1, r, s=12, ph=0):
        for i in range(n): a = 2*pi*i/n+ph; rod(m, y0, y1, r, rr*cos(a), rr*sin(a), s)
    # camgear: 0.17.0 closed solids, built and saved on its own
    import camgear170; camgear170.build()
    # crankgear
    rod('alloy', -.012, .012, .023); rod('dark', -.0125, .0125, .0145); box('dark', 0, 0, .0155, .005, .025, .005)
    ring('chrome', .0295, 0, .007, 0, 40); teeth('chrome', 20, .032, .0365, .0034, (-.0036, .0036))
    rod('ivory', .006, .0085, .0025, 0, .030, 16); save('crankgear')
    # chain
    P = loop(.072, .0355, .169, 0)
    for y, m, r in ((-.0074, 'chrome', .0026), (-.0052, 'alloy', .0028), (.0052, 'alloy', .0028), (.0074, 'chrome', .0026)):
        pipe(m, [(x, y, z) for x, _, z in P], r, 8)
    for a, b in zip(P, P[1:]):
        k = max(1, round(math.dist(a, b)/.0095))
        for i in range(k):
            x = a[0]+(b[0]-a[0])*i/k; z = a[2]+(b[2]-a[2])*i/k
            rod('dark', -.0085, .0085, .0016, x, z, 8); rod('chrome', -.0045, .0045, .0031, x, z, 10)
    save('chain')
    # timingSeal
    for R, r in ((.116, .078), (.111, .073), (.106, .068)): pipe('paper', loop(R, r, .169, .0015), .0015, 8)
    for p in loop(.114, .076, .169, .0015, .06)[:-1]: rod('dark', 0, .003, .003, p[0], p[2], 10)
    ring('alloy', .030, .0425, .0035, -.169); ring('rubber', .025, .042, .004, -.169); ring('chrome', .020, .0445, .0012, -.169, 30)
    rod('dark', .040, .046, .019, 0, -.169); save('timingSeal')
    # timingCover
    for y in (.009, .018, .027, .035): pipe('ember', loop(.104, .066, .169, y), .006, 10)
    pipe('ember', loop(.114, .076, .169, .0055), .0025, 8)
    rod('ember', .038, .045, .104); rod('ember', .038, .045, .066, 0, -.169); box('ember', 0, .0415, -.0845, .16, .007, .169)
    pipe('ember', loop(.085, .050, .169, .0435), .0025, 8); ring('ember', .034, .0425, .0035, -.169)
    for p in loop(.114, .076, .169, .0055, .06)[:-1]: rod('chrome', .008, .014, .0055, p[0], p[2], 6)
    box('chrome', .045, .0452, -.083, .07, .0008, .018)
    for i in range(9): box('ivory', .014+.0078*i, .0456, -.083, .0012, .0008, .016 if i == 0 else .010)
    save('timingCover')
    # pump
    rod('chrome', .024, .031, .079); rod('chrome', .031, .049, .064); rod('chrome', .049, .056, .079)
    rod('chrome', .012, .016, .064); holes('dark', 4, .040, .0115, .0165, .010, 16, pi/4)
    rod('alloy', -.002, .054, .022); holes('chrome', 4, .015, .054, .058, .0045, 6)
    rod('dark', -.050, 0, .020); rod('ember', -.095, -.050, .068, 0, -.030, 40); rod('dark', -.050, -.046, .0025, 0, -.014, 8)
    pipe('ember', [(-.105, -.075, -.02), (.105, -.075, -.02)], .022, 16)
    for sx in (-1, 1): rod('ember', -.090, -.060, .016, sx*.105, -.02); rod('chrome', -.060, -.052, .007, sx*.105, -.02, 6)
    pipe('ember', [(.03, -.07, -.07), (.07, -.05, -.10), (.10, -.03, -.12)], .017, 16)
    pipe('alloy', [(.10, -.03, -.12), (.115, -.02, -.13)], .015, 16); rod('ember', -.075, -.045, .010, 0, .035, 16)
    save('waterPump')
    # balancer
    rod('dark', 0, .026, .079, 0, 0, 48); rod('dark', .002, .0262, .056, 0, 0, 40); ring('rubber', .059, .026, .0028, 0, 48)
    rod('chrome', .028, .033, .079, 0, 0, 48); rod('chrome', .033, .047, .066, 0, 0, 48); rod('chrome', .047, .052, .079, 0, 0, 48)
    rod('alloy', 0, .054, .030); rod('chrome', .050, .055, .022); rod('dark', .055, .058, .013, 0, 0, 6)
    holes('chrome', 3, .042, .052, .056, .005, 6, pi/2)
    for i in range(-4, 5):
        a = pi/2+i*.07; pipe('ivory', [(.0785*cos(a), .003 if i else .0, .0785*sin(a)), (.0785*cos(a), .023, .0785*sin(a))], .0012 if i else .0018, 6)
    save('balancer')
    # belt
    pipe('rubber', loop(.072, .072, .169, .040), .0055, 10); pipe('rubber', loop(.0675, .0675, .169, .040), .0042, 8)
    save('belt')
