def build(box, cyl, save, pipe):
    W, D, H = .385, .65, .135
    # sump: stamped steel pan, origin at top flange centre, shallow front, deep rear well
    for x, y, w, d in ((0, D/2-.011, W, .022), (0, -D/2+.011, W, .022), (W/2-.011, 0, .022, D), (-W/2+.011, 0, .022, D)):
        box('dark', x, y, -.004, w, d, .008)
    box('dark', 0, -.1, -.04, .335, .43, .072)
    box('dark', 0, .2, -.0695, .335, .23, .131)
    pipe('dark', [(-.16, .085, -.076), (-.16, .1, -.11)], .008, 6)
    pipe('dark', [(.16, .085, -.076), (.16, .1, -.11)], .008, 6)
    for i in range(5):
        for s in (-1, 1):
            box('dark', s*.172, .11+i*.045, -.075, .01, .008, .1)
        box('dark', 0, .105+i*.045, -.137, .3, .008, .004)
    for i in range(3):
        box('dark', 0, -.27+i*.1, -.078, .3, .02, .004)
    for i in range(8):
        y = -.3+i*.6/7
        for s in (-1, 1):
            cyl('chrome', .0065, -.016, -.008, s*.181, y, 6)
    for x in (-.12, -.04, .04, .12):
        for s in (-1, 1):
            cyl('chrome', .0065, -.016, -.008, x, s*.314, 6)
    pipe('brass', [(0, .3145, -.112), (0, .33, -.112)], .013, 6)
    pipe('brass', [(0, .33, -.112), (0, .336, -.112)], .008, 6)
    box('dark', -.155, -.2, -.03, .025, .04, .03)
    save('sump')
    # sumpSeal: cork/rubber gasket ring with bolt tabs
    for x, y, w, d in ((0, D/2-.011, W, .022), (0, -D/2+.011, W, .022), (W/2-.011, 0, .022, D), (-W/2+.011, 0, .022, D)):
        box('rubber', x, y, .0025, w, d, .005)
    for s in (-1, 1):
        box('rubber', 0, s*.3, .0025, .3, .03, .005)
    save('sumpSeal')
    # oilPump: gear pump body, cover, drive boss and outlet
    box('alloy', 0, 0, .04, .085, .08, .08)
    box('alloy', 0, -.0415, .0425, .08, .005, .085)
    cyl('alloy', .018, .08, .085, 0, .01, 12)
    cyl('dark', .007, .085, .095, 0, .01, 6)
    for x, z in ((-.03, .012), (.03, .012), (-.03, .072), (.03, .072)):
        pipe('chrome', [(x, -.044, z), (x, -.05, z)], .005, 6)
    box('alloy', .035, .02, .0425, .015, .03, .085)
    box('brass', 0, .02, .002, .05, .04, .004)
    save('oilPump')
    # pickup: tube runs -Y then drops to a screened bell
    pipe('chrome', [(0, 0, 0), (0, -.1, 0), (0, -.16, -.02), (0, -.195, -.04)], .009, 10)
    box('chrome', 0, -.015, 0, .04, .006, .03)
    cyl('chrome', .045, -.052, -.036, 0, -.195, 16)
    cyl('dark', .042, -.06, -.052, 0, -.195, 16)
    cyl('chrome', .02, -.036, -.03, 0, -.195, 10)
    save('pickup')
    # oilFilter: spin-on canister hanging down from mount
    cyl('ivory', .04, -.105, -.008, 0, 0, 20)
    cyl('ivory', .036, -.11, -.105, 0, 0, 20)
    cyl('dark', .041, -.008, -.002, 0, 0, 20)
    cyl('rubber', .035, -.002, 0, 0, 0, 20)
    for i in range(10):
        box('blue', .039*__import__('math').cos(i*.628), .039*__import__('math').sin(i*.628), -.096, .006, .006, .012)
    box('blue', 0, .0, -.055, .081, .081*.0+.002, .05)
    save('oilFilter')
    # engineCradle: roll-around red steel stand, saddles at x±.20 z=.38
    for s in (-1, 1):
        box('red', s*.355, 0, .13, .04, .85, .05)
        box('red', 0, s*.405, .13, .67, .04, .05)
    box('red', 0, 0, .13, .67, .06, .05)
    for s in (-1, 1):
        x = s*.2
        box('red', x, 0, .255, .05, .05, .2)
        box('dark', x, 0, .358, .09, .1, .006)
        box('rubber', x, 0, .37, .08, .09, .018)
        for t in (-1, 1):
            pipe('red', [(x, t*.2, .155), (x, t*.025, .33)], .012, 8)
            pipe('red', [(s*.335, t*.03, .155), (x+s*.025, t*.02, .3)], .01, 8)
        for sy in (-1, 1):
            X, Y = s*.335, sy*.385
            box('dark', X, Y, .1, .07, .07, .01)
            cyl('chrome', .015, .085, .095, X, Y, 10)
            for f in (-1, 1):
                box('chrome', X+f*.026, Y, .068, .006, .03, .05)
            pipe('rubber', [(X-.02, Y, .046), (X+.02, Y, .046)], .045, 16)
            pipe('chrome', [(X-.03, Y, .046), (X+.03, Y, .046)], .008, 8)
    pipe('red', [(-.25, -.425, .155), (-.25, -.5, .55), (.25, -.5, .55), (.25, -.425, .155)], .014, 10)
    pipe('rubber', [(-.12, -.5, .55), (.12, -.5, .55)], .019, 10)
    box('dark', 0, .3, .16, .3, .14, .02)
    box('wood', 0, -.3, .162, .3, .14, .024)
    save('engineCradle')
