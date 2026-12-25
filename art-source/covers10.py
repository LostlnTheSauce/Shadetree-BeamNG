def build(box, cyl, save, pipe):
    import math


    W, L, H = .138, .588, .096

    # gasket
    box('rubber', 0, 0, 0, W + .002, L + .002, .006)
    box('dark', 0, 0, .0005, W - .016, L - .016, .0056)

    # flange rail
    box('alloy', 0, 0, .006, W, L, .012)
    # machined rail faces, mirrored across X
    for sx in (-1, 1):
        box('chrome', sx * .0635, 0, .018, .007, L - .006, .0008)
        box('chrome', sx * .0675, 0, .006, .0012, L - .010, .011)
    for sy in (-1, 1):
        box('chrome', 0, sy * .292, .006, W - .010, .0012, .011)
        box('chrome', 0, sy * .287, .018, W - .010, .006, .0008)

    # lower skirt and main body
    box('alloy', 0, 0, .018, .112, .562, .006)
    box('alloy', 0, 0, .024, .100, .550, .044)
    box('alloy', 0, 0, .068, .088, .534, .016)
    # shoulder bands for contrast
    for sx in (-1, 1):
        box('dark', sx * .0495, 0, .040, .002, .546, .016)
        box('chrome', sx * .0445, 0, .067, .004, .530, .002)

    # faced bolt pads at x=+/-.055 (symmetric so either bank)
    ys = (-.24, -.08, .08, .24)
    for sx in (-1, 1):
        for y in ys:
            x = sx * .055
            cyl('alloy', .011, .018, .026, x, y, 16)
            cyl('chrome', .009, .026, .027, x, y, 16)
            cyl('dark', .0042, .0265, .0272, x, y, 16)
            # pad boss blending into body wall
            box('alloy', sx * .051, y, .018, .010, .018, .030)

    # side gussets between pads
    for sx in (-1, 1):
        for y in (-.16, 0, .16, -.278, .278):
            box('alloy', sx * .055, y, .018, .012, .005, .028)

    # longitudinal top fins, center channel left open
    for sx in (-1, 1):
        for x in (.020, .029, .038):
            box('alloy', sx * x, 0, .084, .0035, .500, .010)
            box('chrome', sx * x, 0, .094, .0028, .496, .0008)
        # fin end caps
    for sy in (-1, 1):
        box('alloy', 0, sy * .252, .084, .082, .006, .006)

    # transverse side fins on body walls
    for sx in (-1, 1):
        for i in range(-6, 7):
            y = i * .038
            if any(abs(y - p) < .016 for p in ys):
                continue
            box('alloy', sx * .051, y, .028, .004, .0035, .036)

    # enamel strip down center channel
    box('dark', 0, 0, .084, .018, .356, .003)
    box('red', 0, 0, .087, .014, .348, .0025)
    for sy in (-1, 1):
        box('ivory', 0, sy * .175, .087, .014, .002, .0025)

    # raised emblem plate
    box('chrome', 0, 0, .0895, .024, .070, .0025)
    box('dark', 0, 0, .092, .018, .062, .001)
    # 'V'
    z = .094
    pipe('brass', [(-.006, -.022, z), (0, -.006, z), (.006, -.022, z)], .0018, 8)
    # '8' as two stacked rings
    for cy, r in ((.010, .0045), (.020, .0045)):
        pts = [(r * math.cos(a), cy + r * math.sin(a), z)
               for a in [i * math.pi / 4 for i in range(9)]]
        pipe('brass', pts, .0016, 8)

    # breather and oil fill on center line
    cyl('rubber', .013, .084, .088, 0, .215, 16)
    cyl('chrome', .011, .088, .096, 0, .215, 16)
    cyl('dark', .006, .0955, .096, 0, .215, 16)
    cyl('rubber', .011, .084, .087, 0, -.215, 16)
    cyl('brass', .009, .087, .094, 0, -.215, 16)
    box('dark', 0, -.215, .094, .014, .003, .0015)

    # end-face machining bands
    for sy in (-1, 1):
        box('chrome', 0, sy * .2755, .030, .080, .0012, .030)
        box('dark', 0, sy * .2762, .046, .060, .0008, .004)
    save('cover')
