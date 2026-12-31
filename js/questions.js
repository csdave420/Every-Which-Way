// The written tests. Every question is built on something real: a road sign, a handbook rule, a place or an event.
// `easy` ones can come up on any difficulty. `hard` ones join in on Normal and fill half of the Hard paper.
// Each is [question, picture, [right answer, wrong, wrong], why].
export const BANK = {
  car: {
    easy: [
      ['You’ll see this sign from Canada to France to Australia. It means…', 'stop', ['Stop completely', 'Slow down a little', 'No parking here'], 'It has eight sides so drivers know it from behind, or covered in snow.'],
      ['You reach a roundabout and see this sign. You…', 'yield', ['Give way to cars already on it', 'Go first, because you’re turning', 'Stop and wait for a green light'], 'Let them pass, then join when there’s a gap.'],
      ['In Ontario, a school bus has stopped ahead with its red lights flashing. You come up behind it and…', null, ['Stop at least 20 metres back', 'Pass it slowly on the left', 'Sound the horn, then pass'], 'It’s the law in Ontario. Children may be about to cross in front of you.'],
      ['Ontario’s driver’s handbook says to stay how far behind the car ahead?', null, ['At least two seconds', 'At least one car length', 'At least half a second'], 'Pick a post. If you reach it before you’ve counted two seconds, you’re too close.'],
      ['This sign stands beside a road in Canada. The number is in…', 'max', ['Kilometres an hour', 'Miles an hour', 'Metres a second'], 'Drive south into the United States and the signs change to miles an hour.'],
      ['This five-sided sign is used across Canada. It warns you of…', 'school', ['A school', 'A shopping mall', 'A hiking trail'], 'Slow down and expect children to step out without looking.'],
      ['Quebec’s law says cars must have these fitted from December to mid-March:', null, ['Winter tires', 'Snow chains', 'Fog lights'], 'Winter rubber stays soft and grippy when it’s cold. Summer rubber goes hard.']],
    hard: [
      ['You look at a text for 5 seconds while driving at 90 km/h. You’ve just travelled about…', null, ['125 metres', '25 metres', '60 metres'], 'That’s longer than a football field, with nobody watching the road.'],
      ['On one morning in September 1967, all of Sweden’s drivers switched from…', null, ['The left side to the right', 'The right side to the left', 'Miles to kilometres'], 'It was called H Day. Every car stopped, changed sides, and set off again.'],
      ['Highway bridges ice over before the road does, because…', null, ['Cold air reaches them from below too', 'They’re built from smoother concrete', 'Fewer cars drive across them'], 'The ground keeps a normal road a little warmer. A bridge has only air underneath.'],
      ['You brake hard on snow and the pedal shudders under your foot. You…', null, ['Keep pressing it firmly', 'Pump it up and down', 'Take your foot right off'], 'That’s the anti-lock brakes working. They pump many times a second, so you don’t have to.'],
      ['Volvo let every other car maker copy its 1959 invention for free. It was the…', null, ['Three-point seat belt', 'Inflating driver’s airbag', 'Anti-lock brake'], 'Engineer Nils Bohlin designed it, and it’s still in almost every car.'],
      ['Compared with 50 km/h, braking to a stop from 100 km/h takes about…', null, ['Four times the distance', 'Twice the distance', 'Three times the distance'], 'Your brakes soak up energy, and energy grows with the square of your speed.']]
  },
  moto: {
    easy: [
      ['Motorcycle laws in every Canadian province call for…', null, ['A helmet', 'Knee pads', 'A bright vest'], 'It’s the one piece of gear that saves the most lives.'],
      ['Motorcycle handbooks say about 70% of your stopping power comes from…', null, ['The front brake', 'The back brake', 'The engine'], 'Your weight shifts forward as you slow, so the front tire grips harder. Use both.'],
      ['Ontario’s motorcycle handbook says a driver probably can’t see you if you can’t see…', null, ['Their face in their side mirror', 'Their hands on the steering wheel', 'Their brake lights'], 'If you can see their face, they have a chance of seeing you.'],
      ['Toronto’s streets are full of streetcar tracks. On two wheels, you cross them…', null, ['As squarely as you can', 'Leaning as far as you can', 'While braking hard'], 'A tire can drop into the groove, and wet steel is very slippery.'],
      ['MotoGP racers lean over more than 60 degrees in bends. In the rain on a normal road, you…', null, ['Slow down and lean less', 'Lean over just as far', 'Brake while you lean'], 'They have warm racing tires and a track with nothing coming the other way.'],
      ['When a car turns across a motorcycle’s path, its driver often says…', null, ['“I didn’t see it”', '“It was too loud”', '“It had no plate”'], 'A bike is narrow and easy to miss, so ride as if nobody has seen you.'],
      ['Riders say “ATGATT”. It stands for all the gear…', null, ['All the time', 'At the track', 'After the test'], 'Most falls happen on short, ordinary rides.']],
    hard: [
      ['Wilbur Wright, the airplane inventor, noticed that riders turning left first nudge the handlebars…', null, ['To the right', 'To the left', 'Straight down'], 'It tips the bike left. It’s called countersteering, and most riders do it without knowing.'],
      ['Since 2017, new motorcycles over 125 cc sold in the European Union must have…', null, ['Anti-lock brakes', 'Heated grips', 'A phone holder'], 'They stop the wheels locking when you grab the brake in a panic.'],
      ['Riders tend to steer straight at whatever they stare at. Instructors call it…', null, ['Target fixation', 'Mirror drift', 'Tunnel steering'], 'Look at the gap you want, not at the pothole.'],
      ['A big transport truck roars past you on Highway 401. Get ready for…', null, ['A shove of wind', 'A loss of power', 'A flat tire'], 'The air it pushes aside hits you, then pulls you in behind it. Hold on loosely.'],
      ['The Isle of Man TT is one of the most famous motorcycle races in the world. It’s run on…', null, ['Closed public roads', 'A frozen lake', 'An indoor track'], 'Riders pass stone walls and lamp posts, which is why it’s so dangerous.'],
      ['The smoothest tight turn at walking speed uses…', null, ['A little back brake and steady power', 'A firm squeeze of the front brake', 'Both of your feet on the ground'], 'Police riders train this way. Grabbing the front brake can drop the bike.']]
  },
  truck: {
    easy: [
      ['A low rail bridge in Durham, North Carolina, was hit by a truck about once a month for years. Every truck driver must know…', null, ['How high the truck is', 'How old the truck is', 'How long the truck is'], 'Cameras filmed 150 crashes there from 2008 to 2019, even with flashing warning lights.'],
      ['This sign is used at crossings all over Canada and the United States. It means…', 'cross', ['A railway crosses here', 'The road ahead is closed', 'No stopping on this road'], 'Slow down, look both ways and listen.'],
      ['Many trailers carry a sticker: “If you can’t see my mirrors…”', null, ['“…I can’t see you”', '“…pass on the right”', '“…flash your lights”'], 'A truck has big blind spots on both sides, and right behind it.'],
      ['The Coquihalla Highway in British Columbia has gravel lanes that lead uphill to nowhere. They’re for trucks…', null, ['Whose brakes have failed', 'That need to be weighed', 'Stopping for the night'], 'Deep gravel and an uphill slope stop a runaway truck safely.'],
      ['Before each day’s driving, professional truck drivers…', null, ['Walk round and inspect the truck', 'Let some air out of the tires', 'Drive once round the block'], 'In Ontario it’s a legal duty. It finds loose loads, flat tires and dead lights.'],
      ['Many trailers say “This vehicle makes wide turns”. That’s because…', null, ['The back wheels cut the corner', 'The steering is very slow', 'The driver can’t see the front'], 'Never squeeze between a turning truck and the curb.'],
      ['Going down a long mountain road, like those in the Rockies, a truck driver should…', null, ['Pick a low gear before the top', 'Ride the brakes all the way', 'Coast down in neutral'], 'The engine holds the speed back, so the brakes stay cool.']],
    hard: [
      ['US truck manuals say a truck at 55 mph (about 90 km/h) needs at least how far to stop?', null, ['About 130 metres', 'About 50 metres', 'About 20 metres'], 'That’s 419 feet, counting the time to see the danger and react.'],
      ['The same manuals say which truck needs more room to stop?', null, ['An empty one', 'A full one', 'They’re the same'], 'It surprises most people. Without a load pressing down, the tires have less grip.'],
      ['Road trains in the Australian outback pull several trailers. They can be as long as…', null, ['About 53 metres', 'About 23 metres', 'About 150 metres'], 'That’s longer than four city buses, so allow plenty of road to pass one.'],
      ['Trucks cross frozen lakes to reach diamond mines in Canada’s Northwest Territories. They go slowly because speed…', null, ['Makes waves that crack the ice', 'Melts the ice under the tires', 'Shakes the diamonds to pieces'], 'The ice bends under a truck and pushes a wave through the water below.'],
      ['A trailer swings round until it folds against the cab. Drivers say the truck has…', null, ['Jackknifed', 'Bottomed out', 'Grounded'], 'It folds like a pocket knife, usually after hard braking on a slippery road.'],
      ['If a big truck’s air brakes lose all their air, the brakes…', null, ['Come on by themselves', 'Stop working completely', 'Work at the front only'], 'Strong springs push them on, and air holds them off.']]
  },
  train: {
    easy: [
      ['The safety group Operation Lifesaver says a freight train at 90 km/h can take how far to stop?', null, ['1.5 km or more', 'About 150 m', 'About 500 m'], 'That’s 18 football fields. By the time the driver sees you, it’s too late.'],
      ['Japan’s bullet train lines were built without road crossings, so that…', null, ['Trains never meet cars', 'Tickets cost less', 'Trains can turn round'], 'At up to 320 km/h there’s no stopping in time, so roads go over or under.'],
      ['Every fall, British trains are slowed down by something very ordinary. It’s…', null, ['Leaves on the line', 'Too many umbrellas', 'Birds on the wires'], 'Wheels crush them into a slick film that’s as slippery as ice.'],
      ['Train drivers in Japan point at every signal and say it out loud. They do it to…', null, ['Make fewer mistakes', 'Keep their hands warm', 'Entertain passengers'], 'Pointing and speaking keep your mind on the job. Toronto’s subway guards point too.'],
      ['A train driver sees this light. The train must…', 'signal', ['Stop before the signal', 'Slow down and carry on', 'Sound its horn and pass'], 'Red means the track ahead may not be clear.'],
      ['London’s Underground has told people to “mind the gap” since the late 1960s. The gap is between…', null, ['The train and the platform', 'One train and the next', 'The two running rails'], 'Straight trains don’t fit snugly against curved platforms.'],
      ['Someone is on the track ahead. The driver can’t steer, so the driver…', null, ['Brakes and sounds the horn', 'Turns the lights off', 'Waits to see what happens'], 'Those are the only two things that can help, so do both at once.']],
    hard: [
      ['Near a road crossing in Canada, a train’s horn sounds…', null, ['Long, long, short, long', 'Short, short, short, long', 'Long, short, long, short'], 'It’s Rule 14(l) of the Canadian rail rules. The last one lasts until the train is on the crossing.'],
      ['Canada, China and most of Europe all lay their rails the same distance apart. It’s…', null, ['1,435 mm', '1,000 mm', '2,135 mm'], 'It’s called standard gauge, and it began with early English railways.'],
      ['George Westinghouse’s train brake from the 1870s is still used. If a brake hose breaks, the brakes…', null, ['Come on along the whole train', 'Stop working on every car', 'Only work on the engine'], 'Air pressure holds them off. Lose the air and the train stops.'],
      ['In 2007 a specially tuned French TGV set the record for a train on rails, at about…', null, ['575 km/h', '375 km/h', '975 km/h'], 'Everyday TGVs run at up to 320 km/h.'],
      ['The world’s longest railway tunnel is 57 km long. It goes under…', null, ['The Swiss Alps', 'The English Channel', 'The Rocky Mountains'], 'It’s the Gotthard Base Tunnel, opened in 2016.'],
      ['Railway tracks lean inward on bends so that trains can…', null, ['Go round faster and more smoothly', 'Drain the rain off to one side', 'Stop in a much shorter distance'], 'It’s the same idea as the banked bends at a race track.']]
  },
  plane: {
    easy: [
      ['In 2009 a jet leaving New York hit a flock of geese and lost both engines. The crew…', null, ['Glided down onto a river', 'Restarted them and flew home', 'Jumped out with parachutes'], 'They came down on the Hudson River, and all 155 people survived. Pilots practise losing an engine for exactly this reason.'],
      ['In 1983 an Air Canada jet ran out of fuel in the air and glided down at Gimli, Manitoba. Its fuel had been worked out in…', null, ['Pounds instead of kilograms', 'Miles instead of kilometres', 'Hours instead of minutes'], 'It left with about half the fuel it needed. Always check your units.'],
      ['Two jumbo jets collided in fog at Tenerife in 1977. The lesson for every pilot was…', null, ['Never take off without clearance', 'Never take off with full fuel tanks', 'Never land on an island'], 'Since then, pilots and controllers use exact, standard words on the radio.'],
      ['At Kitty Hawk in 1903, the Wright brothers pointed their plane into a strong wind because…', null, ['It needed less speed to lift off', 'It kept the engine from overheating', 'It pushed the plane along'], 'Pilots still take off and land into the wind for the same reason.'],
      ['In winter, airports like Montréal’s spray planes with warm orange liquid. It…', null, ['Takes ice off the wings', 'Keeps birds away', 'Helps the paint last'], 'Even a thin layer of frost spoils the shape that makes lift.'],
      ['Every student pilot practises stalls. To recover from one, you…', null, ['Lower the nose and add power', 'Pull the nose up and add power', 'Turn the engine off'], 'Lowering the nose gets air flowing over the wings again.'],
      ['Before every flight, pilots do a “walk-round”. They walk round the plane to…', null, ['Look for anything wrong', 'Warm up their legs first', 'Count the passengers'], 'Fuel, tires, wings and controls all get a look.']],
    hard: [
      ['Toronto’s island airport has a runway marked 26. Taking off from it, you’d head roughly…', null, ['West', 'North', 'East'], 'Add a zero: 260 degrees on the compass is just south of west.'],
      ['Flying from Toronto to London usually takes less time than flying back, because of…', null, ['The jet stream', 'The time zones', 'The spin of the engines'], 'It’s a river of fast air, high up, that blows from west to east.'],
      ['Airliners cruise about 11 km up mainly because the air there is…', null, ['Thinner, so there’s less drag', 'Warmer, so engines run better', 'Thicker, so there’s more lift'], 'They burn much less fuel for each kilometre.'],
      ['A pilot sets 7700 on the plane’s radar transponder. It tells controllers…', null, ['There’s an emergency', 'It’s ready to land', 'The radio is broken'], '7700 means emergency. A broken radio is 7600.'],
      ['The distress call “Mayday” comes from the French for…', null, ['“Help me”', '“First of May”', '“My engine”'], 'It’s from “m’aider”, chosen in the 1920s because it’s easy to hear on the radio.'],
      ['A small Cessna flies at 200 km/h through the air, into a 40 km/h headwind. Over the ground it does…', null, ['160 km/h', '200 km/h', '240 km/h'], 'The air itself is moving backwards at 40, and the plane is in it.']]
  },
  bungee: {
    easy: [
      ['Why is everyone weighed before a bungee jump?', null, ['To pick the right cord', 'To set the ticket price', 'To time the countdown'], 'Some sites weigh you twice and write the number on your hand.'],
      ['A 90 kg person jumps on a cord meant for 60 kg. They would…', null, ['Fall too far', 'Stop too early', 'Fall more slowly'], 'A weak cord keeps stretching. That’s why each cord has a weight range.'],
      ['The cord is fixed to your ankles. What else should you wear?', null, ['A harness as a backup', 'A parachute', 'Swimming goggles'], 'If an ankle strap slips, the harness still holds you.'],
      ['Commercial bungee jumping took off in 1988 at a bridge in…', null, ['New Zealand', 'Canada', 'Japan'], 'The Kawarau Bridge near Queenstown, 43 m above the river. People still jump there.'],
      ['Before anyone jumps, their straps and clips are checked…', null, ['Twice, by different people', 'Once a week', 'Only on windy days'], 'A second pair of eyes catches what the first one missed.'],
      ['A bungee cord is mostly made of…', null, ['Lots of thin rubber strands', 'Steel wire', 'Climbing rope'], 'Rubber stretches a long way, so it slows you down gently.'],
      ['At the top of each bounce you feel weightless, because…', null, ['The cord has gone slack', 'There’s no gravity up there', 'The wind lifts you'], 'For a moment you’re in free fall again.']],
    hard: [
      ['The water is 43 m down. Your cords let people fall about 2.2 times the cord’s length. Which one just reaches the water?', null, ['About 20 m', 'About 30 m', 'About 43 m'], '43 divided by 2.2 is about 19.5.'],
      ['Long before bungee cords, men on Pentecost Island in Vanuatu dived from wooden towers with their ankles tied to…', null, ['Vines', 'Fishing nets', 'Leather straps'], 'It’s called land diving, and it’s still done every year.'],
      ['The first modern bungee jumps were made in 1979 from the Clifton Suspension Bridge in…', null, ['Bristol, England', 'Sydney, Australia', 'San Francisco, USA'], 'The Oxford University Dangerous Sports Club did it on April Fools’ Day.'],
      ['In 1987, AJ Hackett made bungee jumping famous by leaping from…', null, ['The Eiffel Tower', 'Big Ben', 'The Empire State Building'], 'He jumped 110 m at dawn, after his team hid on the tower overnight.'],
      ['Same jumper, same kind of cord, but twice as long. The pull at the bottom is…', null, ['About the same', 'Twice as strong', 'Half as strong'], 'You’re going faster, but the longer cord takes longer to stop you.'],
      ['When does the cord pull on you the hardest?', null, ['At the lowest point', 'As you leave the bridge', 'At the top of a bounce'], 'That’s where it’s stretched the most.'],
      ['When should a crew stop using a cord?', null, ['After a set number of jumps', 'When it finally snaps', 'When the colour fades'], 'Every jump wears the rubber a little, so each one is written in a log.']]
  },
  hunt: {
    easy: [
      ['During Ontario’s deer gun season, hunters must wear a hunter orange vest and hat. The main reason is…', null, ['So other hunters can see you', 'So the deer come closer', 'To keep mosquitoes away'], 'Deer barely tell orange from green, but people spot it from far away.'],
      ['You’re creeping up on a deer. The best wind is one that blows…', null, ['From the deer to you', 'From you to the deer', 'Straight up the hill'], 'A deer’s nose is its best defence. Downwind, it can’t smell you.'],
      ['A deer is standing on top of a ridge with only sky behind it. You…', null, ['Don’t shoot', 'Shoot quickly', 'Aim a little higher'], 'If you miss, you can’t see where the arrow will come down.'],
      ['Before you ever let an arrow go, you must be sure of your target and…', null, ['What’s behind it', 'What it weighs', 'What time it is'], 'It’s one of the first rules taught in every hunter safety course.'],
      ['Before you can buy your first hunting licence in Ontario, you have to…', null, ['Take a course and pass an exam', 'Join a hunting club', 'Own a hunting dog'], 'The Ontario Hunter Education Course covers safety, the law and wildlife.'],
      ['A white-tailed deer lifts its tail and shows the white underneath. It’s telling the others…', null, ['Danger', 'Food is here', 'Come and play'], 'Once you see the flag go up, you’ve been noticed.'],
      ['Why do governments set hunting seasons and bag limits?', null, ['So animal numbers stay healthy', 'So shops can sell more gear', 'So roads stay quiet'], 'The limits change as biologists count how the animals are doing.']],
    hard: [
      ['Wild turkeys had vanished from Ontario by 1909. How did they come back?', null, ['Wild birds were brought in from the US', 'Farm turkeys escaped', 'They flew across the Great Lakes'], 'It began in 1984 with 274 birds. Ontario now has tens of thousands.'],
      ['In Ontario’s spring season, which wild turkeys may you hunt?', null, ['Only ones with a beard', 'Only the smallest ones', 'Any you can call in'], 'The beard is a tuft of long, hair-like feathers on the chest. Nearly all toms have one.'],
      ['For most animals, legal hunting hours in Ontario start…', null, ['Half an hour before sunrise', 'At midnight', 'Two hours after sunrise'], 'They end half an hour after sunset.'],
      ['The passenger pigeon was once among the most common birds on Earth. The last one died in a zoo in 1914, mostly because of…', null, ['Hunting with no limits', 'A very cold winter', 'Too many hawks'], 'People also cut down the forests they nested in. It’s a big reason we have limits today.'],
      ['Since 1937 a US tax on hunting gear, under the Pittman–Robertson Act, has paid for…', null, ['Looking after wildlife', 'Building airports', 'Olympic teams'], 'It has raised billions of dollars for habitat and wildlife research.'],
      ['In Ontario’s rules, a deer counts as “antlered” when at least one antler is…', null, ['7.5 cm long or more', '30 cm long or more', 'Branched in two'], 'So look carefully before you decide. A young buck’s can be hard to see.'],
      ['The cleanest place to aim with a bow is…', null, ['Just behind the front leg, side on', 'Between the eyes, head on', 'The back legs'], 'That’s where the heart and lungs are. If it isn’t standing side on, wait.']]
  },
  fish: {
    easy: [
      ['In 1992 Canada closed Newfoundland’s cod fishery after nearly 500 years. The main cause was…', null, ['Too much fishing', 'Not enough boats', 'Too many whales'], 'The cod had fallen to about 1% of their old numbers. Limits are there to stop it happening again.'],
      ['US fisheries scientists say that before you handle a fish you’ll release, you should…', null, ['Wet your hands', 'Dry your hands', 'Put on wool gloves'], 'Dry hands wipe off the slime that protects it from infection.'],
      ['Your fish has swallowed the hook and you’re letting it go. You…', null, ['Cut the line close to the hook', 'Pull hard until it comes out', 'Shake the fish off the line'], 'Fishery agencies agree: it’s far safer to leave a deep hook in.'],
      ['Ontario sells a sport fishing licence and a cheaper conservation licence. With the conservation one you may…', null, ['Keep fewer fish', 'Fish only at night', 'Use a bigger net'], 'For trout and salmon together, the usual daily limit is 2 instead of 5.'],
      ['Zebra mussels have spread through the Great Lakes on boats. Before you visit another lake, you…', null, ['Clean, drain and dry your gear', 'Paint the bottom of your boat', 'Use a longer fishing rod'], 'They can hide in a drop of water, and they’re almost impossible to remove.'],
      ['People ice fish on Ontario’s Lake Simcoe every winter. Before walking out, you check…', null, ['How thick the ice is', 'How big the fish are', 'How bright the sun is'], 'Ice is never the same thickness all over, so ask locally and keep checking.'],
      ['Your fish is shorter than the size limit. You…', null, ['Put it back, gently and quickly', 'Keep it, because it’s only one', 'Keep it if it’s nearly long enough'], 'Size limits let a fish breed before anyone can keep it.']],
    hard: [
      ['Florida protects its snook with a “slot limit”. You may only keep a fish that’s…', null, ['Between two set sizes', 'Longer than any before it', 'Caught in a narrow channel'], 'It protects the young ones and the big breeders.'],
      ['Florida scientists let 24 deeply hooked snook go. With the line cut, none of 12 died. With the hooks pulled out…', null, ['4 of 12 died', '1 of 12 died', 'All 12 died'], 'That’s why the advice is to cut the line.'],
      ['US fisheries scientists say a fish you’ll release should be out of the water for less than…', null, ['One minute', 'Five minutes', 'Ten minutes'], 'It can’t breathe up there, and it’s already tired from the fight.'],
      ['In many places, people using bait for tuna or striped bass must use circle hooks. They’re kinder because they usually catch in…', null, ['The corner of the mouth', 'The back of the throat', 'The base of the tail'], 'The point turns inward, so it slides out of the throat before it grips.'],
      ['Pacific salmon come back from the ocean to the river where they hatched. They know it mostly by its…', null, ['Smell', 'Colour', 'Sound'], 'They learn it when they’re young and remember it for years.'],
      ['The drag on a fishing reel is set to…', null, ['Let line out before it snaps', 'Wind line in twice as fast', 'Keep the line dry'], 'Bluefin tuna can pull out hundreds of metres in one run.']]
  },
  boat: {
    easy: [
      ['In Canada, anyone driving a motorboat for fun must carry…', null, ['Proof they’ve learned how', 'A map of the whole country', 'A captain’s hat'], 'For most people it’s a Pleasure Craft Operator Card, and it’s the law.'],
      ['Canada and the US teach “red, right, returning”. Coming back into harbour, you keep…', 'buoys', ['Red buoys on your right', 'Red buoys on your left', 'Away from the right side'], 'Green buoys go on your left. Heading out to sea, it’s the other way round.'],
      ['The same rules are used from Halifax to Hong Kong. Two motorboats meeting head-on should both…', null, ['Turn to the right', 'Turn to the left', 'Hold their course'], 'Then they pass left side to left side.'],
      ['Most people who drown while boating in Canada weren’t wearing…', null, ['A life jacket', 'Rubber boots', 'A wetsuit'], 'It can’t help you from under a seat. Wear it, and do it up.'],
      ['In 1912 the Titanic had lifeboats for only about half the people on board. Now a passenger ship must have a place for…', null, ['Everyone', 'Half of them', 'Only passengers'], 'The disaster led to the world’s first safety-at-sea treaty.'],
      ['Old ships tied up with their left side against the dock. That side is still called…', null, ['Port', 'Starboard', 'Stern'], 'An easy way to remember: port and left both have four letters.'],
      ['Someone falls overboard. Straight away, sailors are taught to…', null, ['Shout, and never stop pointing', 'Jump in and swim after them', 'Go below and look for a map'], 'A head in the waves is lost from sight in seconds.']],
    hard: [
      ['By the international rules, one short blast on a ship’s horn means…', null, ['“I’m turning right”', '“I’m turning left”', '“I’m going backwards”'], 'Two short blasts means left, and three means the engines are in reverse.'],
      ['On Lake Ontario, a small motorboat and a boat under sail are about to cross. Who normally keeps clear?', null, ['The motorboat', 'The sailboat', 'The slower one'], 'Power usually gives way to sail, but stay out of the way of big ships whatever you’re in.'],
      ['Sailors in the Vendée Globe race alone round the world. To get somewhere upwind, they zigzag. It’s called…', null, ['Tacking', 'Reefing', 'Heaving'], 'No sailboat can sail straight into the wind.'],
      ['A ferry is doing 20 knots. That’s about…', null, ['37 km/h', '20 km/h', '60 km/h'], 'One knot is one nautical mile an hour, or 1.852 km/h.'],
      ['Sailors have used the Beaufort wind scale since the 1800s. Force 8 is…', null, ['A gale', 'A breeze', 'A hurricane'], 'It runs from 0, flat calm, to 12, hurricane force.'],
      ['At night on the St. Lawrence you see a red and a green light side by side. That boat is…', null, ['Coming straight at you', 'Moving away from you', 'Tied up for the night'], 'Red is on its left and green is on its right, and you only see both from in front.']]
  },
  dive: {
    easy: [
      ['The most important rule on every real scuba course is…', null, ['Never hold your breath', 'Never open your eyes', 'Never touch the bottom'], 'Air expands as you rise. Keep breathing and it can get out.'],
      ['Dive guides everywhere ask for a stop at about 5 m on the way up. You wait there for…', null, ['3 to 5 minutes', '3 to 5 seconds', '30 to 50 minutes'], 'It gives extra gas in your body time to leave safely.'],
      ['Boats on Australia’s Great Barrier Reef count everyone before leaving a dive site, so that…', null, ['Nobody is left behind', 'Everyone pays the right fare', 'The lunch goes round'], 'It’s now a strict rule there: count, check, and count again.'],
      ['Coral on a reef looks like rock. You mustn’t stand on it because it’s…', null, ['Alive, and easily killed', 'Hollow, and full of air', 'Hot, and it can burn'], 'It’s made by tiny animals, and it grows only a little each year.'],
      ['Over 20 old shipwrecks lie in the park at Tobermory, Ontario. Divers there may…', null, ['Look, but take nothing', 'Keep one small thing each', 'Carve their names on them'], 'Cold fresh water has kept some of them whole for more than 100 years.'],
      ['All over the world, the diver’s hand signal for OK is…', null, ['Thumb and finger in a ring', 'A thumb pointing straight up', 'A hand held out flat'], 'Be careful: a thumb pointing up means “go up”.'],
      ['Your ears hurt on the way down, like they can on a plane. You…', null, ['Stop, rise a little and clear them', 'Carry on until the pain passes', 'Go down faster to get it over with'], 'Pushing on through the pain can burst an eardrum.']],
    hard: [
      ['After several days of diving, the Divers Alert Network says to wait at least how long before you fly?', null, ['18 hours', '2 hours', '6 hours'], 'Cabin pressure is lower than at sea level, and that can bring on the bends.'],
      ['Workers digging the Brooklyn Bridge’s foundations in the 1870s fell ill after coming up too fast. Divers still call it…', null, ['The bends', 'The shakes', 'The chills'], 'Gas fizzes out inside the body, like an opened bottle of pop.'],
      ['40 m is the usual limit for recreational divers. The pressure down there is about…', null, ['5 times the surface', '2 times the surface', '40 times the surface'], 'One for the air above you, plus one for every 10 m of water.'],
      ['Jacques Cousteau wrote about a dreamy, careless feeling he called “rapture of the deep”. It comes from…', null, ['Nitrogen under pressure', 'Water that’s too cold', 'Swimming for too long'], 'It’s nitrogen narcosis. Go up a few metres and your head clears.'],
      ['Cousteau and Émile Gagnan’s 1943 invention let divers swim freely with their own air. It was the…', null, ['Aqua-Lung', 'Snorkel', 'Diving bell'], 'It feeds you air at the same pressure as the water around you.'],
      ['Another diver points a thumb up at you. You should…', null, ['Go up together', 'Signal well done', 'Swim off to explore'], 'Any diver can end a dive at any time, for any reason.']]
  },
  sub: {
    easy: [
      ['In 1958 USS Nautilus became the first submarine to pass under…', null, ['The North Pole', 'The South Pole', 'The Panama Canal'], 'There’s no land there, just ice floating on a deep ocean.'],
      ['The wreck of the Titanic lies about 3,800 m down. Ordinary submarines can’t go there because of…', null, ['The pressure', 'The darkness', 'The currents'], 'It’s about 380 times what you feel at the surface.'],
      ['A nuclear submarine can stay under for months. What usually brings it back?', null, ['Running out of food', 'Running out of air', 'Running out of fuel'], 'It makes its own air and fresh water, but it can’t make dinner.'],
      ['A submarine dives by…', null, ['Letting water into its tanks', 'Folding its hull up smaller', 'Dropping a heavy anchor'], 'It gets heavier than the water it pushes aside, so it sinks.'],
      ['Sonar finds things by sending out sound and listening for the echo. So do…', null, ['Dolphins and bats', 'Cats and dogs', 'Sharks and eels'], 'Dolphins can find a fish in water too muddy to see through.'],
      ['The tube a submarine’s crew uses to look above the waves is a…', null, ['Periscope', 'Telescope', 'Microscope'], 'Newer submarines raise a camera on a mast instead.'],
      ['To come back up, a submarine…', null, ['Blows water out with air', 'Lets in even more water', 'Turns itself upside down'], 'Air takes the water’s place in the tanks, and the submarine gets lighter.']],
    hard: [
      ['In 1960 two people rode the Trieste to the deepest place in the ocean. How deep did they go?', null, ['Nearly 11 km', 'Nearly 4 km', 'Nearly 30 km'], 'Jacques Piccard and Don Walsh went down in the Challenger Deep, near Guam.'],
      ['Put Mount Everest at the bottom of the Challenger Deep, and its top would be…', null, ['2 km under water', '2 km above water', 'Level with the sea'], 'The Deep goes down further than Everest goes up.'],
      ['Around 1620 Cornelis Drebbel showed off one of the first submarines in London’s River Thames. It was powered by…', null, ['People with oars', 'A steam engine', 'A wind-up spring'], 'The oars poked out through leather seals that kept the water out.'],
      ['Canada’s Victoria-class submarines have diesel engines. Deep under water, they run on…', null, ['Batteries', 'Steam', 'Solar power'], 'Diesels need air, so they run near the surface to charge the batteries.'],
      ['Sound travels through sea water at about 1,500 metres a second. Compared with air, that’s…', null, ['More than 4 times faster', 'About half the speed', 'Almost exactly the same'], 'That’s why whales can hear each other from so far away.'],
      ['Sonar that only listens, and never pings, is called…', null, ['Passive', 'Active', 'Reverse'], 'A ping tells everyone else exactly where you are.']]
  }
};
// how long the written paper is on each difficulty: questions, right answers needed, and how many are hard ones
export const PAPER = { Easy: { n: 3, need: 2, hard: 0 }, Normal: { n: 5, need: 4, hard: 2 }, Hard: { n: 10, need: 9, hard: 5 } };
