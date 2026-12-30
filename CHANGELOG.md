# Changelog

Versions follow [Semantic Versioning](https://semver.org): PATCH for fixes, polish and documents, MINOR for something new to play with. 1.0.0 will be the Steam release.

## [0.20.0] - 2026-12-30

- After the last penny you can roll the credits: a story at random for each clerk and for everyone you hired, some very serious job titles, and a last word. Different every time.
- They are also on the title screen once you have paid it all.

## [0.19.0] - 2026-12-30

- What is left of the window is now a wide bar under the fine, with large numbers, and turns gold near the end.
- A shout half way and near the end of each window.

## [0.18.0] - 2026-12-30

- At most two of each helper. From level 3 nobody else joins: those two carry more and wear something new each time, from flying goggles to solid gold. Between them they carry what the whole crowd used to, so the pace is the same. Old saves keep their levels.
- The catalogue shows your helper in the next outfit.
- Only at Window 4: the Mother Ship. She comes through the roof, drinks from the heap with a beam and fires the pennies at the Director. Stand in the beam and up you go. Three levels, the last one with a disco ball.

## [0.17.0] - 2026-12-30

- The heap is drawn in patches with a third of the work, and shadows once instead of four times: the empty hall went from 20.7 to 16.3 ms a frame, looking the same.
- When the computer still cannot keep up, the room is drawn a little smaller until it can. The words on the screen stay sharp.

## [0.16.0] - 2026-12-30

- The supercart costs 40,000 and no longer waits for the second window, so the wheelbarrow does not overstay.
- The Penny Vac costs 240,000 and arrives with much of the game left. It holds 1,300 and grabs 75.
- Smaller x2 tags over the crew during overtime.
- run.sh prints up to 200 lines, so a long test no longer hides its result.

## [0.15.0] - 2026-12-30

- Every tool now has its own way of picking coins up: a paw reaches out and tips them into your other paw or the sock, the bucket digs, the wheelbarrow is filled with a shovel, and the supercart has a spinning brush that throws them in.
- Coins fall into the hold one by one, each to its own place, with a clink that rises as it fills. Tools squash as coins land, and a full load jumps and rings.
- A ring round the dot shows how full you are, with the pennies gained floating up from it.
- Arms stretch as far as they need to.

## [0.14.0] - 2026-12-30

- Every so many pennies (500 at first, 40,000 at the end) there is a flash, a shock wave and a whistle, and the whole crew works twice as fast for 20 seconds.
- A bar under the fine shows how close the next one is, and how long it lasts.

## [0.13.0] - 2026-12-30

- Buying the dump truck now brings down a wall: rumble, slow motion, rubble, a skid, and it parks next to the window. The hole stays.
- Every truck upgrade is a part you can see: storeys on the bed, extra axles, flaming exhausts, spoiler, nitro bottles, jet engines, gold everything, a sign on the roof and the nephew at the wheel.
- New parts drop onto the truck when you close the catalogue, and the catalogue shows your own truck with the next part on.
- The magnet grows and lights up as it improves.

## [0.12.0] - 2026-12-30

- Each window is now on a different wall of the building, with its own office, colours and signs. When one is paid its shutters close for good and you walk to the next.
- Three new clerks: Brenda the ostrich (Complaints), Kevin the octopus (Accounts) and the Director, a hamster in a very large chair. Each has their own lines, voice and way of hiding.
- Your crew, the truck and the magnet follow you to the new window.
- Bigger hall. Old saves still load.

## [0.11.0] - 2026-12-30

- All one million pennies can now be paid: four windows, from morning to night, and the truth about the fine.
- Golden penny: every minute or so one pops out of the heap. Triple points for 15 seconds, or a pile of points.
- Economy rebalanced for about 90 purchases across the whole game instead of a few minutes.
- Pennies left on the floor are swept back to the heap, quickly when it is nearly gone.
- The screen shakes when it should.

## [0.10.0] - 2026-12-30

- Supercart: electric, fast, and scoops pennies just by driving into the heap.
- Penny Vac: sucks coins in a spiral from across the room and blows them back out at Gerald.
- Dump truck: fill it, press E, and it backs up beeping and tips the lot through the side window for bonus points.
- Truck upgrades: Bigger Bed, Bulk Discount, The Nephew (sends it alone), Giant Magnet (fills it alone) and Nitro.
- New sounds for all of it.

## [0.9.0] - 2026-12-30

- Five kinds of helpers fetch pennies on their own and throw them through the side windows, up to 29 at once.
- Aliens beam coins straight off the top of the heap.
- Free Coffee makes everyone faster, and the screen shows how many pennies a second they pay.
- Gerald has something to say about each of them.

## [0.8.0] - 2026-12-30

- Upgrades are now a catalogue: a stand that turns what you point at, a page with everything for sale, and a stamp when you buy.
- Tiles fill up as you get closer to the price; what comes later is a dark silhouette.
- Two new upgrades: Louder Bell and Bad Manners. Pure Spite goes up to level 8.

## [0.7.0] - 2026-12-30

- Coins bounce off the heap, slide down it, roll on their edge and rattle flat on the floor.
- Grabbed coins fly into your hold and make the load jump; the load lags when you turn or brake.
- Paws rest apart, open wide to scoop and close around the coins.
- The wheelbarrow stands on the floor in front of you, fills up, climbs the heap and tips forward to throw.
- Gerald counts at a speed a tortoise could manage.

## [0.6.1] - 2026-12-29

### Fixed
- The pile in Gerald's office has a front made of coins; it looked hollow from the counter.
- The pile spreads across the room before it covers Gerald's face.
- His speech bubble no longer hides his eyes.

## [0.6.0] - 2026-12-29

### Added
- Title screen, pause and settings for music, sounds and mouse speed.
- The parking ticket that starts the game and the receipt that ends Window 1.
- Saving: every ten seconds, on every purchase and on closing. The hole you dug is saved too.

### Changed
- Gerald climbs less, so the pennies bury him up to the neck.

## [0.5.0] - 2026-12-29

### Added
- Thirty-five sound effects, all synthesised by `art/audio.py`: coins, bell, shutter, meltdown and Gerald's mumbling.
- Paying without a pause climbs a musical scale.
- Waiting-room music that speeds up a little as Gerald gets angry.

## [0.4.0] - 2026-12-29

### Added
- Three tools to buy: a used sock, a bucket and a wheelbarrow.
- Four upgrades: Quick Paws, Deep Pockets, Comfy Shoes and Pure Spite.
- The shop, on TAB from anywhere: click a card or press 1 to 5.

### Changed
- Window 1 now takes 50,000 pennies.

### Fixed
- Holding the button while grabbing no longer throws everything away when your aim slips off the heap.
- The last thin layers of coins can be grabbed.

## [0.3.0] - 2026-12-29

### Added
- Gerald, a tortoise with forty years in this job, who follows you with his eyes, counts out loud and complains (over fifty lines).
- Anger: coins, the bell and coins to the face raise it, and it multiplies the Petty Points you earn, up to x3.
- Meltdowns: at full anger he throws his papers, hides in his shell and shuts the window. You get a bonus. The side windows stay open.
- Gerald climbs on the pile in his office instead of drowning in it.

## [0.2.0] - 2026-12-29

### Added
- The heap: exactly 1,000,000 pennies you can walk on and dig into anywhere.
- Raccoon paws that grab up to five coins and throw them, with a little help when you aim at Window 1.
- Coins that miss roll on the floor and are picked up by walking over them.
- Paid coins pile up in Gerald's office, and the fine counts down.

## [0.1.0] - 2026-12-29

### Added
- The Department of Fines: hall, Window 1, Gerald's office and the truck that came in through the wall.
- Walking, looking around and jumping, with solid furniture.
- Tests and screenshots from the command line (`run.sh`).

## [0.0.1] - 2026-12-29

- Design document: idea, loop, tools, upgrades, the four windows and the plan.
