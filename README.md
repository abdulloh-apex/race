# Crown Racers

Crown Racers is a 3D cartoon car racing game that runs in your browser. Race seven rivals for three laps on tracks made of hexagon tiles floating over sea, candy syrup, icy water, lava, slime and neon.

## Play

Open `index.html` in a modern browser, or play online at **https://abdulloh-apex.github.io/race/**.

## Controls

| Action | Keyboard | Phone |
|---|---|---|
| Steer | ← → or A / D | Drag your finger left or right |
| Jump | Space, W or ↑ | Tap the screen |
| Use a power-up | E, Shift or Enter | Tap the round button |
| Pause | P or Esc | Pause button |

Your car drives forward by itself.

## Features

- **Your racer name:** everyone starts as "Player N" and can pick their own name. Names are one per person and rude words are blocked. It is the same name as in Powder Rush.
- **Online leaderboard:** fastest time on each track, plus most wins.
- **6 tracks:** Splash Bay, Candy Canyon, Frosty Peaks (slippery ice), Lava Loop, Slime Twist and Neon Night. Finish a track to unlock the next one.
- **Falling tiles:** orange tiles shake and drop after someone drives on them, then grow back.
- **Power-ups** from the rainbow boxes: Turbo, Shield, Shockwave, Super jump and Magnet. Rivals use them too.
- **Cup mode:** Sunny Cup and Blaze Cup, three races each with points and a trophy.
- **18 cars** to buy with coins, from a taxi and an ice cream van to a monster truck, a shark and a rocket, plus 11 free paint colours for every car.
- **Missions** that pay bonus coins.
- Ramps with flips, boost pads, coins, name tags over rivals, start lights, minimap, music, weather effects and three rival speeds (Easy, Normal, Hard).
- Saves your coins, cars, paint, best times and missions in your browser.

## Leaderboard setup

Names and the leaderboard use the same free [Supabase](https://supabase.com) project as Powder Rush. Players never sign in.

1. Open the Supabase project, go to the SQL Editor, paste in `supabase/race.sql` and run it once.
2. That's it. The game already has the project URL and the publishable key.

Player names work right away. The Leaderboard button appears by itself once `race.sql` has been run.

## Made by

Made by Abdulloh.

## Built with

[three.js](https://threejs.org/) (loaded from a CDN), plain HTML, CSS and JavaScript. Everything is in a single `index.html` file, so there's no build step.
