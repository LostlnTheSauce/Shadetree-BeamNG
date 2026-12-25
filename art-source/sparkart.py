def hole(box, cyl, save):
    # ---------------- empty plug hole (0.17.0) ----------------
    # Spot face, bright thread crest and dark bore, slightly enlarged so an
    # empty seat reads from the fender. Origin is the plug washer seat.
    cyl('alloy', 0.0160, -0.0020, 0.0012)                   # machined spot face
    cyl('chrome', 0.0090, 0.0012, 0.0017)                   # thread crest
    cyl('dark', 0.0072, 0.0017, 0.0022)                     # open bore
    save('plugHole')


def build(box, cyl, save):
    import math

    # ---------------- spark plug ----------------
    # hex at base (count=6 gives a true hex), porcelain insulator above
    cyl('chrome', 0.0115, 0.000, 0.002)                     # crush washer seat
    cyl('chrome', 0.012, 0.002, 0.011, count=6)             # 0.024 hex
    cyl('alloy', 0.0105, 0.011, 0.014)                      # shell crimp
    cyl('chrome', 0.0095, 0.014, 0.016)                     # crimp lip
    cyl('ivory', 0.0085, 0.016, 0.022)                      # porcelain shoulder
    for i in range(5):                                      # anti-flashover ribs
        zb = 0.022 + i * 0.006
        cyl('ivory', 0.0078, zb, zb + 0.0035)
        cyl('ivory', 0.0068, zb + 0.0035, zb + 0.006)
    cyl('ivory', 0.0062, 0.052, 0.056)                      # neck
    cyl('chrome', 0.0038, 0.056, 0.0585)                    # terminal stud
    cyl('chrome', 0.0050, 0.0585, 0.0625)                   # terminal nut
    cyl('chrome', 0.0040, 0.0625, 0.065)                    # nut crown
    box('dark', 0.0, 0.0082, 0.030, 0.003, 0.0006, 0.010)   # printed marking
    save('plug')
    hole(box, cyl, save)

    # ---------------- distributor body ----------------
    cyl('brass', 0.009, 0.000, 0.008, count=24)             # drive gear
    for i in range(12):                                     # gear teeth
        a = 2 * math.pi * i / 12
        box('brass', 0.0095 * math.cos(a), 0.0095 * math.sin(a), 0.004,
            0.003, 0.003, 0.008)
    cyl('chrome', 0.0055, 0.008, 0.030)                     # shaft
    cyl('alloy', 0.010, 0.012, 0.016)                       # shaft collar
    cyl('alloy', 0.013, 0.016, 0.030)                       # lower shank
    cyl('rubber', 0.0145, 0.026, 0.029)                     # o-ring
    cyl('alloy', 0.020, 0.030, 0.036)                       # mounting flange
    box('chrome', -0.026, 0.0, 0.033, 0.016, 0.010, 0.004)  # hold-down clamp
    cyl('chrome', 0.004, 0.033, 0.039, x=-0.030)            # clamp bolt
    cyl('alloy', 0.024, 0.036, 0.046)                       # housing taper
    cyl('alloy', 0.030, 0.046, 0.072)                       # housing bowl
    cyl('alloy', 0.032, 0.070, 0.076)                       # top rim
    for i in range(6):                                      # casting ribs
        a = 2 * math.pi * i / 6 + 0.3
        box('alloy', 0.031 * math.cos(a), 0.031 * math.sin(a), 0.058,
            0.004, 0.004, 0.022)
    # vacuum advance unit
    box('alloy', 0.034, 0.0, 0.064, 0.010, 0.010, 0.008)    # arm boss
    cyl('chrome', 0.012, 0.056, 0.074, x=0.034)             # diaphragm can
    cyl('chrome', 0.0125, 0.064, 0.066, x=0.034)            # can seam
    cyl('brass', 0.0025, 0.074, 0.080, x=0.036)             # vacuum nipple
    # cap clips
    for s in (1, -1):
        box('chrome', 0.0, s * 0.0335, 0.074, 0.006, 0.003, 0.016)
    box('brass', -0.0, -0.035, 0.066, 0.006, 0.006, 0.006)  # primary lead post
    # breaker plate, points, cam
    cyl('dark', 0.029, 0.076, 0.078)                        # breaker plate
    box('chrome', 0.012, 0.010, 0.080, 0.014, 0.004, 0.003) # points arm
    box('alloy', 0.005, 0.016, 0.080, 0.006, 0.006, 0.003)  # contact block
    cyl('blue', 0.005, 0.078, 0.086, x=-0.014, y=-0.012)    # condenser
    cyl('chrome', 0.0065, 0.076, 0.086, count=8)            # 8-lobe cam
    cyl('chrome', 0.0035, 0.086, 0.090)                     # shaft tip
    save('dist')

    # ---------------- rotor ----------------
    cyl('dark', 0.011, 0.000, 0.012)                        # hub
    cyl('dark', 0.0045, 0.000, 0.012)                       # bore shadow
    box('dark', 0.0, 0.0105, 0.006, 0.003, 0.002, 0.010)    # key flat
    box('dark', 0.019, 0.0, 0.0135, 0.038, 0.010, 0.003)    # arm
    box('dark', 0.020, 0.0, 0.0165, 0.004, 0.009, 0.003)    # rib
    box('brass', 0.022, 0.0, 0.0158, 0.034, 0.005, 0.0012)  # conductor strip
    box('brass', 0.038, 0.0, 0.0160, 0.004, 0.006, 0.004)   # tip electrode
    box('chrome', 0.004, 0.0, 0.0180, 0.008, 0.004, 0.004)  # center spring
    cyl('chrome', 0.0012, 0.017, 0.020)                     # spring button
    save('rotor')

    # ---------------- distributor cap ----------------
    cyl('red', 0.052, 0.000, 0.010)                         # skirt
    cyl('dark', 0.050, 0.000, 0.002)                        # inner edge shadow
    cyl('red', 0.048, 0.010, 0.036)                         # body
    cyl('red', 0.044, 0.036, 0.044)                         # shoulder
    cyl('red', 0.038, 0.044, 0.050)                         # dome
    for s in (1, -1):                                       # clip latches
        box('chrome', 0.0, s * 0.051, 0.006, 0.008, 0.003, 0.012)
    box('red', 0.051, 0.0, 0.005, 0.004, 0.006, 0.010)      # locating tab
    # eight wire towers starting on +X
    for i in range(8):
        a = 2 * math.pi * i / 8
        x, y = 0.040 * math.cos(a), 0.040 * math.sin(a)
        cyl('red', 0.0090, 0.030, 0.056, x=x, y=y)
        cyl('red', 0.0075, 0.056, 0.062, x=x, y=y)
        cyl('brass', 0.0040, 0.058, 0.0635, x=x, y=y)
        cyl('dark', 0.0022, 0.060, 0.064, x=x, y=y)         # socket
    # coil tower
    cyl('red', 0.013, 0.044, 0.058)
    cyl('red', 0.010, 0.058, 0.065)
    cyl('brass', 0.0045, 0.060, 0.0645)
    cyl('dark', 0.0025, 0.062, 0.065)
    save('cap')

    # ---------------- ignition coil ----------------
    cyl('dark', 0.034, 0.000, 0.004)                        # bottom pan
    cyl('alloy', 0.038, 0.004, 0.100)                       # canister
    for z in (0.006, 0.098):                                # rolled seams
        cyl('alloy', 0.0395, z - 0.002, z + 0.002)
    for z in (0.028, 0.074):                                # mounting bands
        cyl('chrome', 0.042, z - 0.005, z + 0.005)
    box('chrome', -0.046, 0.0, 0.051, 0.010, 0.018, 0.060)  # bracket ears
    for z in (0.034, 0.068):
        cyl('chrome', 0.003, z - 0.003, z + 0.003, x=-0.048)
    box('paper', 0.0, 0.0382, 0.052, 0.040, 0.001, 0.030)   # label
    box('red', 0.0, 0.0386, 0.058, 0.030, 0.0008, 0.006)    # label stripe
    cyl('dark', 0.036, 0.100, 0.108)                        # bakelite cap
    cyl('dark', 0.030, 0.108, 0.112)
    cyl('dark', 0.012, 0.112, 0.118)                        # HT tower
    cyl('brass', 0.005, 0.114, 0.120)                       # HT socket
    cyl('dark', 0.0025, 0.117, 0.120)
    for s, mat in ((1, 'brass'), (-1, 'brass')):            # primary studs
        cyl('dark', 0.006, 0.112, 0.114, x=s * 0.022)
        cyl(mat, 0.0025, 0.112, 0.119, x=s * 0.022)
        cyl(mat, 0.0045, 0.114, 0.116, x=s * 0.022, count=6)
    box('red', 0.022, 0.009, 0.1125, 0.004, 0.004, 0.001)   # + mark
    save('coil')

    # ---------------- timing light (points +Y) ----------------
    # handle
    box('rubber', 0.0, -0.064, 0.050, 0.028, 0.034, 0.094)
    for i in range(6):                                      # grip ribs
        z = 0.016 + i * 0.013
        box('rubber', 0.0, -0.0465, z, 0.030, 0.003, 0.004)
    box('dark', 0.0, -0.064, 0.003, 0.032, 0.038, 0.006)    # butt cap
    # barrel
    box('dark', 0.0, -0.016, 0.122, 0.046, 0.168, 0.048)    # main body
    box('dark', 0.0, -0.016, 0.148, 0.036, 0.150, 0.006)    # top spine
    box('red', 0.0, -0.016, 0.1225, 0.0465, 0.120, 0.004)   # side stripe
    box('paper', 0.0, -0.040, 0.1515, 0.022, 0.040, 0.001)  # top label
    # trigger + guard
    box('red', 0.0, -0.036, 0.086, 0.010, 0.008, 0.020)
    box('dark', 0.0, -0.024, 0.080, 0.008, 0.004, 0.030)
    box('dark', 0.0, -0.034, 0.066, 0.008, 0.026, 0.004)
    # head / reflector
    box('chrome', 0.0, 0.080, 0.122, 0.060, 0.020, 0.062)  # bezel
    box('dark', 0.0, 0.068, 0.122, 0.052, 0.006, 0.054)     # collar
    box('glow', 0.0, 0.0905, 0.122, 0.048, 0.002, 0.048)   # xenon tube glow
    box('glass', 0.0, 0.0985, 0.122, 0.052, 0.003, 0.052)  # lens
    for i in range(3):                                      # lens fresnel bars
        box('chrome', 0.0, 0.0995, 0.106 + i * 0.016, 0.050, 0.001, 0.001)
    # rear vents + cord
    for i in range(4):
        box('alloy', 0.0, -0.1005, 0.110 + i * 0.008, 0.030, 0.002, 0.003)
    box('rubber', 0.0, -0.064, -0.0, 0.010, 0.010, 0.0) if False else None
    box('rubber', 0.0, -0.090, 0.008, 0.008, 0.020, 0.008)  # strain relief
    box('red', 0.008, -0.098, 0.004, 0.005, 0.004, 0.008)   # battery leads
    box('dark', -0.008, -0.098, 0.004, 0.005, 0.004, 0.008)
    box('blue', 0.0, -0.098, 0.004, 0.005, 0.004, 0.008)    # inductive lead
    save('strobe')
