# Corrida Maluca ("Crazy Race")

A side-scrolling runner for young kids, built with Godot 4 for the Amazon Fire
TV Stick and played with a Bluetooth gamepad or the TV remote. The in-game text
and voices are in Brazilian Portuguese.

## Features

- **Menus for kids who can't read yet:** big picture cards with 3D icons, and
  the game speaks each option aloud (run `tools/gerar_vozes_menu.sh` on a Mac to
  record those lines).
- **An adventure with an ending:** 22 levels across 5 themed worlds, with a map and
  finish lines. Winning unlocks endless mode.
- **Moves that unlock world by world:** jump and duck, then double jump, glide,
  ground pound and dash.
- **Twenty-two settings:** pits, sandstorms, ice, bouncy jelly, low gravity,
  a food street, the Amazon rainforest, a haunted mansion, São Paulo, Paris,
  Rome and more.
- **Boss fights with unique challenges:** return the golden ball, collect water
  buckets, repeat the arrow sequence. Failing a challenge never costs a life.
- **Three levels picked per player** (easy, normal, hard), the same rules for
  every stage, plus a gentle automatic adjustment.
- **Extras:** daily challenge, relay, practice, stickers, costumes, pet, mount.

## Character art is not included

The original heroes depict real people, so their art, names and name-specific
voice lines are not in this repository. **The game will not run until you add
your own characters:**

1. Copy `data/players.example.gd` to `data/players.gd` and edit the players.
2. For each player prefix (for example `p1`), add transparent PNGs, about 250 px
   tall and facing right, to `personagens/`: `p1_stand`, `p1_duck`, `p1_jump`,
   `p1_slide`, and the run cycle `p1_r0` to `p1_r3`.
3. Optional: round portraits as `fotos/1.png`, `fotos/2.png`, and so on.

## Building

Open the project in Godot 4.7. To export for Fire TV, install the Android build
template, adapt the paths and signing key in `build.sh`, then:

    ./build.sh
    ./instalar.sh <FIRE_TV_IP>

## Rendered scenery

The scenery of the last world, its obstacles and its boss are 3D scenes written
in code (three.js) and rendered to PNG with headless Chrome. To change one, edit
`tools/cenarios3d/<theme>.js`, then:

    python3 tools/cenarios3d/gerar.py <theme> <folder> [piece ...]
    godot --headless --path . --script tools/cenarios3d/preparar.gd -- <folder> <theme>

## License

The source code is released under the MIT License (see `LICENSE`). Boss images
and voice recordings were made with AI tools and are not covered by it.
