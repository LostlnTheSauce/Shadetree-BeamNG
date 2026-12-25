def build(box, cyl, save):
    W, D = 0.85, 0.56
    hx, hy = W / 2, D / 2
    zf, zt = -0.9, 0.0

    # ---- caster wheels (trailing toward -Y) ----
    for cx in (-hx + 0.06, hx - 0.06):
        for cy in (-hy + 0.07, hy - 0.07):
            box('alloy', cx, cy, -0.805, 0.07, 0.07, 0.01)
            cyl('chrome', 0.012, -0.83, -0.81, cx, cy, 24)
            wy = cy - 0.018
            for sx in (-0.017, 0.017):
                box('chrome', cx + sx, cy - 0.008, -0.835, 0.005, 0.05, 0.045)
            for d, h in ((0.08, 0.035), (0.068, 0.06), (0.05, 0.072), (0.035, 0.08)):
                box('rubber', cx, wy, -0.86, 0.026, d, h)
            box('alloy', cx, wy, -0.86, 0.03, 0.018, 0.018)

    # ---- cabinet frame (charcoal) ----
    box('dark', 0, 0, -0.79, W, D, 0.02)
    for px in (-hx + 0.015, hx - 0.015):
        for py in (-hy + 0.015, hy - 0.015):
            box('dark', px, py, -0.415, 0.03, 0.03, 0.77)
    box('red', -hx + 0.004, 0, -0.415, 0.008, D - 0.03, 0.73)
    box('red', hx - 0.004, 0, -0.415, 0.008, D - 0.03, 0.73)
    box('dark', 0, hy - 0.004, -0.415, W - 0.03, 0.008, 0.73)
    box('dark', 0, 0, -0.415, W - 0.04, D - 0.04, 0.72)
    # side racing stripes and badge
    for sx in (-hx - 0.001, hx + 0.001):
        box('ivory', sx, 0, -0.15, 0.004, D - 0.06, 0.012)
        box('dark', sx, 0, -0.17, 0.004, D - 0.06, 0.008)

    # ---- drawers facing -Y ----
    fy = -hy - 0.004
    drawers = ((-0.115, 0.11), (-0.245, 0.13), (-0.405, 0.17), (-0.625, 0.25))
    for zc, h in drawers:
        box('red', 0, fy, zc, W - 0.07, 0.012, h - 0.012)
        box('dark', 0, fy - 0.002, zc + h / 2 - 0.003, W - 0.07, 0.008, 0.006)
        box('chrome', 0, fy - 0.025, zc + h * 0.18, 0.34, 0.014, 0.014)
        for bx in (-0.165, 0.165):
            box('chrome', bx, fy - 0.014, zc + h * 0.18, 0.016, 0.022, 0.016)
        box('paper', -0.29, fy - 0.007, zc + h * 0.18, 0.08, 0.002, 0.03)
    box('ember', 0, fy - 0.004, -0.05, 0.22, 0.004, 0.028)
    box('glow', 0, fy - 0.006, -0.05, 0.18, 0.003, 0.012)

    # ---- push handle on +X ----
    for py in (-0.18, 0.18):
        box('chrome', hx + 0.03, py, -0.06, 0.06, 0.018, 0.018)
    box('chrome', hx + 0.06, 0, -0.06, 0.022, 0.42, 0.022)
    box('rubber', hx + 0.06, 0, -0.06, 0.026, 0.26, 0.026)

    # ---- top deck, z top = 0 ----
    box('alloy', 0, 0, -0.025, W, D, 0.05)
    box('dark', 0, 0, -0.002, W - 0.03, D - 0.03, 0.004)
    for ex, ey, w, d in ((0, -hy + 0.01, W, 0.02), (0, hy - 0.01, W, 0.02),
                         (-hx + 0.01, 0, 0.02, D), (hx - 0.01, 0, 0.02, D)):
        box('red', ex, ey, 0.02, w, d, 0.04)

    # ---- 8 plug sockets at y=-.20 ----
    box('dark', 0, -0.20, 0.006, 0.80, 0.10, 0.012)
    for i in range(8):
        x = -0.35 + i * 0.10
        cyl('red', 0.036, 0.0, 0.014, x, -0.20, 32)
        cyl('dark', .018, .014, .015, x, -.20, 16)
        box('brass', x, -0.245, 0.013, 0.03, 0.006, 0.014)

    # ---- distributor compartments at y=.02 ----
    xs = (-0.30, -0.10, 0.10, 0.30)
    box('red', 0, 0.02, 0.004, 0.80, 0.18, 0.008)
    box('dark', 0, -0.07, 0.03, 0.80, 0.008, 0.06)
    box('dark', 0, 0.11, 0.03, 0.80, 0.008, 0.06)
    for wx in (-0.40, -0.20, 0.0, 0.20, 0.40):
        box('dark', wx, 0.02, 0.03, 0.008, 0.18, 0.06)
    for x in xs:
        box('dark',x,.02,.009,.17,.14,.002)
        box('ivory',x,-.065,.045,.08,.003,.02)
    for i in range(8):
        x=-.35+i*.1
        cyl('rubber',.025,0,.011,x,.20,20)
        cyl('brass',.012,.011,.012,x,.20,16)
    save('organizer')
