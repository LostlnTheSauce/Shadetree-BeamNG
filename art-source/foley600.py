from pathlib import Path
exec(Path("sound500.py").read_text(encoding="utf8").split("# Dry clutch")[0])
# Self-synthesized latch and fastener sounds.
start(.47)
for time,gain in [(.01,.65),(.072,.48),(.119,.87)]:
 hit(time,gain,[(132,.073,.39),(301,.034,.42),(996,.026,.27),(2443,.018,.19)])
buf+=band(90,480)*gate(.09,.31,.018,.17)*.13
finish("panel")
start(.56)
for i in range(28):
 hit(.04+.23*(i/28)**.83,.2,[(1100,.002,.45),(2500,.003,.43)])
buf+=.13*band(350,4300)*gate(.022,.26,.022,.04)+.08*band(175,1300)*gate(.27,.52,.06,.16)
hit(.302,.76,[(110,.06,.52),(330,.04,.26)])
finish("carton")
start(.8)
buf+=.115*band(720,4900)*(.74+.25*tone(6))*gate(.02,.75,.164,.16)
buf+=.053*tone(340+44*gate(.01,.61,.12,.14))*gate(.03,.71,.06,.17)
finish("sand")

