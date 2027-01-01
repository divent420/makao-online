(() => {
  "use strict";

  const canvas = document.getElementById("game");
  const ctx = canvas.getContext("2d", { alpha: false });
  const info = document.getElementById("coordinates");
  const message = document.getElementById("game-message");
  const reset = document.getElementById("reset");

  const WORLD = { width: 2800, height: 1900 };
  const VIEW = { width: canvas.width, height: canvas.height };
  const PLAYER_SPEED = 190;
  const keys = new Set();
  let active = false;
  let lastTime = 0;
  let walkTime = 0;
  let isMoving = false;

  const player = { x: 1400, y: 950, direction: "down" };
  const images = {
    player: loadImage("./assets/player-sprites.svg"),
    environment: loadImage("./assets/environment-sprites.svg"),
    ground: loadImage("./assets/grass.png")
  };

  function loadImage(src) {
    const image = new Image();
    image.src = src;
    return image;
  }

  function seededRandom(seed) {
    let value = seed >>> 0;
    return () => {
      value = (value * 1664525 + 1013904223) >>> 0;
      return value / 4294967296;
    };
  }

  const random = seededRandom(20270101);
  const objects = [];
  const obstacles = [];

  function addObject(type, x, y, scale = 1, blocks = false) {
    const object = { type, x, y, scale };
    objects.push(object);
    if (blocks) obstacles.push(object);
  }

  function createWorld() {
    // The spawn area stays clear, with a fixed forest beyond it.
    for (let i = 0; i < 145; i++) {
      const x = 55 + random() * (WORLD.width - 110);
      const y = 55 + random() * (WORLD.height - 110);
      if (Math.hypot(x - player.x, y - player.y) < 150) continue;
      const type = ["tree", "tree", "pine", "autumn"][Math.floor(random() * 4)];
      addObject(type, x, y, 0.82 + random() * 0.38, true);
    }
    for (let i = 0; i < 54; i++) {
      const x = 45 + random() * (WORLD.width - 90);
      const y = 45 + random() * (WORLD.height - 90);
      if (Math.hypot(x - player.x, y - player.y) < 100) continue;
      addObject("rock", x, y, 0.78 + random() * 0.55, true);
    }
    for (let i = 0; i < 105; i++) {
      addObject("bush", random() * WORLD.width, random() * WORLD.height, 0.75 + random() * 0.55);
    }
    for (let i = 0; i < 35; i++) {
      addObject("berries", random() * WORLD.width, random() * WORLD.height, 0.8 + random() * 0.4);
    }
    for (let i = 0; i < 24; i++) {
      addObject("mushroom", random() * WORLD.width, random() * WORLD.height, 0.8 + random() * 0.5);
    }
    for (let i = 0; i < 20; i++) {
      const x = random() * WORLD.width;
      const y = random() * WORLD.height;
      addObject(random() > 0.5 ? "stump" : "log", x, y, 0.8 + random() * 0.5, true);
    }
    for (let i = 0; i < 420; i++) {
      addObject(random() > 0.55 ? "flower" : "grass", random() * WORLD.width, random() * WORLD.height, 0.7 + random() * 0.7);
    }
  }

  const sprites = {
    tree:     { x: 0,   y: 0,   sw: 96, sh: 128, w: 90, h: 120, anchor: 12, radius: 22 },
    pine:     { x: 96,  y: 0,   sw: 96, sh: 128, w: 84, h: 116, anchor: 12, radius: 18 },
    autumn:   { x: 192, y: 0,   sw: 96, sh: 128, w: 90, h: 120, anchor: 12, radius: 22 },
    rock:     { x: 288, y: 0,   sw: 64, sh: 64,  w: 48, h: 48,  anchor: 4, radius: 17 },
    bush:     { x: 352, y: 0,   sw: 64, sh: 64,  w: 52, h: 48,  anchor: 5, radius: 0 },
    berries:  { x: 416, y: 0,   sw: 64, sh: 64,  w: 52, h: 48,  anchor: 5, radius: 0 },
    flower:   { x: 288, y: 64,  sw: 48, sh: 48,  w: 24, h: 24,  anchor: 2, radius: 0 },
    mushroom: { x: 336, y: 64,  sw: 48, sh: 48,  w: 29, h: 30,  anchor: 2, radius: 0 },
    stump:    { x: 384, y: 64,  sw: 48, sh: 48,  w: 34, h: 35,  anchor: 2, radius: 12 },
    log:      { x: 432, y: 64,  sw: 80, sh: 48,  w: 59, h: 35,  anchor: 2, radius: 15 },
    grass:    { x: 288, y: 128, sw: 48, sh: 64,  w: 25, h: 30,  anchor: 2, radius: 0 }
  };

  function drawGround(cameraX, cameraY) {
    ctx.fillStyle = "#83b961";
    ctx.fillRect(0, 0, VIEW.width, VIEW.height);
    const tile = images.ground;
    const tileSize = 32; // Native grass sprite size: 32 × 32 pixels.
    const startX = Math.floor(cameraX / tileSize) * tileSize;
    const startY = Math.floor(cameraY / tileSize) * tileSize;
    for (let y = startY; y < cameraY + VIEW.height + tileSize; y += tileSize) {
      for (let x = startX; x < cameraX + VIEW.width + tileSize; x += tileSize) {
        const sx = x - cameraX;
        const sy = y - cameraY;
        if (tile.complete && tile.naturalWidth) {
          ctx.drawImage(tile, sx, sy, tileSize, tileSize);
        }
      }
    }
  }

  function drawObject(object, cameraX, cameraY) {
    const sprite = sprites[object.type];
    const image = images.environment;
    if (!sprite || !image.complete || !image.naturalWidth) return;

    const screenX = object.x - cameraX;
    const screenY = object.y - cameraY;
    if (screenX < -130 || screenX > VIEW.width + 130 || screenY < -150 || screenY > VIEW.height + 80) return;

    const width = sprite.w * object.scale;
    const height = sprite.h * object.scale;
    ctx.drawImage(
      image,
      sprite.x, sprite.y, sprite.sw, sprite.sh,
      Math.round(screenX - width / 2),
      Math.round(screenY - height + sprite.anchor * object.scale),
      Math.round(width), Math.round(height)
    );
  }

  function collides(x, y) {
    for (const object of obstacles) {
      const sprite = sprites[object.type];
      const radius = (sprite ? sprite.radius : 0) * object.scale + 10;
      if (radius > 10 && Math.hypot(x - object.x, y - object.y) < radius) return true;
    }
    return false;
  }

  function drawPlayer() {
    const image = images.player;
    if (!image.complete || !image.naturalWidth) return;

    const rowByDirection = { down: 0, left: 1, right: 2, up: 3 };
    const frame = isMoving ? Math.floor(walkTime * 9) % 4 : 0;
    const row = rowByDirection[player.direction];
    ctx.drawImage(
      image,
      frame * 48, row * 64, 48, 64,
      VIEW.width / 2 - 30, VIEW.height / 2 - 62, 60, 80
    );
  }

  function render() {
    const cameraX = Math.max(0, Math.min(WORLD.width - VIEW.width, player.x - VIEW.width / 2));
    const cameraY = Math.max(0, Math.min(WORLD.height - VIEW.height, player.y - VIEW.height / 2));
    drawGround(cameraX, cameraY);

    const visible = objects
      .filter((object) => object.x > cameraX - 100 && object.x < cameraX + VIEW.width + 100 &&
                          object.y > cameraY - 150 && object.y < cameraY + VIEW.height + 100)
      .map((object) => ({ y: object.y, draw: () => drawObject(object, cameraX, cameraY) }));

    visible.push({ y: player.y, draw: drawPlayer });
    visible.sort((a, b) => a.y - b.y);
    for (const item of visible) item.draw();

    info.textContent = "X: " + Math.round(player.x) + " · Y: " + Math.round(player.y);
  }

  function update(timestamp) {
    const delta = lastTime ? Math.min((timestamp - lastTime) / 1000, 0.04) : 0;
    lastTime = timestamp;

    let dx = (keys.has("right") ? 1 : 0) - (keys.has("left") ? 1 : 0);
    let dy = (keys.has("down") ? 1 : 0) - (keys.has("up") ? 1 : 0);
    isMoving = dx !== 0 || dy !== 0;

    if (isMoving) {
      if (Math.abs(dx) > Math.abs(dy)) player.direction = dx > 0 ? "right" : "left";
      else player.direction = dy > 0 ? "down" : "up";

      const length = Math.hypot(dx, dy);
      dx /= length;
      dy /= length;

      const nextX = Math.max(16, Math.min(WORLD.width - 16, player.x + dx * PLAYER_SPEED * delta));
      const nextY = Math.max(16, Math.min(WORLD.height - 16, player.y + dy * PLAYER_SPEED * delta));

      if (!collides(nextX, player.y)) player.x = nextX;
      if (!collides(player.x, nextY)) player.y = nextY;
      walkTime += delta;
      message.classList.add("hidden");
      active = true;
    }

    render();
    requestAnimationFrame(update);
  }

  const keyMap = {
    w: "up", arrowup: "up",
    a: "left", arrowleft: "left",
    s: "down", arrowdown: "down",
    d: "right", arrowright: "right"
  };

  window.addEventListener("keydown", (event) => {
    const direction = keyMap[event.key.toLowerCase()];
    if (!direction || (!active && document.activeElement !== canvas)) return;
    keys.add(direction);
    event.preventDefault();
  });

  window.addEventListener("keyup", (event) => {
    const direction = keyMap[event.key.toLowerCase()];
    if (direction) {
      keys.delete(direction);
      event.preventDefault();
    }
  });

  window.addEventListener("blur", () => keys.clear());

  canvas.addEventListener("pointerdown", () => {
    active = true;
    canvas.focus();
    message.classList.add("hidden");
  });

  document.querySelectorAll("[data-dir]").forEach((button) => {
    const direction = button.dataset.dir;
    button.addEventListener("pointerdown", (event) => {
      event.preventDefault();
      active = true;
      keys.add(direction);
      message.classList.add("hidden");
      button.setPointerCapture(event.pointerId);
    });
    const release = () => keys.delete(direction);
    button.addEventListener("pointerup", release);
    button.addEventListener("pointercancel", release);
    button.addEventListener("lostpointercapture", release);
  });

  reset.addEventListener("click", () => {
    player.x = WORLD.width / 2;
    player.y = WORLD.height / 2;
    player.direction = "down";
    keys.clear();
    active = true;
    canvas.focus();
    message.classList.add("hidden");
  });

  createWorld();
  render();
  requestAnimationFrame(update);
})();