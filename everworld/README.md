# Everworld — Forest prototype

Everworld is a standalone browser game prototype developed alongside Makao Online. It lives in this folder so it does not change the Makao game's root entry point or scripts.

## Run locally

From the repository root:

```bash
python -m http.server 8000
```

Open [http://localhost:8000/everworld/](http://localhost:8000/everworld/).

You can also serve the `everworld` directory with any static web server.

## Controls

- **WASD** or **arrow keys** to move.
- Click the game area once to focus it.
- Touch directional controls are available on small screens.
- Use **Return to start** to reset the player.

## What's included

- Large scrolling forest map with a camera that follows the player.
- Four-direction player sprite sheet with four frames per direction.
- Reusable environment sprite sheet for trees, rocks, bushes, berries, flowers, mushrooms, logs and stumps.
- User-provided 32 × 32 grass PNG tiled at its native pixel size.
- Basic collision for trees, rocks, logs and stumps.

## Current scope

Walking and exploring only. There is no combat, inventory, quests, saving or multiplayer yet.

## Asset files

- `assets/player-sprites.svg` — 4 directions × 4 frames (48 × 64 px per frame).
- `assets/environment-sprites.svg` — reusable environment objects.
- `assets/grass.png` — user-provided 32 × 32 grass sprite, rendered at native size.
