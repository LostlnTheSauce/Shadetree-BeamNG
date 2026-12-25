from pathlib import Path
exec(Path('sounds111.py').read_text().split("samples=[")[0].replace("stg_111","stg_155"))
sound('seat',.35,.21,(0,780,.85,.015,.64),(.018,1460,1,.032,.75),(.027,2670,.44,.024,.46))
sound('free',.28,.14,(0,498,1,.044,.84),(.036,1182,.57,.013,.38))
sound('catch',.14,.34,*[(i*.043,155+i*19,1-i*.12,.065,.73) for i in range(6)])
sound('lift',.09,.31,*[(i*.039,1350+i*40,.45 if i%3 else .81,.008,.64) for i in range(7)])
sound('tick',.07,.36,*[(i*.079,318,.71,.03,.24) for i in range(4)])
sound('drip',.072,.28,(0,938,.6,.035,.72),(.024,1361,1,.026,.8))

