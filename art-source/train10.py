def build(box, cyl, save, pipe):
    import math

    # ---------- ROCKER ----------
    # main forged beam
    box('blue', 0.0, 0.0, 0.006, 0.084, 0.016, 0.014)
    # raised center boss around pivot
    box('blue', 0.0, 0.0, 0.004, 0.026, 0.024, 0.018)
    # roller-end cheeks (forked tip)
    box('blue', 0.040, -0.013, 0.002, 0.018, 0.006, 0.016)
    box('blue', 0.040, 0.013, 0.002, 0.018, 0.006, 0.016)
    # adjuster-end pad
    box('blue', -0.042, 0.0, 0.004, 0.016, 0.016, 0.016)
    # golden roller tip and axle
    pipe('brass', [(0.043, -0.0095, 0.007), (0.043, 0.0095, 0.007)], 0.007, 16)
    pipe('chrome', [(0.043, -0.016, 0.007), (0.043, 0.016, 0.007)], 0.0022, 10)
    # pivot trunnion through the boss
    pipe('alloy', [(0.0, -0.016, 0.013), (0.0, 0.016, 0.013)], 0.0055, 14)
    # central pivot stud and hex nut
    cyl('chrome', 0.0035, 0.0, 0.020)
    cyl('chrome', 0.010, 0.020, 0.028, count=6)
    cyl('dark', 0.004, 0.0275, 0.028, count=12)
    # adjuster screw with hex jam nut
    cyl('chrome', 0.0035, 0.0, 0.026, x=-0.046, count=16)
    cyl('chrome', 0.0045, 0.0, 0.002, x=-0.046, count=16)
    cyl('alloy', 0.0055, 0.020, 0.026, x=-0.046, count=6)
    save('rocker')

    # ---------- SPRING ----------
    # base seat / locator cup
    cyl('dark', 0.017, 0.0, 0.002, count=32)
    cyl('dark', 0.011, 0.002, 0.004, count=32)
    # outer coil
    turns, steps = 6.5, 10
    z0, z1, rc, wire = 0.0045, 0.0525, 0.0145, 0.0025
    n = int(turns * steps)
    pts = []
    for i in range(n + 1):
        t = i / n
        a = t * turns * 2 * math.pi
        pts.append((rc * math.cos(a), rc * math.sin(a), z0 + (z1 - z0) * t))
    pipe('chrome', pts, wire, 8)
    # flat ground end coils
    pipe('chrome', [(rc, 0, z0), (0, rc, z0), (-rc, 0, z0)], wire, 8)
    # inner damper spring, opposite wind
    turns2, ri, w2 = 9.0, 0.0095, 0.0013
    n2 = int(turns2 * steps)
    pts2 = []
    for i in range(n2 + 1):
        t = i / n2
        a = -t * turns2 * 2 * math.pi
        pts2.append((ri * math.cos(a), ri * math.sin(a), 0.004 + 0.049 * t))
    pipe('alloy', pts2, w2, 6)
    # retainer with step and keeper collar
    cyl('chrome', 0.0165, 0.0525, 0.0555, count=32)
    cyl('chrome', 0.0115, 0.0555, 0.0590, count=32)
    cyl('dark', 0.0045, 0.0480, 0.0600, count=16)
    cyl('alloy', 0.0025, 0.0400, 0.0600, count=12)
    save('spring')

    # ---------- PUSHROD ----------
    r = 0.004
    # lower ball end
    cyl('chrome', 0.0015, 0.0, 0.0008, count=16)
    cyl('chrome', 0.0030, 0.0008, 0.0022, count=16)
    cyl('chrome', r, 0.0022, 0.0045, count=16)
    # tube shank
    cyl('chrome', 0.0034, 0.0045, 0.1075, count=16)
    # upper ball end
    cyl('chrome', r, 0.1075, 0.1098, count=16)
    cyl('chrome', 0.0030, 0.1098, 0.1112, count=16)
    cyl('chrome', 0.0015, 0.1112, 0.1120, count=16)
    # oil hole marks
    cyl('dark', 0.0009, 0.1116, 0.11205, count=8)
    save('rod')

    # ---------- LIFTER ----------
    R = 0.011
    # roller wheel and axle at the base
    pipe('brass', [(-0.0045, 0, 0.0055), (0.0045, 0, 0.0055)], 0.0055, 16)
    pipe('chrome', [(-0.0105, 0, 0.0055), (0.0105, 0, 0.0055)], 0.0016, 10)
    # fork legs holding the roller
    box('alloy', -0.0078, 0.0, 0.002, 0.005, 0.012, 0.008)
    box('alloy', 0.0078, 0.0, 0.002, 0.005, 0.012, 0.008)
    # body
    cyl('alloy', R, 0.010, 0.014, count=32)
    cyl('dark', R - 0.0006, 0.014, 0.017, count=32)   # oil band groove
    cyl('alloy', R, 0.017, 0.027, count=32)
    # anti-rotation flat / link bar tab
    box('dark', 0.0, 0.0102, 0.018, 0.012, 0.0016, 0.006)
    # oil feed hole
    pipe('dark', [(0.0, -0.0108, 0.0155), (0.0, -0.0114, 0.0155)], 0.0012, 8)
    # plunger, lock ring and pushrod cup
    cyl('chrome', 0.0095, 0.027, 0.0285, count=32)
    cyl('dark', 0.0085, 0.0285, 0.029, count=32)
    cyl('chrome', 0.0065, 0.029, 0.030, count=24)
    cyl('dark', 0.0035, 0.0295, 0.03005, count=16)
    save('lifter')
