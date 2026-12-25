-- Customer observations for the laptop, phone and work card. Keep these
-- short enough to leave room for a second symptom on an engine ticket.
local C={engine={},service={}}
local E,S=C.engine,C.service

E.jetclog={
 "Idles fine. The longer I hold it on a hill, the worse it pulls.",
 "Bought gas from an old farm tank. Now it surges at highway speed.",
 "Skipped the fuel filter last summer. It fades as soon as the road climbs.",
 "Starts right up, then runs out of breath halfway down the straight.",
 "Dragged this out of storage. It hunts whenever I hold a steady forty.",
 "Nice and smooth in the driveway. Try pulling the trailer and it starts bucking.",
 "Tried two tanks of fresh gas. Still starts surging on the long climb home.",
 "Found rust in my old filter. The engine won't hold speed uphill.",
}
E.pumptear={
 "Roll onto the throttle and it's fine. Punch it and it nearly dies.",
 "Leaving a light, there's a pause before it catches. Pulls hard after that.",
 "Give the pedal a quick tap and it coughs. It never misses at cruising speed.",
 "I need to feather the gas to get moving. Runs well once I get it rolling.",
 "I can rev it slowly all day. Snap the throttle and it falls flat for a beat.",
 "The first jab at the pedal gets me a big gulp of air and very little else.",
 "Pulling away from a stop feels like somebody shut the key off for a second.",
 "Misses a beat when I floor it to pass. Then everything comes back.",
}
E.pvsplit={
 "It sneezed through the carb. Now it smokes black every time I stop.",
 "It keeps loading up in traffic. Both idle screws are nearly closed.",
 "Every plug is black. A fresh set lasted until the next long stoplight.",
 "It drinks gas in town and the exhaust stings my eyes at idle.",
 "Winding the mixture screws in hardly changes the idle. What am I missing?",
 "Since that backfire it's been running rich. Pulls better at speed.",
 "Even after half an hour on the freeway, the exhaust stinks at a red light.",
 "Runs like it's drowning at idle. Cracking the throttle clears it up.",
}
E.wetbowl={
 "Smells like gas after parking. The front of the intake is stained.",
 "Replaced the feed line twice. I still smell fuel every time I park.",
 "The air cleaner's dry. There's a shiny patch on the casting down below.",
 "Fuel collects on the intake lip when I prime it. Haven't run it since.",
 "It sat all winter. Now the whole garage smells like a gas can.",
 "The fuel smell came back. It's strongest right after I shut it off.",
 "Tightened the inlet fitting. The bottom of the carb is still wet.",
 "There's a dark stripe under the air cleaner and it smells of raw fuel.",
}
E.plug={
 "Every red light, the mirror shakes. Smells like gas back by the tailpipe.",
 "It spins over fine. When it catches, you can hear it skip a beat.",
 "Feels like one cylinder sleeps in every morning. The exhaust smells raw.",
 "The idle got rough enough to rattle the keys hanging from the ignition.",
 "I hear a little hiccup at the exhaust. Gets worse when I give it gas.",
 "Used to fire right up. Now it stutters and stinks up the driveway.",
 "There's a steady miss at idle. My eyes water if I leave it running in the garage.",
 "I can feel it skipping through the seat, even sitting in neutral."
}
E.lifter={
 "It starts ticking about halfway home. I can hear it over the radio by then.",
 "There's a light tap up high somewhere. Speeds up with the motor.",
 "Sounds like a typewriter on one side when I'm waiting at the light.",
 "Once the oil warms up, one little tick stands out above all the others.",
 "I thought it was the fan. With the hood up it's louder over one head.",
 "It ticks on the way in for gas and keeps ticking when I start it back up.",
 "A sharp tap comes and goes up top. Yesterday it stayed the whole drive.",
 "There's a click keeping time with the motor. Loudest at hot idle."
}
E.spring={
 "It's fine around town. Wind it past 4,500 and it starts breaking up.",
 "I have to shift early now. It's like somebody shuts it off near the top.",
 "Pulls clean off the line, then sputters at the same revs in every gear.",
 "It starts missing near the end of a hard pull. Shift up and it clears.",
 "The tach gets a little past four grand and the motor goes ragged on me.",
 "Tried passing on the grade. It wound up, started popping and quit pulling.",
 "It'll cruise all day. Run it out in second and it feels like a rev limiter.",
 "There's a flutter high in the revs. Comes right back if I wind it up again."
}
E.invalve={
 "It sneezes up through the air cleaner when I ease away from a stop.",
 "There's a soft pop under the hood at idle. Twice it coughed and stalled.",
 "There's a chuffing under the hood at idle. I lose it once I'm moving.",
 "First bit of throttle gets a cough out of the air cleaner and a stumble.",
 "It sounds like somebody tapping the air cleaner lid from underneath.",
 "The idle skips. There's a little chuff on top of the motor with each miss.",
 "It sneezes backing out of the driveway, then shivers at the stop sign.",
 "I thought it was going to quit at the light. Something popped and it caught itself."
}
E.exvalve={
 "One puff at the tailpipe keeps coming out louder than the rest.",
 "It shivers at idle. Walking around behind it, I can hear a steady putt.",
 "It's losing speed on the grade and there's a strange beat in the exhaust.",
 "The exhaust has a soft thump every couple of turns. Feels down on power.",
 "A neighbor asked if I'd built it for the strip. That's how uneven it idles now.",
 "I hear a little pop out back each time the engine stumbles.",
 "The idle sounds lopsided from behind. Takes more pedal to get up the hill.",
 "There's a regular skip in the exhaust. I can hear it best backing up."
}
E.gasket={
 "I keep filling the overflow bottle and never find a puddle.",
 "It runs a little rough after sitting overnight. The coolant's lower every time I look.",
 "There's a sweet smell out back on cold mornings. It's gone after a few miles.",
 "It pushed coolant out again on the grade. Fine on the way back down.",
 "It leaves a pale haze on the first start and the radiator keeps coming up low.",
 "I had to add coolant twice this week. I can't see a drip anywhere.",
 "The garage smells like pancake syrup after I back it out. Took a quart of coolant too.",
 "It spits coolant into the bottle every time I work it hard."
}
E.chain={
 "First start of the day, there's a short rattle right behind the fan.",
 "It clatters as it catches. My neighbor says he can tell when I leave for work.",
 "A loose metal rattle comes from the front when I let off the gas.",
 "Sounds like a handful of change up front for a second when it catches.",
 "It rattles out front after sitting overnight. The idle's getting uneven too.",
 "It's lazier than it was last year. I hear a clack when I blip it.",
 "Starts with a clatter. By the time I get around to the hood it's quiet.",
 "There's a slap behind the pulleys as the revs come back down."
}
E.bearing={
 "It knocks down low at the end of a run. The oil light winks at idle.",
 "The oil's full. I still hear a hard knock under the motor when it's hot.",
 "There's a sharp rap when I pick up the throttle after a long drive.",
 "I heard it knocking in line for fuel. The oil pressure gauge was way down.",
 "It sounds fine leaving home. Coming back, there's a knock in time with the motor.",
 "I changed the oil to quiet it down. The knock was back by the weekend.",
 "After a long pull the oil pressure drops and I get a knock at the light.",
 "I shut it down when that hot ticking turned into a knock underneath."
}
E.pump={
 "Oil pressure looks good at startup. Once it's warm, it drops almost to zero at idle.",
 "The oil light comes on in traffic and the whole top end starts rattling.",
 "The dipstick reads full. The oil pressure gauge still drops out after a long run.",
 "Oil pressure comes back with a little throttle. At hot idle everything taps.",
 "I heard both sides clattering at once. Looked down and the oil light was on.",
 "It takes more revs every week to keep the oil light off once it's warm.",
 "Hot restart, hardly any oil pressure. There's a lot of noise up top too.",
 "By the last stop on my route, the oil pressure gauge is sitting on the bottom peg."
}
E.rings={
 "I'm adding oil every other fill-up and leaving blue smoke up the grade.",
 "My buddy followed me home. He says it puffs blue when I get on it.",
 "It smells hot and oily when I stop. I go through a quart in 500 miles.",
 "I keep a bottle of oil in the cab now. The tailpipe's greasy inside.",
 "Ran it hard yesterday. Blue haze in the mirror and the dipstick's low again.",
 "It uses a lot of oil. My jacket smells of it by the time I get home.",
 "I have to top it off between trips. It smokes blue under a load.",
 "The exhaust smells like a burnt frying pan. Whoever's behind me backs off."
}
E.cam={
 "It used to pull that hill easily. Now the whole motor feels flat.",
 "I've lost power over the last few months. It won't hold a smooth idle either.",
 "It's slow getting up to speed. No smoke, no knock, just tired.",
 "It never gets into its stride anymore. There's a soft miss at idle too.",
 "Feels like it can't take a full breath. Used to pick up when I put my foot down.",
 "It shakes at idle and takes most of the on-ramp to get going.",
 "I can hear it running uneven in the driveway. It's getting weaker every trip.",
 "It's lost its punch. Two tune-ups and it's the same every time."
}
E.mains={
 "There's a low rumble I can feel in the floor, even standing still.",
 "Oil pressure's low on the road now too. Sounds heavy down in the block.",
 "It's got a deep thud under load. The oil pressure gauge never gets where it used to.",
 "At first I felt it in my boots. Now I can hear it rumbling at idle.",
 "I had the oil pressure gauge checked. Still low at speed with a deep rumble underneath.",
 "It sounds like a truck idling next to me. Goes away when I shut mine off.",
 "There's a dull pounding right through the floor and the oil pressure's down.",
 "It growls when it pulls the trailer. I can feel it through the pedals."
}
E.bore={
 "It ran hot last summer. Ever since, it slaps when it's cold and burns oil.",
 "First thing in the morning there's a hollow clack and a puff of blue smoke.",
 "It boiled over on the way home. Now it smokes and rattles until it's warm.",
 "There's a hollow slap from the block on cold starts. Oil use has gone up.",
 "It got hot enough to quit once. Been adding oil between changes ever since.",
 "I can hear a clack deep in the motor as it warms up. It smokes out back too.",
 "The noise fades as it warms up. The blue haze hangs around a lot longer.",
 "It started burning oil after a bad overheat. Sounds loose for the first mile."
}

E.pushrod={
 "I missed a shift and the revs took off. Now there's a tick on one side.",
 "It started tapping after I wound it out in low. There's a steady miss too.",
 "The motor overrevved once. It's idled rough with a click up top ever since.",
 "I heard one loud clack on a downshift. Now it skips a beat and taps.",
 "It went past the red line and came back with a tick I can't place.",
 "There's a tap on one bank right from startup. It shakes at idle.",
 "I let it wind up too far. The idle's gone uneven and I hear a little clack.",
 "It ticked all the way home after a bad shift. Feels a little weak now."
}
E.lidseal={
 "There's a wisp of smoke under the hood where the exhaust gets hot.",
 "Stopped at a light and smelled burning oil. The dipstick's hardly moved.",
 "After a run I can smell oil through the vents. It's damp high on one side.",
 "I wiped the exhaust clean. By the next trip there was oil on top again.",
 "When I park, a little smoke curls up from the side of the head.",
 "It smells like frying oil after ten minutes. Nothing on the ground when I park.",
 "It gets smoky under the hood at a long stop. Clears once I pull away.",
 "A drop sizzles on the exhaust now and then. I can smell it from the seat."
}
E.waterpump={
 "I keep finding little green dots on the fan blades. Coolant's down again.",
 "There's a sweet smell through the vents. The carpet's dry and the heater works.",
 "It leaves a few drops of green under the nose after I shut it off.",
 "I've had to add coolant twice. There's dried spray inside the fan shroud.",
 "There's a green trail down the front of the motor. I lose it in the brackets.",
 "Every drive leaves fresh coolant on the front pulleys. Where's it coming from?",
 "There was a stripe of green under the hood, right in line with the fan.",
 "The radiator's been low all week. I smell it as soon as I open the hood."
}
E.frontseal={
 "There's oil on the belt again. I wiped that lower pulley clean yesterday.",
 "Found oil flung up the front of the motor in a neat little arc.",
 "The belt keeps picking up oil down low. Both heads look dry.",
 "It leaves a stripe of oil under the hood when I wind it up.",
 "The front of the motor gets oily almost as soon as I start it.",
 "I parked on clean concrete. The spots are all up near the front bumper.",
 "There's a fine oily spray up front. It's on the hoses, the belt, everything.",
 "I cleaned the motor. A short drive put oil spots right back on the belts."
}
E.timingseal={
 "There's a thin line of oil down the front that ends on the lip of the pan.",
 "I thought the pan was leaking. Then I saw oil running down from above it.",
 "The front of the block keeps getting wet along one edge.",
 "First drop shows up on the front corner of the pan after a drive.",
 "There's oil down behind the fan. The belt itself looks clean.",
 "Oil shows up low on the front of the motor. The top looks clean.",
 "I keep wiping oil off the front of the pan. It's wet higher up too.",
 "Found an oily streak beside the bottom pulley after I washed the engine."
}
E.panseal={
 "A few drops on the driveway every night. The sides of the block look dry.",
 "Even a short drive leaves a spot. Everything down there is wet by now.",
 "I changed the drain plug washer. There was a new spot the next morning.",
 "A drop hangs off the bottom after I park. It's dry up by the heads.",
 "Oil collects on the rim of the pan and drips onto the crossmember.",
 "I cleaned underneath and went for a drive. There's oil along one whole side.",
 "It leaves a little row of oil spots under the engine when it sits.",
 "It drips from somewhere in the middle. I can't tell how far it ran to get there."
}
E.conrod={
 "It quit in deep water. It runs again, but it shakes and barely pulls.",
 "It's had a steady shake ever since I came home through that storm.",
 "It stopped dead once while it was cranking. Fired on the next try and it's been rough since.",
 "I hit standing water hard. It coughed, stalled and came back down on power.",
 "There's a shake under load. My son swears he only drove it through a puddle.",
 "It feels weak on the hills and shakes. New plugs and wires made no difference.",
 "It shudders pulling away. I've been through some deep water this month.",
 "Pulled it out of a flooded underpass. Runs uneven even after drying out."
}

-- Bay 2 template ids are part of the save format. Several distinct faults
-- present the same way. Share the whole list so wording never gives them away.
S[1]={
 "Every stop ends with a grinding sound up front. It's getting louder.",
 "Sounds like I'm dragging metal under the nose when I step on the pedal.",
 "Both front wheels make a racket slowing down for the turn into my street.",
 "There's a scrape from the front for the last few feet before I stop.",
 "It started as a squeak. Now I feel it grinding through the brake pedal.",
 "I hear metal rubbing up front even on a gentle stop.",
 "Rolled down the windows at a drive-through. The front grinds every time I stop.",
 "Both sides up front sound rough under braking, especially downhill."
}
S[2]={
 "Cranks slowly first thing. Then there's a squeal and the charge light flickers.",
 "I needed a jump this morning. Got a loud squeak up front when it fired.",
 "The headlights dim at idle and I hear a squeal. Barely started today.",
 "It squeals when I switch the lights on. It's getting harder to crank too.",
 "Getting a shriek on cold starts, when I can get it to turn over.",
 "Slow to turn over and the charge light glows at stops. Squeals leaving them.",
 "It started with a squeak behind the fan. Now I carry jumper cables.",
 "Two jumps this week. I hear a squeal whenever I turn the blower on high."
}
S[3]={
 "It takes a lot of cranking, smells like gas and shudders leaving a light.",
 "The idle goes up and down. It misses on the hill and the exhaust smells raw.",
 "I have to nurse it away from a stop. Once it's going it still skips under load.",
 "It's hard to start after buying gas. Then it shakes and stinks of fuel.",
 "It'll barely idle on its own. Give it gas and it coughs a couple of times.",
 "I smell gas when it finally fires. The revs wander and it misses on the road.",
 "I've got a lumpy idle and a stumble just off idle. Starts are getting longer.",
 "It's a fight to get it going. It surges at the light and skips pulling away."
}
S[4]={
 "It's getting hot waiting in traffic. The heater blew cold on the way home.",
 "It runs fine on the highway. Five minutes in traffic and the temp gauge climbs toward the red.",
 "The coolant gauge climbs in town. Lately the heat goes away just when I stop.",
 "I pulled over twice on the way through town to let it cool down.",
 "The longer it sits running, the hotter it gets. It boiled over yesterday.",
 "I sat idling at a railroad crossing. By the time the train passed, the temp gauge was almost in the red.",
 "It heats up crawling through the parking lot. Comes down once I'm moving.",
 "The temp gauge shot up in the drive-through and the heater started blowing cold."
}
S[13]=S[4]
S[5]={
 "The back end keeps bouncing after the tracks. Worse with a full trunk.",
 "The rear hits bottom going into my driveway if I've got anyone in back.",
 "It takes two or three bounces for the back to settle after a dip.",
 "Feels like the tail is floating over those long dips on the highway.",
 "The kids in the back get tossed around going over speed bumps.",
 "The rear keeps bobbing long after the front has settled.",
 "Every bridge joint sets the back end rocking. It's worse loaded up.",
 "It squats hard over a dip and the back comes up twice."
}
S[6]={
 "Went out early to start it. One click and the motor didn't turn.",
 "The radio works. Turn the key the rest of the way and all I get is a click.",
 "It cranked slowly yesterday. This morning the starter just chattered.",
 "Some mornings I get half a turn out of it, then a string of clicks.",
 "It ran fine getting home. Next morning it wouldn't even turn over.",
 "The dash lights come on like usual. Then it clicks and sits there.",
 "I hear a click under the hood every time I try to start it cold.",
 "It sounds like it's struggling to turn the engine. Today it gave up."
}
S[11]=S[6]

S[7]={
 "It tugs left when I slow down. I hear a scrape right by my feet.",
 "Braking downhill, I feel a shudder and the wheel tries to turn left.",
 "There's a grind at the driver's front corner as I come to a stop.",
 "I have to correct the steering every time I brake. It noses left.",
 "My brake pedal pulses and the left front sounds like gravel.",
 "It pulls off line under braking. The noise is loudest by my door.",
 "The wheel jerks left on a hard stop. I can feel it through the pedal too.",
 "It's starting to scrape on the driver's side when I slow down."
}
S[8]={
 "Long trip next week. It's due for a tune-up and it grinds out back at stops.",
 "I'm heading across the desert. Can you do a tune-up and check the rear brakes?",
 "It misses, squeals at startup and scrapes out back when I slow down.",
 "I want the tune-up done before I leave. Both rear wheels squeak on stops.",
 "It's overdue for a tune-up. I hear metal behind me when I hit the brakes.",
 "Getting it ready for vacation. Needs a tune-up and the back brakes looked at.",
 "It skips under load and squeals on cold starts. The rear brakes sound awful.",
 "Road trip coming up. I'd like a tune-up and that grinding in back sorted out."
}
S[9]={
 "The nose keeps bobbing after a dip. I have to steer it back into line.",
 "The front floats all over the highway. It's worse on a stretch of patched road.",
 "I get two or three bounces out of the front going over a speed bump.",
 "It dives when I brake and the front keeps rocking after I stop.",
 "It wanders over the seams in the highway. Feels like the front's floating.",
 "Both front corners bounce over the tracks. The back settles right down.",
 "On a bumpy curve the front skips sideways and I have to chase it.",
 "It feels like a boat on the freeway. I can see the hood rising and falling."
}
S[10]={
 "It stumbles when I give it gas. Sometimes there's a pop under the hood.",
 "I went to pull into traffic and it coughed through the air cleaner.",
 "It breaks up pulling a hill. Sometimes it spits back at me.",
 "The first bit of throttle gets me a stumble. It misses if I lean on it.",
 "It'll sit and idle. Ask it to pull away and it coughs and hesitates.",
 "I hear a pop up front every few blocks when I step on the gas.",
 "It bogs getting back on the gas after a turn. Feels like it misses a beat.",
 "It starts up, then bucks trying to get up to speed on the ramp."
}
S[12]=S[10]

-- Callbacks describe the overlooked symptom after an earlier repair.
S[14]={
 "That squeal at startup is still there. I hear it most on cold mornings.",
 "I still get a shriek from the front when I switch the lights on.",
 "Heard that squeak again. The charge light flickered at the same time.",
 "There's still a squeal behind the fan for a few seconds every morning.",
 "It started squealing again the first time I ran the blower on high.",
 "Same high squeak when I leave the driveway. Fades after a block.",
 "I thought we'd got it. Then it squealed again on the first cold start.",
 "I'm back about that noise up front. It squeals as soon as the engine catches."
}
S[15]={
 "I can still hear something grinding behind me when I stop.",
 "There's still a scrape under the back seat every time I brake.",
 "I rolled the window down. That grind is coming from the left rear on stops.",
 "The ride's better. It still sounds rough out back when I hit the brakes.",
 "That noise came back slowing for a light. It's on my side at the back.",
 "I'm back about a grinding sound in the rear. Only happens when I brake.",
 "I still hear metal rubbing at the back just before the car stops.",
 "It's still scraping on slow stops. Sounds like it's behind my seat."
}
S[16]={
 "That left front corner still bounces over the tracks.",
 "The noise is gone. The driver's side still won't settle after a bump.",
 "I'm back about that bounce. The hood keeps rocking on my side.",
 "I still get tossed around over a dip. Feels worst up front on the left.",
 "The front end still bobs on my side after a hard stop.",
 "That front corner's still hopping when I come out of the driveway.",
 "I can see the left fender come up twice after the same speed bump.",
 "It's still pitching me around up front on rough pavement."
}
S[17]={
 "I had to add coolant again. Found a green spot under the nose.",
 "It still gets hot in traffic. The coolant level's dropped since my visit.",
 "There's still a sweet smell up front and a puddle after I park.",
 "I'm back about the temperature. It climbed again halfway through town.",
 "It's still leaving green drops right behind the grille.",
 "It ran hot again on my trip. I keep topping it off.",
 "I found a wet patch up front again. It's the same color as the coolant.",
 "The heater went cold again and the temp gauge kept climbing."
}
S[18]={
 "It idles better. Under load I can still feel it skipping.",
 "I'm still getting that miss on the way up the grade.",
 "It's still stumbling when I give it gas to pass.",
 "I can smell raw fuel out back again and it's starting to shake.",
 "The hesitation's better. There's still a skip when I get on it.",
 "It still takes a while to start and runs rough pulling away.",
 "I felt that same hiccup as soon as I got back on the freeway.",
 "There's still a miss when it's working hard. Can you take another look?"
}

-- Both fronts and both possible causes get identical descriptions.
S[19]={
 "I hear a low growl up front coasting down the exit ramp.",
 "There's a rough sound up front that slows down as the car slows.",
 "Something up by the front wheels hums the whole way home.",
 "I let off the gas and I can still hear that low grinding sound up front.",
 "It sounds like I'm on rough pavement even on the new road into town.",
 "I hear a rumble under the front floor when I roll past a concrete wall.",
 "That noise is loudest coasting to a light, before I touch the brakes.",
 "There's a steady rough hum at the front. I can't tell which side."
}
S[20],S[21],S[22]=S[19],S[19],S[19]
S[23]={
 "There's a knock up front on broken pavement and the steering feels loose.",
 "Every time I cross the tracks I hear a clunk from one front corner.",
 "It wanders when the road gets rough. There's a knock under the front floor.",
 "I can feel a little thump through the wheel on the way into my driveway.",
 "One side up front feels loose over bumps. I can hear it on gravel.",
 "It clunks up front at the bridge joint and I have to straighten the wheel.",
 "It's started knocking on patched roads. I feel it right through the steering.",
 "I hear a dull knock up front on dips. It takes a second to feel settled."
}
S[24],S[25],S[26]=S[23],S[23],S[23]

-- The aliases above deliberately share the same pool. A caller's words
-- describe the symptom and the circumstances, never the rolled cause.
local function more(n,t)
 for _,line in ipairs(t) do S[n][#S[n]+1]=line end
end
more(1,{
 "I can hear both front wheels grating as I ease up to the garage door.",
 "At walking speed the front end sounds like a file on pipe when I brake.",
 "Figured it was gravel. A dozen stops later the front brakes still scrape.",
 "There was a squeak up front last month. Now every stop sounds expensive.",
 "The steering wheel buzzes a little every time I hear that grinding up front.",
 "I can hear the front end scraping over the radio as I brake off the highway.",
 "No noise cruising. Step on the brakes and it sounds like sand under the front tires.",
 "Somebody in the next lane heard it too. Awful grinding ahead of me when I stopped."
})
more(2,{
 "Had to get a boost outside the diner. The charge light came on with a squeal at the next stop.",
 "Barely cranks in the morning. If I turn on the defroster, something squeals under the hood.",
 "My headlights dim at idle. It squeals and the charge needle drops when I put the brights on.",
 "I keep a jumper pack in the trunk. It's screeching on cold starts now too.",
 "My kid reckons the starter sticks. Why does it shriek again when I switch the fan on?",
 "Slow crank, then a whistle up front and the charge light pulses. Louder in the rain.",
 "I had the radio out looking for a drain. It still starts weak and squeals with the lights on.",
 "A jump gets me home, but it chirps at every light and barely turns over next morning."
})
more(3,{
 "I need two feet to keep it going at a light. Behind the car it smells like a gas can.",
 "The neighbors hear it cranking at five. Once it catches it shakes and smells of fuel.",
 "Starting takes forever. It hunts at idle and falls on its face halfway up my street.",
 "The tach won't hold still at a stop. I get a whiff of fuel and a miss when I pull out.",
 "Runs unevenly in the driveway and skips all the way up the grade. Hard to restart too.",
 "Talked me into fancy gas last fill. Same long crank and a raw smell when it stumbles.",
 "Warm or cold it won't settle into an idle. I can smell gas from the driver's seat.",
 "The revs rise and fall like I'm tapping the pedal. Put it under load and it starts breaking up."
})
more(4,{
 "The coolant needle was two ticks from hot when I reached the toll booth. It dropped on the freeway.",
 "I could sit at a light all summer before. Now the temperature gauge starts climbing on the first red.",
 "We crawled through the school pickup line and the temperature gauge went right to H.",
 "I thought the gauge was lying until I smelled hot coolant waiting for the gate to open.",
 "Fine on my way to work. Coming home in slow traffic the coolant needle heads for the red.",
 "I keep watching the temperature gauge at stops. It goes up, then eases back once I get moving.",
 "The heater quit blowing warm at idle. By the next block the coolant gauge was reading hot.",
 "Waited outside the pharmacy with it running. Had to shut it down when the temp needle hit red."
})
more(5,{
 "The groceries practically unpack themselves. Back end bounces for a block after the tracks.",
 "The nose settles after a bump. The back of the car keeps trying to get airborne.",
 "Rear tires skip over the seams on the bridge. It's worse when I carry my tools.",
 "Feels like a boat leaving the gas station. Both back corners rise and fall a few times.",
 "On a dip the tail drops hard enough to make the spare jump. Then it keeps bouncing.",
 "My daughter gets carsick riding in back now. The rear just floats on that county road.",
 "I thought the trunk latch was loose. The whole rear end is bobbing over every hump.",
 "Empty it's bouncy at the back. With a cooler and camping gear it hits bottom on the same dip."
})
more(6,{
 "It clicked once after my shift and I had to find a ride home. Won't crank today either.",
 "Lights come on. Twist the key and there's a clack under the hood. That's the whole show.",
 "We were packed for a trip. The engine barely turned, then all I got was clicking.",
 "The key still works the radio. I tried neutral and park, just a click either way.",
 "Last week it spun real slow on cold mornings. Now I can't get one full turn.",
 "It sat over the weekend. Monday morning I could hear a click, but nothing turned.",
 "I was ready to blame the key switch. I do hear something clicking up front when I turn it.",
 "I had it hauled in. When I try to crank, the lights dip and the engine won't turn over."
})
more(7,{
 "Tap the brakes and the wheel kicks left. There's a scrape on my side up front.",
 "Crossing town, every stop sends a little pulse through the pedal and tugs me left.",
 "It goes straight until I brake. Then there's a shiver and it aims for the center line.",
 "I can feel the left front grab and let go when I ease onto the brakes.",
 "I thought it needed an alignment. It only pulls left while I'm slowing on the pedal.",
 "Braking down the grade I hear something grating under my feet. It wants to dart left.",
 "Going into the school zone I touched the brakes. The steering jerked left and rattled my hands.",
 "Backing out I hear metal at the left front. Going forward it shudders when I brake."
})
more(8,{
 "I'm moving next weekend. Give it a tune-up and sort out the scraping from both rear wheels.",
 "My son gets this car Friday. I'd like a tune-up and the rear brakes serviced before then.",
 "We're taking the pass into the mountains. Needs the usual tune-up, and the back brakes grind.",
 "Can you do the plugs and charging belt while it's here for that grinding at the rear?",
 "Haven't touched it in years. Time for a tune-up. There's a rasp from the rear at stops too.",
 "Get it ready for holiday traffic. Tune-up first and please check both back brakes.",
 "I promised the club I'd make the cruise. Need the tune-up done and the back brakes quiet.",
 "It's doing airport runs next month. Go through the rear brakes and do a full tune-up."
})
more(9,{
 "I watch the hood ornament go up and down three times after every railroad crossing.",
 "The steering feels light after a dip. I have to wait for the front to quit bouncing.",
 "Going over that crest at speed the nose floats. It takes both hands to keep it straight.",
 "Even with the right tire pressures the front end bobs on smooth, rolling pavement.",
 "Up front it dives and rebounds hard. The headlights sweep the treetops after a bump.",
 "I'm sawing at the wheel on the bypass. Feels like the front tires skip on patched asphalt.",
 "The front keeps bouncing when I come off a speed hump. I thought it was just that road.",
 "The hood rises twice after I brake for the gate. I've noticed it getting worse all month."
})
more(10,{
 "The engine stutters halfway past a truck. If I ease back on the gas it clears.",
 "I get a cough under the air cleaner when I open it up to merge.",
 "Going uphill it loses a beat, comes back, then does it again under power.",
 "My brother thinks it's bad gas. Two tanks later it still cuts out when I put my foot down.",
 "Easy driving is okay. Give it a good shove in second and it spits back at me.",
 "I heard a little pop under the hood trying to climb the ramp. It was flat for a second.",
 "At a steady cruise I forget about it. I go to pass and it starts bucking.",
 "Pulled out of the diner and it stumbled so hard my coffee ended up on the dash."
})
more(14,{
 "Starts much better now. Why does the charge light still flicker when it squeals?",
 "I can still make it shriek by turning the headlights on while it's idling.",
 "The gas smell is gone. That cold-start squeal woke the neighbors again.",
 "It made that high squeaking sound leaving your shop. Worse with the blower running.",
 "At the first stop on the way home the charge light blinked and it started chirping.",
 "You got it running smooth. One last thing, that noise when I switch the lights on.",
 "No hesitation anymore, but the lights go dim when the front end squeals.",
 "I parked it overnight. That first start still sounds like a whistle under the hood."
})
more(15,{
 "It rides better. There's still a scraping sound behind my seat when I stop.",
 "The bumps are fine now. I hear metal rubbing out back as I brake for the turn.",
 "I can pick out a grind by the left rear wheel now. Only happens on the brake.",
 "I took the junk out of the trunk. That rasp at the end of a stop is still there.",
 "There's a second sound we missed. It comes from behind me each time I brake.",
 "No more bouncing. My passenger heard a scrape under the back seat when we stopped.",
 "Braking into the driveway I could hear that rough sound over by the rear left tire.",
 "The tail stays planted now, but listen to the back brakes coming down the hill."
})
more(16,{
 "It stops straight now. The driver's front corner takes a few bounces to settle.",
 "There's still a hop on my side over the tracks, even without touching the brakes.",
 "The pedal feels fine. Left side of the hood still bobs as I turn into the shop.",
 "We got rid of the grind. The front left feels loose over a speed bump.",
 "Took it over the same road again. My side up front keeps bouncing after every dip.",
 "The wheel doesn't jerk at stops now. My front corner still floats over the bridge.",
 "It's a lot better braking. That extra bounce on the left is hard to ignore though.",
 "First broken patch of road and it starts hopping by my left foot again."
})
more(17,{
 "The trip went fine until the coolant gauge started rising. I had to top it off again.",
 "No brake noise now. I keep finding a little puddle under the grille after parking.",
 "I can smell something sweet after the drive home. The coolant is down again.",
 "I put cardboard under the front overnight. More green drops there this morning.",
 "Got our tune-up done just in time. Halfway home the coolant needle went up again.",
 "There's a damp patch near the front bumper after a hot run. The reservoir is getting low.",
 "Back already. I had to add coolant twice since the last time I was here.",
 "The temperature needle climbed in traffic again. This time I saw a green trail where I parked."
})
more(18,{
 "It's smoother at a light, but I can still feel a steady skip pulling up the hill.",
 "That off-idle stumble cleared up. I've still got a miss when I give it a load.",
 "I thought we had it until I got to the on-ramp. It started missing again in second.",
 "Fuel smell's better. Somewhere above half throttle it still breaks up.",
 "It doesn't pop at the air cleaner now. One cylinder feels like it's taking a holiday.",
 "I got a clean idle driving home. It still skips a beat climbing the grade.",
 "Runs well enough in town now. Opening it up on the freeway brings the miss right back.",
 "That same shudder came back passing a truck. It'll idle smoothly all afternoon."
})
more(19,{
 "There's a grating hum by the firewall that changes pitch with road speed.",
 "I coasted past a fence with the windows down. Rough drone bouncing back from up front.",
 "Sounds like a truck tire up front. The pitch falls the whole way down the exit ramp.",
 "There's a rumble under my feet even when I take my foot off the accelerator.",
 "The noise starts up front around twenty and slows with the car all the way to a stop.",
 "Swapped the front tires side to side. Neither made a difference to that rough whir.",
 "I can hear something turning up front on the way down the grade. Sounds dry.",
 "The engine idles just fine. That growl by the front wheels starts when I get rolling."
})
more(23,{
 "There's a dull knock crossing the bridge. I can feel it in the steering.",
 "One front wheel hits a pothole and the whole front end shuffles sideways.",
 "My driveway has a lip. Going over it I hear a clunk and feel a wobble at the wheel.",
 "It takes a correction to hold the line on rough roads. One front corner sounds loose.",
 "Hit a patch of broken asphalt and the front knocks like there's a tool in the fender.",
 "Even taking the tracks slowly I hear a thump up front and the steering feels unsettled.",
 "A small knock up front turned into a wobble on the rough strip near the quarry.",
 "The front end rattles crossing the drainage channel and tugs on the wheel a little."
})
S[27]={
 "No coolant on the driveway now, but the temperature needle is still high at idle.",
 "The cooling system stays full. At a long stop the temperature gauge still creeps toward hot.",
 "I can sit in traffic a little longer since the repair. The coolant needle still climbs though.",
 "There's no puddle left. Why does it get hot when I wait at the gate?",
 "The temperature gauge went up again at the drive-through. It's holding coolant now.",
 "That sweet smell cleared up. The temperature gauge is still heading for red in traffic.",
 "I couldn't find a leak this time. The heater faded at idle and the coolant gauge went high.",
 "It still gets hot waiting for the ferry, even with the coolant staying right at full.",
 "Good news, it's dry underneath. Bad news, the temp gauge hit H by the third stoplight.",
 "The level's right where you left it. The gauge for coolant temperature still reads high at stops.",
 "I checked again when it cooled down. Full of coolant, yet the temp gauge keeps climbing at idle.",
 "It ran cool on the highway after your repair. In the parking lot the temperature started up again.",
 "I didn't need to add a drop. The temp needle still climbs whenever I'm stuck behind a bus.",
 "The leak's gone. I still have to watch the temperature gauge at long lights.",
 "It stopped losing coolant. It hasn't stopped getting hot sitting in line.",
 "Same trouble leaving the stadium. The coolant gauge goes up as soon as traffic backs up."
}
S[28]={
 "Starts every time. The charging light flickers as soon as I turn the headlights on.",
 "A high squeal from the front, then the headlamps fade. Comes back if I rev it.",
 "It shrieks when I put the heater fan on high at a light. The charge lamp glows too.",
 "It cranks fine, but I hear a squeak and the charge light pulses at night.",
 "I thought the headlights were tired. Then I saw the dash lights dim with them at idle.",
 "It squealed as I pulled the light switch. The charge warning came on for a few seconds.",
 "Turn the blower up with the headlights on and the charge light comes on at idle.",
 "Something under the hood chirps with the lights on. Goes quiet when I turn them off.",
 "Full beams at a stop make the charge warning flicker. I can hear a shriek too.",
 "It starts in one turn. Then I get a squeal and the charge lamp won't go all the way out.",
 "My dash voltmeter falls toward twelve when I turn the headlights on. Then I hear a squeal.",
 "That squeak by the grille gets louder with the blower on. Headlights pulse at idle.",
 "It's quiet until I hit the light switch at a stop. Then the charge light glows and it whistles.",
 "Driving home after dark the headlights kept fading at stops. I heard it squeal twice.",
 "Getting a red charge lamp and a sharp squeal with the fan and lights going. Starts fine.",
 "I blamed a bulb, but both headlights get dimmer when it squeals at a light."
}
return C
