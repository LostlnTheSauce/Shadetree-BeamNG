def build(box, cyl, save, pipe):
    import math

    # ---------------- serviceTray: workshop parts table ----------------


    W, D = 1.20, 0.95
    top_t = 0.04
    floor = -0.89

    # Wood top, flat surface at z=0
    box('wood', 0, 0, -top_t, W, D, top_t)
    # Graphite edge band under top
    box('dark', 0, 0, -top_t - 0.015, W - 0.02, D - 0.02, 0.015)

    # Red cabinet body under top
    cab_w, cab_d = 1.12, 0.87
    cab_bot = -0.36
    cab_top = -top_t - 0.015
    box('red', 0, 0, cab_bot, cab_w, cab_d, cab_top - cab_bot)
    # Graphite base rail under cabinet
    box('dark', 0, 0, cab_bot - 0.02, cab_w + 0.01, cab_d + 0.01, 0.02)

    # Legs, graphite, with rubber feet on the floor
    foot_h = 0.012
    leg = 0.06
    lx, ly = W / 2 - 0.04, D / 2 - 0.04
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * lx, sy * ly
            cyl('rubber', 0.035, floor, floor + foot_h, x, y, 16)
            box('dark', x, y, floor + foot_h, leg, leg, cab_top - (floor + foot_h))

    # Lower shelf, wood on graphite stretchers
    shelf_z = -0.76
    box('dark', 0, ly, shelf_z - 0.03, 2 * lx - leg, 0.04, 0.03)
    box('dark', 0, -ly, shelf_z - 0.03, 2 * lx - leg, 0.04, 0.03)
    box('dark', lx, 0, shelf_z - 0.03, 0.04, 2 * ly - leg, 0.03)
    box('dark', -lx, 0, shelf_z - 0.03, 0.04, 2 * ly - leg, 0.03)
    box('wood', 0, 0, shelf_z, 2 * lx - leg, 2 * ly - leg, 0.025)

    # Drawers on +Y face: two rows of three
    front_y = cab_d / 2
    dw, dh, dt = 0.34, 0.13, 0.02
    gap_z = 0.03
    row_tops = [cab_top - 0.012, cab_top - 0.012 - dh - gap_z]
    for zt in row_tops:
        zb = zt - dh
        zc = zb + dh / 2
        for x in (-0.37, 0.0, 0.37):
            # Drawer front, slightly proud of cabinet
            box('red', x, front_y + dt / 2, zb, dw, dt, dh)
            # Graphite reveal line around front
            box('dark', x, front_y + 0.001, zb - 0.004, dw + 0.008, 0.002, 0.004)
            # Polished chrome pull: bar on two standoffs
            hy0 = front_y + dt
            hy1 = hy0 + 0.025
            for hx in (x - 0.06, x + 0.06):
                pipe('chrome', [(hx, hy0, zc), (hx, hy1, zc)], 0.005, 12)
            pipe('chrome', [(x - 0.075, hy1, zc), (x + 0.075, hy1, zc)], 0.007, 12)
            # Brass label holder above pull
            box('brass', x, hy0 + 0.002, zc + 0.03, 0.08, 0.004, 0.025)
            box('paper', x, hy0 + 0.0045, zc + 0.034, 0.068, 0.001, 0.017)

    # ---------------- union: hex quick disconnect ----------------
    save('serviceTray')

    R = 0.021
    H = 0.04
    z0 = 0.0
    # Brass bodies top and bottom
    cyl('brass', R * 0.72, z0, z0 + 0.010, 0, 0, 16)
    cyl('brass', R * 0.72, z0 + 0.030, z0 + H, 0, 0, 16)
    # Dark steel hex flats
    cyl('dark', R, z0 + 0.010, z0 + 0.018, 0, 0, 6)
    cyl('dark', R, z0 + 0.022, z0 + 0.030, 0, 0, 6)
    # Brass collar between hexes
    cyl('brass', R * 0.82, z0 + 0.018, z0 + 0.022, 0, 0, 16)
    # Bore
    cyl('dark', R * 0.38, z0 + H, z0 + H + 0.0005, 0, 0, 16)
    cyl('dark', R * 0.38, z0 - 0.0005, z0, 0, 0, 16)
    # Red latch on the side of the collar
    box('red', R * 0.95, 0, z0 + 0.016, 0.008, 0.012, 0.008)
    box('red', R * 1.15, 0, z0 + 0.019, 0.004, 0.010, 0.014)
    save('union')
