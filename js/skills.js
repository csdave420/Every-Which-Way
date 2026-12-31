// Skill trees. Using something earns experience in it, experience earns points, and points buy skills down each branch.
export const save = { xp: {}, tree: {}, lic: {}, best: {}, stat: { jumps: 0, riders: 0, climb: 0, warn: 0, aces: 0, goals: 0, wins: 0 }, loot: {}, log: {}, money: 0, moneyAt: 0, jobs: {}, own: {}, paint: {}, home: null, opt: { invert: false, sound: true } };

const wheels = (back, front, legs, glide, third) => ({
  cols: [
    ['Speed', [['legs', legs, 'Pick up speed 35% faster.'], ['glide', glide, 'Lose half as much speed when you stop pushing.'], ['top', 'Racer', 'Top speed goes up by 22%.']]],
    ['Tricks', [['jump', 'Jump', 'Tap Jump to hop. Steer in the air to spin.'], ['back', back[0], `Hold Back to balance on your ${back[1]}.`], ['front', front[0], `Hold Front to balance on your ${front[1]}.`], ['high', 'High jump', 'Jump 35% harder.']]],
    ['Control', [['steady', 'Steady', 'The balance needle drifts much more slowly.'], third, ['save', 'Save it', 'Every 10 seconds you can shrug off one fall.']]]
  ]
});
const turn = ['turn', 'Tight turns', 'Turn 35% sharper.'];
// for anything with a trick mode: ride, then the basics in order, then tricks once you can jump
const tricky = (o) => ({ cols: [
  ['Ride', [['legs', ...o.legs], o.second, ['top', 'Racer', 'Top speed goes up by 22%.'], ['save', 'Save it', 'Every 10 seconds you can shrug off one fall.']]],
  ['Basics', [['jump', o.jump, 'Tap Jump to leave the ground.'], ['back', o.back[0], `Hold Back to balance on your ${o.back[1]}.`], ['front', o.front[0], `Hold Front to balance on your ${o.front[1]}.`], ['grind', o.grind ?? 'Grind', 'In trick mode, land on a rail to slide along it.']]],
  ['Tricks', [['grab', o.a[0], o.a[1], 'jump'], ['flip', o.b[0], o.b[1]], ['loop', o.c[0], o.c[1]], ['high', 'Big air', 'Jump 35% harder.']]]
] });
export const TREES = {
  bike: { name: 'Bicycle', use: 'Ride', ...wheels(['Back balance', 'back wheel'], ['Front balance', 'front wheel'], 'Strong legs', 'Smooth hubs', ['rough', 'Off-road tires', 'Ride grass, sand and snow at nearly full speed.']) },
  quad: { name: 'Roller skates', use: 'Skate', ...wheels(['Heel balance', 'heels'], ['Toe balance', 'toes'], 'Strong push', 'Smooth bearings', ['rough', 'Big wheels', 'Grass and dirt no longer stop you.']) },
  inline: { name: 'Inline skates', use: 'Skate', ...wheels(['Heel balance', 'heel wheels'], ['Toe balance', 'toe wheels'], 'Strong push', 'Smooth bearings', turn) },
  ice: { name: 'Ice skates', use: 'Skate', ...wheels(['Heel balance', 'heels'], ['Toe balance', 'toe picks'], 'Strong push', 'Sharp blades', turn) },
  bmx: { name: 'BMX', use: 'Ride', ...tricky({ legs: ['Strong legs', 'Pick up speed 35% faster.'], second: ['glide', 'Smooth hubs', 'Lose half as much speed when you stop pedalling.'], back: ['Manual', 'back wheel'], front: ['Nose manual', 'front wheel'], jump: 'Bunny hop', grind: 'Peg grind', a: ['No hands', 'Hold No hands in the air. Push the stick for a superman, no-footer, tabletop or X-up.'], b: ['Tailwhip', 'Tap Tailwhip to swing the whole bike round.'], c: ['Backflip', 'Tap Backflip. You’ll want a ramp.'] }) },
  skate: { name: 'Skateboard', use: 'Skate', ...tricky({ legs: ['Strong push', 'Pick up speed 35% faster.'], second: ['glide', 'Smooth bearings', 'Roll twice as far on every kick.'], back: ['Manual', 'back wheels'], front: ['Nose manual', 'front wheels'], jump: 'Ollie', a: ['Grab', 'Hold Grab in the air. Push the stick to pick which grab.'], b: ['Kickflip', 'Tap Kickflip to roll the board under your feet.'], c: ['Shove-it', 'Tap Shove-it to spin the board flat under your feet.'] }) },
  ski: { name: 'Skis', use: 'Ski', ...tricky({ legs: ['Strong poles', 'Push off 35% harder.'], second: ['turn', 'Carving', 'Turn 35% sharper and keep more of your speed.'], back: ['Tail press', 'tails'], front: ['Nose press', 'tips'], jump: 'Jump', grind: 'Rail slide', a: ['Grab', 'Hold Grab in the air. Push the stick to pick which grab.'], b: ['Backflip', 'Tap Backflip in the air.'], c: ['Front flip', 'Tap Front flip in the air.'] }) },
  board: { name: 'Snowboard', use: 'Ride', ...tricky({ legs: ['Strong push', 'Push off 35% harder.'], second: ['turn', 'Carving', 'Turn 35% sharper and keep more of your speed.'], back: ['Tail press', 'tail'], front: ['Nose press', 'nose'], jump: 'Ollie', grind: 'Rail slide', a: ['Grab', 'Hold Grab in the air. Push the stick to pick which grab.'], b: ['Backflip', 'Tap Backflip in the air.'], c: ['Front flip', 'Tap Front flip in the air.'] }) },
  sled: { name: 'Sled', use: 'Sled', cols: [
    ['Speed', [['legs', 'Running start', 'Push off 35% harder.'], ['glide', 'Waxed runners', 'Slide with half the drag.'], ['top', 'Racer', 'Top speed goes up by 22%.']]],
    ['Tricks', [['jump', 'Hop', 'Tap Jump to hop. Steer in the air to spin.'], ['back', 'Stand up', 'Hold Stand to surf the sled on your feet.'], ['front', 'Belly ride', 'Hold Belly to lie flat, head first, and go 18% faster.'], ['high', 'High hop', 'Jump 35% harder.']]],
    ['Control', [['turn', 'Sharp steering', 'Turn 35% sharper.'], ['rough', 'Wide runners', 'Slide over grass, sand and dirt too.'], ['save', 'Save it', 'Every 10 seconds you can shrug off one fall.']]]] },
  climb: { name: 'Climbing', use: 'Climb', cols: [
    ['Stamina', [['sta1', 'Stamina 1', 'Climb twice as far before you tire. Enough to reach the ledges on the Skyline tower.'], ['sta2', 'Stamina 2', 'Almost twice as far again.'], ['sta3', 'Stamina 3', 'The longest bar, more than six times what you started with.']]],
    ['Speed', [['leap', 'Big leap', 'Leap 50% higher.'], ['fast', 'Fast hands', 'Climb 30% faster.'], ['wind', 'Second wind', 'Stamina comes back twice as fast.']]],
    ['Grip', [['light', 'Light touch', 'Climbing uses 25% less stamina.'], ['hold', 'Rest grip', 'Hanging still uses no stamina.'], ['gasp', 'Last gasp', 'When you run out, you get one last burst before you slip.']]]] },
  car: { name: 'Car', use: 'Drive', cols: [
    ['Engine', [['pull', 'Quick pull', 'Accelerate 22% harder.'], ['top', 'Top end', 'Top speed goes up by 14%.'], ['boost', 'Boost', 'A Boost button: three seconds of extra power, then a short recharge.']]],
    ['Handling', [['grip', 'Grip', 'Corner 25% faster.'], ['drift', 'Drift', 'Slides keep their speed and earn extra experience.'], ['rough', 'Off-road', 'Much faster on grass, sand and snow.']]],
    ['Safety', [['brakes', 'Better brakes', 'Stop 35% harder.'], ['bump', 'Bumpers', 'Knocks cost you half as much speed.'], ['air', 'Big air', 'Fly further off ramps and crests.']]]] },
  moto: { name: 'Motorcycle', use: 'Ride', cols: [
    ['Engine', [['pull', 'Quick pull', 'Accelerate 22% harder.'], ['top', 'Top end', 'Top speed goes up by 14%.'], ['boost', 'Boost', 'A Boost button: three seconds of extra power, then a short recharge.']]],
    ['Handling', [['grip', 'Knee down', 'Lean further and corner 25% faster.'], ['drift', 'Slide', 'Slides keep their speed and earn extra experience.'], ['rough', 'Trail tires', 'Much faster on grass, sand and snow.']]],
    ['Safety', [['brakes', 'Better brakes', 'Stop 35% harder.'], ['stay', 'Stay on', 'It takes a far bigger crash to throw you off.'], ['air', 'Big air', 'Fly further off ramps and crests.']]]] },
  truck: { name: 'Truck', use: 'Drive', cols: [
    ['Engine', [['pull', 'More torque', 'Accelerate 22% harder.'], ['top', 'Long gears', 'Top speed goes up by 14%.'], ['rough', 'Mud tires', 'Much faster on grass, sand and snow.']]],
    ['Handling', [['tight', 'Tight turn', 'Steer 25% further round.'], ['grip', 'Grip', 'Corner 25% faster.'], ['trail', 'Straight trailer', 'The trailer follows closer and swings less.']]],
    ['Safety', [['brakes', 'Air brakes', 'Stop 35% harder.'], ['bump', 'Bull bar', 'Knocks cost you half as much speed.'], ['air', 'Good springs', 'Fly further off crests.']]]] },
  train: { name: 'Train', use: 'Drive', cols: [
    ['Power', [['pull', 'More power', 'Accelerate 30% harder.'], ['cruise', 'Free rolling', 'Coasting holds your speed.'], ['limit', 'Express', 'The automatic brakes give you more leeway on bends.']]],
    ['Stops', [['brakes', 'Better brakes', 'Stop 35% harder.'], ['guide', 'Braking guide', 'The dashboard tells you when to brake for the station.'], ['marker', 'Long doors', 'Open the doors up to 20 m from the marker.']]],
    ['Service', [['doors', 'Quick doors', 'Boarding takes half the time.'], ['crowd', 'Popular line', 'Half as many passengers again at every stop.'], ['bonus', 'Regulars', 'Station stops earn double experience.']]]] },
  plane: { name: 'Plane', use: 'Fly', cols: [
    ['Engine', [['pull', 'Climb power', '20% more thrust.'], ['top', 'Clean wings', 'Less drag, so you fly faster.'], ['short', 'Short take-off', 'Lift off at three quarters of the usual speed.']]],
    ['Agility', [['roll', 'Quick roll', 'Bank into turns 45% faster.'], ['steep', 'Steep turns', 'Bank further for much tighter turns.'], ['barrel', 'Barrel roll', 'A Roll button for a full barrel roll.']]],
    ['Landing', [['wheels', 'Soft wheels', 'Land harder without breaking anything.'], ['stall', 'Stall guard', 'Fly 15% slower before you stall.'], ['field', 'Rough field', 'Land on slopes and bumpy ground.']]]] },
  glider: { name: 'Glider', use: 'Fly', cols: [
    ['Soaring', [['slim', 'Slim wings', 'Glide 20% further.'], ['nose', 'Thermal nose', 'Rising air lifts you 35% faster.'], ['cloud', 'Cloud rider', 'Rising air carries you 200 m higher.']]],
    ['Agility', [['roll', 'Quick roll', 'Bank into turns 45% faster.'], ['steep', 'Steep turns', 'Bank further for much tighter turns.'], ['barrel', 'Barrel roll', 'A Roll button for a full barrel roll.']]],
    ['Launch', [['wheels', 'Soft wheel', 'Land harder without breaking anything.'], ['stall', 'Stall guard', 'Fly 15% slower before you stall.'], ['winch', 'Long winch', 'Runway launches take you half as high again.']]]] },
  balloon: { name: 'Hot air balloon', use: 'Fly', cols: [
    ['Burner', [['burner', 'Big burner', 'Heat up 45% faster.'], ['warm', 'Warm fabric', 'Cool down 40% slower.'], ['high', 'High flyer', 'Your ceiling rises from 520 m to 820 m.']]],
    ['Handling', [['vent', 'Wide vent', 'Vent heat 50% faster.'], ['quick', 'Quick response', 'Climb and sink react twice as fast.'], ['side', 'Side vents', 'Use the stick to nudge the balloon sideways.']]],
    ['Wind', [['chart', 'Wind chart', 'See the wind at more heights.'], ['tail', 'Tailwind', 'The wind carries you 40% faster.'], ['basket', 'Soft basket', 'Touch down gently at any speed.']]]] },
  chute: { name: 'Parachute', use: 'Jump', cols: [
    ['Free fall', [['track', 'Tracking', 'Fly sideways 40% faster in free fall.'], ['slow', 'Wide stance', 'Fall 20% slower for more time to steer.'], ['flip', 'Flips', 'A Flip button in free fall. Every flip earns experience.']]],
    ['Canopy', [['turn', 'Tight turns', 'Turn 45% sharper under the parachute.'], ['float', 'Big canopy', 'Sink 22% slower.'], ['fast', 'Fast canopy', 'Fly forward 28% faster.']]],
    ['Landing', [['flare', 'Long flare', 'Hold a flare 60% longer.'], ['boots', 'Tough boots', 'Walk away from much harder landings.'], ['eye', 'Target eye', 'Landing targets count from further out.']]]] },
  hang: { name: 'Hang glider', use: 'Fly', cols: [
    ['Soaring', [['slim', 'Clean wing', 'Glide 20% further.'], ['nose', 'Thermal nose', 'Rising air lifts you 35% faster.'], ['cloud', 'Cloud rider', 'Rising air carries you 200 m higher.']]],
    ['Handling', [['roll', 'Quick shift', 'Lean into turns 45% faster.'], ['steep', 'Steep turns', 'Bank further for much tighter turns.'], ['loop', 'Loop', 'A Loop button for a full loop.']]],
    ['Feet', [['run', 'Fast run-up', 'Run 20% faster with the wing, so you lift off sooner.'], ['stall', 'Stall guard', 'Fly 15% slower before you stall.'], ['feet', 'Sure feet', 'Land faster and harder without falling over.']]]] },
  kite: { name: 'Kite', use: 'Fly', cols: [
    ['Line', [['line1', 'Longer line', '100 m of line instead of 60.'], ['reel', 'Fast reel', 'Let out and reel in twice as fast.'], ['line2', 'Sky line', 'Another 70 m of line.']]],
    ['Tricks', [['loop', 'Loop', 'A Loop button. Tricks earn experience.'], ['eight', 'Figure eight', 'Sweep the kite across the sky and back.'], ['dive', 'Power dive', 'Drop it at the ground, then pull out.']]],
    ['Kite', [['light', 'Light kite', 'Flies in 40% less wind.'], ['steady', 'Long tail', 'Much less wobble in gusts.'], ['lift', 'Big kite', 'Jump and the kite holds you up.']]]] },
  bunch: { name: 'Party balloons', use: 'Float', cols: [
    ['Balloons', [['puff', 'Big breath', 'Blow up balloons twice as fast.'], ['more', 'Bigger bunch', 'Hold 12 balloons instead of 8.'], ['tough', 'Thick rubber', 'They last to 520 m before popping, not 290 m.']]],
    ['Moves', [['hop', 'Moon jump', 'Jump 35% higher with balloons.'], ['swim', 'Air swimming', 'Steer twice as hard while you float.'], ['dash', 'Let one rip', 'A Dash button: let go of one balloon’s air to shoot forward.']]],
    ['Wind', [['sail', 'Catch the wind', 'The wind carries you 40% faster.'], ['soft', 'Soft landing', 'Never stumble when you touch down.'], ['spare', 'Slow leak', 'High up, balloons pop half as often.']]]] },
  golf: { name: 'Golf', use: 'Play', cols: [
    ['Power', [['power1', 'Longer swing', 'Every club hits 8% further.'], ['rough', 'Strong wrists', 'Rough and sand cost you half as much distance.'], ['power2', 'Big hitter', 'Another 8% further.']]],
    ['Accuracy', [['smooth', 'Smooth swing', 'The perfect zone on the meter gets 50% wider.'], ['wind', 'Wind reader', 'The landing ring allows for the wind.'], ['shape', 'Draw and fade', 'Hold the stick left or right as you strike to bend the ball.']]],
    ['Touch', [['soft', 'Backspin', 'High shots stop much sooner.'], ['reader', 'Green reader', 'See the line a putt will take over the slopes.'], ['again', 'Mulligan', 'Take one shot again on every hole.']]]] },
  putt: { name: 'Mini putt', use: 'Play', cols: [
    ['Eye', [['look', 'Long look', 'The aiming line is twice as long.'], ['bank', 'Bank shots', 'The line shows how the ball bounces.'], ['again', 'Second go', 'Take one putt again on every lane.']]],
    ['Touch', [['steady', 'Steady hands', 'The power meter moves 30% slower.'], ['sticky', 'Sure cup', 'Faster balls still drop.'], ['lively', 'Lively ball', 'The ball keeps more speed off the boards.']]],
    ['Luck', [['slow', 'Lazy machines', 'Windmills and trains move 30% slower.'], ['lucky', 'Lucky ball', 'One ball a lane comes back free from the water.']]]] },
  fish: { name: 'Fishing', use: 'Fish', cols: [
    ['Casting', [['far', 'Long cast', 'Cast 50% further.'], ['aim', 'Heavy float', 'The wind no longer pushes your cast.'], ['quick', 'Good bait', 'Fish bite almost twice as fast.']]],
    ['Fight', [['line', 'Strong line', 'The line holds twice as long before it snaps.'], ['reel', 'Fast reel', 'Reel fish in 40% faster.'], ['calm', 'Steady hands', 'The tension needle moves more slowly.']]],
    ['Luck', [['junk', 'Clean water', 'No more old boots.'], ['big', 'Big fish', 'Fish run 20% longer.'], ['rare', 'Secret spot', 'Rare fish bite three times as often.']]]] },
  boat: { name: 'Motorboat', use: 'Drive', cols: [
    ['Engine', [['pull', 'Quick pull', 'Accelerate 25% harder.'], ['top', 'Top end', 'Top speed goes up by 18%.'], ['boost', 'Boost', 'A Boost button: three seconds of extra power, then a short recharge.']]],
    ['Handling', [['turn', 'Sharp turns', 'Turn 30% tighter.'], ['wave', 'Wave rider', 'Rough water stops slowing you down.'], ['shallow', 'Shallow hull', 'Go in much shallower water.']]],
    ['Kit', [['brakes', 'Reverse thrust', 'Stop 50% harder.'], ['bump', 'Fenders', 'Knocks cost you half as much speed.'], ['finder', 'Fish finder', 'Nearby treasure shows on your map.']]]] },
  sail: { name: 'Sailing', use: 'Sail', cols: [
    ['Sails', [['cloth', 'Bigger sail', 'Sail 18% faster.'], ['point', 'Close to the wind', 'Sail 9 degrees closer to the wind.'], ['spin', 'Spinnaker', 'Much faster with the wind behind you.']]],
    ['Handling', [['tack', 'Clean tacks', 'Keep your speed as you turn through the wind.'], ['light', 'Light air', 'Keep moving when the wind drops.'], ['keel', 'Heavy keel', 'Lean less and never capsize.']]],
    ['Crew', [['oars', 'Bigger motor', 'Go 35% faster on the little motor, with the sail down or into the wind.'], ['bump', 'Fenders', 'Knocks cost you half as much speed.'], ['shallow', 'Lifting keel', 'Go in much shallower water.']]]] },
  soccer: { name: 'Soccer', use: 'Play', cols: [
    ['Ball', [['touch', 'Close control', 'The ball stays nearer your feet and is harder to steal.'], ['curl', 'Curl it', 'Lean the stick as you shoot to bend the ball.'], ['step', 'Step-over', 'A Step-over button that leaves the nearest defender behind.']]],
    ['Shooting', [['finish', 'Clean strike', 'Shots stray about half as much.'], ['power', 'Hard shot', 'Shoot 15% harder.'], ['volley', 'Volleys', 'Shoot or head the ball before it settles.']]],
    ['Team play', [['pass', 'Sharp passing', 'Your passes are faster and straighter.'], ['slide', 'Slide tackle', 'Win the ball from twice as far away.'], ['engine', 'Big engine', 'Sprint for twice as long.']]]] },
  hoops: { name: 'Basketball', use: 'Play', cols: [
    ['Shooting', [['form', 'Good form', 'The green zone on your shot gets 40% wider.'], ['range', 'Deep range', 'Long shots stay nearly as easy as short ones.'], ['quick', 'Quick release', 'Get your shot off 25% faster.']]],
    ['Moves', [['cross', 'Crossover', 'A Cross button that leaves your defender flat-footed.'], ['finish', 'Soft touch', 'Layups almost always drop.'], ['dunk', 'Dunk', 'Sprint at the hoop and tap Layup to slam it.']]],
    ['Defence', [['hops', 'Spring legs', 'Jump higher for blocks and rebounds.'], ['hands', 'Quick hands', 'Steals work far more often.'], ['engine', 'Fresh legs', 'Sprint for twice as long.']]]] },
  football: { name: 'Football', use: 'Play', cols: [
    ['Passing', [['arm', 'Stronger arm', 'Throws get there 15% faster.'], ['touch', 'Touch passes', 'Throws land much closer, whatever the wind.'], ['run', 'Throw on the run', 'Moving no longer spoils your aim.']]],
    ['Running', [['juke', 'Juke', 'A Juke button that leaves a tackler on the grass.'], ['stiff', 'Stiff arm', 'Shake off the first tackle after every catch.'], ['speed', 'Breakaway speed', 'Run 8% faster with the ball.']]],
    ['Team', [['line', 'Strong line', 'Your blockers hold 40% longer.'], ['hands', 'Sure hands', 'Your receivers drop fewer passes.'], ['leg', 'Big leg', 'Kick 12% further, with a wider green zone.']]]] },
  baseball: { name: 'Baseball', use: 'Play', cols: [
    ['Batting', [['contact', 'Good contact', 'A bigger bat ring and more room on timing.'], ['eye', 'Sharp eye', 'See where the pitch is going much sooner.'], ['power', 'Power swing', 'Hit the ball 12% harder.']]],
    ['Pitching', [['control', 'Control', 'A wider green zone, and pitches land where you aim.'], ['slider', 'Slider', 'A fourth pitch that bends sideways late.'], ['heat', 'Heat', 'Every pitch gets there 12% faster.']]],
    ['Fielding', [['glove', 'Quick feet', 'Your fielders cover 13% more ground.'], ['throw', 'Cannon arms', 'Your fielders throw 20% harder.'], ['legs', 'Base stealer', 'You and your runners are 10% faster.']]]] },
  disc: { name: 'Frisbee', use: 'Throw', cols: [
    ['Throwing', [['snap', 'Wrist snap', 'Throw 13% faster, so it flies much further.'], ['forehand', 'Forehand', 'A button to switch hands, so the disc fades the other way.'], ['snap2', 'Full wind-up', 'Another 13% faster.']]],
    ['Control', [['smooth', 'Smooth release', 'Throws leave your hand almost exactly as you aim.'], ['wind', 'Wind reader', 'See the whole flight line, wind included.'], ['putt', 'Soft putts', 'The chains catch from further out.']]],
    ['Biscuit', [['fast', 'Fast paws', 'Biscuit runs 18% faster.'], ['high', 'High jump', 'Biscuit catches discs up to 2.7 m in the air.'], ['treat', 'Treats', 'Half as much experience again for every catch.']]]] },
  archery: { name: 'Archery', use: 'Shoot', cols: [
    ['Strength', [['draw', 'Quick draw', 'Pull the string back 35% sooner.'], ['limbs', 'Stronger bow', 'Arrows fly 12% faster, so they drop and drift less.'], ['limbs2', 'Carbon limbs', 'Another 12% faster.']]],
    ['Steadiness', [['steady', 'Stabiliser', 'A long rod on the front of your bow. Your aim wanders 30% less.'], ['breath', 'Breathing', 'Stay steady at full draw for twice as long.'], ['loose', 'Clean release', 'Arrows leave exactly where the pin was pointing.']]],
    ['Eye', [['scope', 'Scope', 'Zoom in about 40% closer at full draw.'], ['range', 'Rangefinder', 'See how far away the thing you’re aiming at is.'], ['wind', 'Wind reader', 'A blue cross shows where the wind will push your arrow.']]]] },
  fair: { name: 'Comet Park', use: 'Play', cols: [
    ['Rides', [['stomach', 'Iron stomach', 'Keep your hands up twice as long.'], ['ring', 'Ring catcher', 'More time to grab a ring on the carousel.'], ['bump', 'Bumper ace', 'Your bumper car is 18% quicker.']]],
    ['Midway', [['aim', 'Steady hand', 'Your aim wanders half as much.'], ['strong', 'Strong arm', 'A bigger green zone on the high striker.'], ['lucky', 'Lucky streak', 'One extra ticket every time you win.']]],
    ['Crew', [['tips', 'Friendly face', 'Your tips go up by half.'], ['quick', 'Quick hands', 'Guests wait 35% longer.'], ['wise', 'Old hand', 'One mistake each shift is forgiven.']]]] },
  bungee: { name: 'Bungee jumping', use: 'Jump', cols: [
    ['Nerve', [['spring', 'Big spring', 'Leap 40% harder off the edge.'], ['cool', 'Cool head', 'A wider window for jumping right on the count.'], ['bold', 'Crowd pleaser', 'The crowd tips you for any jump over 70 points.']]],
    ['Air', [['tuck', 'Tight tuck', 'Flip 35% faster in a tuck.'], ['late', 'Late finish', 'The cord forgives you if a flip isn’t quite finished.'], ['twist', 'Twister', 'Twists score double.']]],
    ['Cord', [['gauge', 'Depth gauge', 'See how low you’ll go while you’re still falling.'], ['brake', 'Air brakes', 'Tucking and spreading change your depth 80% more.'], ['sense', 'Cord sense', 'Your cords land much closer to the estimate.']]]] },
  hunt: { name: 'Hunting', use: 'Hunt', cols: [
    ['Stalking', [['soft', 'Soft steps', 'Animals hear you from 40% less far away.'], ['still', 'Blend in', 'Animals spot you from 30% less far away.'], ['scent', 'Scent control', 'Your scent carries half as far on the wind.']]],
    ['Tracking', [['track', 'Tracker', 'Tracks show from twice as far, brighter when they’re fresh.'], ['eyes', 'Keen eyes', 'Animals within 130 m show on your map.'], ['call', 'Game call', 'A Call button that can bring animals closer.']]],
    ['Shooting', [['calm', 'Steady breath', 'Your aim wanders 25% less while hunting.'], ['range', 'Rangefinder', 'See how far away the animal is.'], ['vital', 'Anatomy', 'A ring shows where to aim for a clean shot.']]]] },
  swim: { name: 'Swimming', use: 'Swim', cols: [
    ['Strokes', [['breast', 'Breaststroke', 'Swim 30% faster than a dog paddle and tire half as quickly.'], ['crawl', 'Front crawl', 'Push the stick all the way for your fastest steady stroke.'], ['fly', 'Butterfly', 'Sprint turns into a much stronger burst.']]],
    ['Breath', [['under', 'Duck dive', 'A Dive button: hold your breath and go under.'], ['lungs', 'Big lungs', 'Hold your breath 60% longer.'], ['dolphin', 'Dolphin kick', 'Swim 50% faster underwater.']]],
    ['Stamina', [['sta1', 'Strong swimmer', '50 more stamina.'], ['float', 'Back float', 'Rest on your back and recover twice as fast.'], ['sta2', 'Long distance', 'Another 50 stamina.']]]] },
  dive: { name: 'Diving', use: 'Dive', cols: [
    ['Air', [['tank1', 'Bigger tank', '40% more air.'], ['calm', 'Slow breathing', 'Use a quarter less air.'], ['tank2', 'Twin tanks', 'Another 40% more air.']]],
    ['Swimming', [['fins', 'Long fins', 'Swim 30% faster.'], ['kick', 'Kick', 'A Kick button for a burst of speed.'], ['deep', 'Deep suit', 'Your depth limit goes from 22 m to 50 m.']]],
    ['Senses', [['torch', 'Torch', 'See 50% further underwater.'], ['friend', 'Fish friend', 'Fish swim up to you, not away.'], ['sense', 'Treasure sense', 'Nearby treasure shows on your map.']]]] },
  sub: { name: 'Submarine', use: 'Drive', cols: [
    ['Engine', [['pull', 'Stronger motor', 'Accelerate 35% harder.'], ['top', 'Faster screw', 'Top speed goes up by 25%.'], ['quiet', 'Quiet running', 'Sea life ignores you.']]],
    ['Hull', [['quick', 'Quick ballast', 'Rise and sink 60% faster.'], ['turn', 'Big rudder', 'Turn 35% tighter.'], ['hull', 'Thick hull', 'Your depth limit goes from 40 m to 75 m.']]],
    ['Kit', [['lamp', 'Flood lamps', 'See 50% further underwater.'], ['sonar', 'Long sonar', 'Sonar reaches twice as far.'], ['claw', 'Long claw', 'Pick up treasure from 10 m away.']]]] }
};
const NEED = [120, 300, 560, 920, 1400, 2020, 2800, 3760, 4920, 6300, 7900, 9700], FIRST = [40, 100, 180, 280, 400, 540, 700, 880, 1080, 1300];
export const LOWER = new Set(['slalomT', 'golf9', 'putt9', 'swimT', 'disc9', 'race_dash', 'race_town', 'race_ring', 'race_ski', 'race_thunder', 'race_bl2', 'race_st0', 'race_st1', 'race_st2', 'race_st3', 'race_st4']); // records where less is better
export const PACE = { Easy: 2, Normal: 1, Hard: .5 };
export const mode = () => PACE[save.opt.pace] ? save.opt.pace : 'Normal';
// what pays best in each skill
export const TIP = {
  bike: 'Long balances and clean spins earn the most.', quad: 'Long balances and clean spins earn the most.', inline: 'Long balances and clean spins earn the most.', ice: 'Long balances and clean spins earn the most.', bmx: 'Combos of different tricks earn the most.', skate: 'Combos of different tricks earn the most.', ski: 'Gates, turns around the poles, combos and speed all count.', board: 'Gates, turns around the poles, combos and speed all count.', sled: 'Speed, gates, turns around the poles and big jumps all count.', climb: 'Every metre up counts.',
  car: 'Speed, big jumps and drifts earn the most.', moto: 'Speed, big jumps and slides earn the most.', truck: 'Long, fast hauls earn the most.', train: 'Stopping within 2 m of the marker earns the most.', plane: 'Long flights with a gentle landing earn the most.', glider: 'Riding rising air earns the most.', balloon: 'Long flights and a landing earn the most.', chute: 'Bullseyes on the landing targets earn the most.', hang: 'Riding rising air and landing on your feet earn the most.', kite: 'Flying high and mixing tricks earn the most.', bunch: 'Long floats earn the most.', golf: 'Birdies earn the most. A hole in one earns the lot.', putt: 'Fewer putts earn more, and a hole in one earns the most.', soccer: 'Goals, tackles and wins earn the most.', hoops: 'Baskets, blocks, steals and wins earn the most.', football: 'Yards, catches and touchdowns earn the most.', baseball: 'Hits, home runs and strikeouts earn the most.', disc: 'Long catches and low rounds earn the most.', fair: 'Good shifts, big scores and hands-up rides earn the most.', bungee: 'Touching the water, flips and jumping on the count earn the most.', hunt: 'Clean, legal shots earn the most, and giving to the food bank earns extra.', archery: 'Gold at long range, foam animals and match wins earn the most.', swim: 'Every stroke counts. Fast strokes, going under and the 100 m race earn the most.', fish: 'Big, rare fish and following the size limits earn the most.', boat: 'Speed on open water earns the most.', sail: 'Sailing fast, side-on to the wind, earns the most.', dive: 'Treasure, depth and safety stops earn the most.', sub: 'Treasure and deep water earn the most.'
};
const all = {}; for (const s in TREES) { save.xp[s] = 0; save.tree[s] = {}; all[s] = TREES[s].cols.flatMap(c => c[1].map((n, i) => ({ id: n[0], name: n[1], text: n[2], up: n[3] ?? (i ? c[1][i - 1][0] : null) }))); }
export const nodes = s => all[s], size = s => all[s].length;
export const earned = s => Math.min(size(s), NEED.filter(n => save.xp[s] >= n).length), level = s => earned(s) + 1;
export const spent = s => all[s].filter(n => save.tree[s][n.id]).length, points = s => Math.max(0, earned(s) - spent(s)), allPoints = () => Object.keys(TREES).reduce((a, s) => a + points(s), 0);
export const progress = s => { const e = earned(s); if (e >= size(s)) return 1; const a = e ? NEED[e - 1] : 0; return (save.xp[s] - a) / (NEED[e] - a); };
export const toNext = s => { const e = earned(s); return e >= size(s) ? 0 : Math.ceil(NEED[e] - save.xp[s]); };
export const has = (s, id) => !!save.tree[s]?.[id] || !!hook.lend?.(s, id);
export const k = (s, id, yes, no = 1) => save.tree[s]?.[id] ? yes : no;
export const canLearn = (s, id) => { const n = all[s].find(n => n.id === id); return !save.tree[s]?.[id] && points(s) > 0 && (!n.up || !!save.tree[s]?.[n.up]); };
export const learn = (s, id) => { if (!canLearn(s, id)) return false; save.tree[s][id] = 1; return true; };
export const refund = s => { save.tree[s] = {}; };
export const restart = () => { for (const s in TREES) { save.xp[s] = 0; save.tree[s] = {}; } save.resetAt = Date.now(); };
// experience saved under the first, much faster curve keeps the same level on this one
export const convert = (s, x) => { const m = size(s), e = Math.min(m, FIRST.filter(n => x >= n).length), a = e ? FIRST[e - 1] : 0, A = e ? NEED[e - 1] : 0; return e >= m ? NEED[m - 1] : A + (NEED[e] - A) * (x - a) / (FIRST[e] - a); };
export const hook = { point() { }, dirty() { } };
export function gain(s, n, why) { if (!(n > 0) || !TREES[s]) return; const a = earned(s); n *= PACE[save.opt.pace] ?? 1; const was = save.xp[s]; save.xp[s] = Math.min(save.xp[s] + n, NEED[Math.max(size(s), 10) - 1]); hook.dirty(); hook.xp?.(s, save.xp[s] - was, why); if (earned(s) > a) hook.point(s); }
