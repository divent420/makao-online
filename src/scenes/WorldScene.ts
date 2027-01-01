import Phaser from "phaser";

const TILE_SIZE = 64;
const WORLD_WIDTH = TILE_SIZE * 40;
const WORLD_HEIGHT = TILE_SIZE * 30;

export class WorldScene extends Phaser.Scene {
  private player!: Phaser.Physics.Arcade.Sprite;
  private cursors!: Phaser.Types.Input.Keyboard.CursorKeys;
  private wasd!: Record<"up" | "down" | "left" | "right", Phaser.Input.Keyboard.Key>;

  constructor() { super("World"); }

  preload() { this.load.image("grass", "assets/grass-64.png"); }

  create() {
    this.physics.world.setBounds(0, 0, WORLD_WIDTH, WORLD_HEIGHT);
    this.cameras.main.setBounds(0, 0, WORLD_WIDTH, WORLD_HEIGHT);
    this.add.tileSprite(0, 0, WORLD_WIDTH, WORLD_HEIGHT, "grass").setOrigin(0).setDepth(-10);

    const pg = this.add.graphics();
    pg.fillStyle(0x263e2d); pg.fillEllipse(32, 54, 42, 14);
    pg.fillStyle(0x397db1); pg.fillRoundedRect(16, 20, 32, 34, 7);
    pg.fillStyle(0xedbe8d); pg.fillCircle(32, 17, 14);
    pg.fillStyle(0x74452d); pg.fillEllipse(32, 7, 28, 12);
    pg.generateTexture("player", TILE_SIZE, TILE_SIZE); pg.destroy();

    const tg = this.add.graphics();
    tg.fillStyle(0x87502f); tg.fillRect(42, 70, 20, 48);
    tg.fillStyle(0x245d36); tg.fillCircle(52, 48, 43);
    tg.fillStyle(0x347c43); tg.fillCircle(35, 38, 29);
    tg.fillStyle(0x8bd766); tg.fillCircle(28, 25, 16);
    tg.generateTexture("tree", 104, 128); tg.destroy();

    this.player = this.physics.add.sprite(1280, 960, "player")
      .setCollideWorldBounds(true).setDepth(10).setDamping(true).setDrag(0.82).setMaxVelocity(220);

    const obstacles = this.physics.add.staticGroup();
    const positions = [[832,640],[1088,512],[1344,704],[1600,576],[1856,896],[704,1216],[1984,1280],[1216,1472],[1600,1536],[2112,768],[576,832],[1792,448]];
    for (const [x,y] of positions) {
      const tree = obstacles.create(x,y,"tree") as Phaser.Physics.Arcade.Sprite;
      tree.setOrigin(0.5,0.9).setDepth(y).refreshBody();
    }
    this.physics.add.collider(this.player, obstacles);
    this.cameras.main.startFollow(this.player,true,0.09,0.09);

    const kb = this.input.keyboard;
    if (!kb) throw new Error("Keyboard unavailable");
    this.cursors = kb.createCursorKeys();
    this.wasd = kb.addKeys({up:"W",down:"S",left:"A",right:"D"}) as typeof this.wasd;

    this.add.text(16,16,"EVERWORLD  •  GREENWOOD",{fontFamily:"Arial",fontSize:"13px",color:"#f3ead2",backgroundColor:"#17251cdd",padding:{x:10,y:8}}).setScrollFactor(0).setDepth(100);
    this.add.text(16,54,"WASD / arrow keys to move  •  64px tiles",{fontSize:"11px",color:"#d0d7b8",backgroundColor:"#17251cbb",padding:{x:8,y:6}}).setScrollFactor(0).setDepth(100);
  }

  update() {
    const left=this.cursors.left.isDown||this.wasd.left.isDown;
    const right=this.cursors.right.isDown||this.wasd.right.isDown;
    const up=this.cursors.up.isDown||this.wasd.up.isDown;
    const down=this.cursors.down.isDown||this.wasd.down.isDown;
    let x=Number(right)-Number(left), y=Number(down)-Number(up);
    if(x||y){const length=Math.hypot(x,y);x/=length;y/=length;}
    this.player.setVelocity(x*220,y*220);
  }
}