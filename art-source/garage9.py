"""Original sectional steel shutter, asymmetric safety stripes and hidden collision trial."""
def build(box, cyl, save):
    for label in ('slat', 'bottom', 'stripe'):
        box('rubber', 0, 0, -.135, 4.98, .052, .27)
        box('alloy', 0, 0, -.127, 4.96, .066, .254)
        for face in (-1, 1):
            for index in range(5):
                x = (index-2)*.973
                box('red' if label=='stripe' else 'ivory',x,face*.035,-.108,.95,.01,.216)
                box('dark' if label=='stripe' else 'chrome',x,face*.041,-.079,.88,.004,.009)
                if label=='bottom':
                    box('dark',x,face*.041,-.029,.31,.008,.058)
                    box('brass',x,face*.051,-.01,.26,.014,.02)
        save('door_'+label)
    # Dedicated low triangle proxy, recessed into existing solid walls.
    for x in (-3.33,4.98):
        box('dark',x,0,.02,.12,9,3.3)
    box('dark',.82,4.69,.02,8.25,.12,3.3)
    save('wall_trial')
