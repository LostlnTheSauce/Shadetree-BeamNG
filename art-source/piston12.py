from math import pi as P, cos, sin, sqrt

def build(box, cyl, save, pipe):
    def arc(m, cx, cz, ri, ro, a0, a1, w, n, y=0.0):
        t, L = ro - ri, (ri + ro) / 2 * abs(a1 - a0) / n * 1.15
        for i in range(n):
            a = a0 + (a1 - a0) * (i + .5) / n
            c, s = abs(cos(a)), abs(sin(a))
            box(m, cx + (ri + ro) / 2 * cos(a), y, cz + (ri + ro) / 2 * sin(a), c * t + s * L + 1e-4, w, s * t + c * L + 1e-4)

    def loop(m, c, r, tr, pl, n=24):
        pts = []
        for a in [2 * P * k / n for k in range(n)] + [2 * P * (n + .5) / n]:
            u, v = r * cos(a), r * sin(a)
            pts.append((c[0] + u, c[1], c[2] + v) if pl == 'xz' else (c[0] + u, c[1] + v, c[2]))
        pipe(m, pts, tr, 6)

    # piston: ring belt with top/second compression and oil ring grooves
    A = 'alloy'
    for lo, hi, r in [(.0205, .0245, .0462), (.0245, .0275, .0505), (.0275, .029, .0466),
                      (.029, .0325, .0505), (.0325, .034, .0466), (.034, .0374, .0505)]:
        cyl(A, r, lo, hi, 0, 0, 48)
    for i in range(56):
        a = 2 * P * i / 56
        x, y = .0475 * cos(a), .0475 * sin(a)
        if abs(x) < .019:
            cyl(A, .0028, -.035, -.0185, x, y, 8)
            cyl(A, .0028, .0185, .021, x, y, 8)
        else:
            cyl(A, .0028, -.035, .021, x, y, 8)
    for s in (-1, 1):
        arc(A, 0, 0, .0115, .0185, 0, 2 * P, .018, 28, s * .039)
        box(A, 0, s * .037, .0195, .014, .014, .004)
        loop('chrome', (0, s * .0466, 0), .0105, .0008, 'xz', 16)
    for i in range(20):
        a = 2 * P * i / 20
        pipe('chrome', [(.0095 * cos(a), -.0455, .0095 * sin(a)), (.0095 * cos(a), .0455, .0095 * sin(a))], .0021, 6)
    rel = [(-.018, .013, .0175), (.0185, .013, .0155)]
    for i in range(-11, 12):
        for j in range(-11, 12):
            x, y = i * .0045, j * .0045
            if x * x + y * y < .0465 ** 2:
                top = .0384 if any((x - a) ** 2 + (y - b) ** 2 < r * r for a, b, r in rel) else .0394
                box(A, x, y, (.0372 + top) / 2, .0046, .0046, top - .0372)
    loop(A, (0, 0, .0382), .049, .0012, 'xy', 40)
    save('piston')

    D = 'dark'
    # rod cap: lower big end half, bosses, nuts and balance pad
    arc('brass', 0, 0, .025, .0265, P, 2 * P, .022, 20)
    arc(D, 0, 0, .0265, .0335, P, 2 * P, .022, 28)
    for s in (-1, 1):
        box(D, s * .038, 0, -.008, .014, .022, .016)
        cyl('chrome', .0068, -.0245, -.016, s * .038, 0, 6)
    box(D, 0, 0, -.0365, .018, .016, .008)
    save('rodCap')

    # main cap: half-bore block with bolt holes, chamfers and shell
    arc('brass', 0, 0, .03, .032, P, 2 * P, .022, 32)
    for i in range(52):
        x = -.0765 + i * .003
        xe = max(abs(x) - .0015, 0)
        top = -sqrt(.0318 ** 2 - xe ** 2) if xe < .0318 else 0.0
        zb = -.036 + max(abs(x) - .068, 0) * .8
        d = max(abs(abs(x) - .058) - .0015, 0)
        g = sqrt(max(.0055 ** 2 - d * d, 0))
        if g > 0:
            for s in (-1, 1):
                box(D, x, s * (g + .015) / 2, (zb + top) / 2, .003, .015 - g, top - zb)
        else:
            box(D, x, 0, (zb + top) / 2, .003, .03, top - zb)
    for s in (-1, 1):
        cyl('chrome', .0046, -.036, .004, s * .058, 0, 12)
        cyl('chrome', .009, -.0375, -.036, s * .058, 0, 16)
        cyl('chrome', .0078, -.0445, -.0375, s * .058, 0, 6)
    save('mainCap')


def rods(box,cyl,save,tri):
    def shell(mat,h,ri,ro,stop,n):
        def loop(i):
            a=i*stop/n
            return [(r*cos(a),y,h+r*sin(a)) for r,y in ((ri,-.011),(ro,-.011),(ro,.011),(ri,.011))]
        for j in range(n):
            u,v=loop(j),loop(j+1)
            for k in range(4):
                tri(mat,u[k-1],v[k],v[k-1])
                tri(mat,u[k-1],u[k],v[k])
        if stop==P:
            for end in [loop(0)[::-1],loop(n)]:
                tri(mat,end[0],end[1],end[2])
                tri(mat,end[0],end[2],end[3])
    for length,suffix in ((.14478,""),(.1524,"600")):
        shell("brass",0,.025,.0265,P,32)
        shell("dark",0,.0265,.034,P,32)
        for s in (-1,1):
            box("dark",s*.038,0,.008,.014,.022,.016)
            cyl("chrome",.0052,.016,.0205,s*.038,0,6)
            cyl("chrome",.0042,-.026,.016,s*.038,0,12)
        step=(length-.041)/12
        for k in range(12):
            f=(k+.5)/12
            z,w=.028+step*(k+.5),.022+.018*(1-f)**2
            box("dark",0,0,z,w-.004,.008,step+.0002)
            for s in (-1,1):
                box("dark",s*(w/2-.003),0,z,.006,.022,step+.0002)
        shell("brass",length,.0115,.013,2*P,48)
        shell("dark",length,.013,.0185,2*P,48)
        save("conrod"+suffix)
