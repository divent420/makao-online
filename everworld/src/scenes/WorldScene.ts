import Phaser from "phaser";
const WORLD_WIDTH=2400,WORLD_HEIGHT=1800;
export class WorldScene extends Phaser.Scene{
 private player!:Phaser.Physics.Arcade.Sprite; private cursors!:Phaser.Types.Input.Keyboard.CursorKeys; private wasd!:Record<"up"|"down"|"left"|"right",Phaser.Input.Keyboard.Key>;
 constructor(){super("World")}
 create(){
  this.physics.world.setBounds(0,0,WORLD_WIDTH,WORLD_HEIGHT);this.cameras.main.setBounds(0,0,WORLD_WIDTH,WORLD_HEIGHT);
  const g=this.add.graphics();g.fillStyle(0x638d4d,1);g.fillRect(0,0,WORLD_WIDTH,WORLD_HEIGHT);g.lineStyle(1,0x7aa95b,.24);
  for(let x=0;x<=WORLD_WIDTH;x+=32)g.lineBetween(x,0,x,WORLD_HEIGHT);for(let y=0;y<=WORLD_HEIGHT;y+=32)g.lineBetween(0,y,WORLD_WIDTH,y);g.setDepth(-10);
  if(!this.textures.exists("player")){const p=this.add.graphics();p.fillStyle(0x263e2d);p.fillEllipse(16,27,22,8);p.fillStyle(0x397db1);p.fillRoundedRect(8,9,16,17,4);p.fillStyle(0xedbe8d);p.fillCircle(16,8,7);p.fillStyle(0x74452d);p.fillEllipse(16,3,14,6);p.generateTexture("player",32,32);p.destroy();}
  if(!this.textures.exists("tree")){const t=this.add.graphics();t.fillStyle(0x87502f);t.fillRect(26,32,12,27);t.fillStyle(0x347c43);t.fillCircle(32,26,25);t.fillStyle(0x8bd766);t.fillCircle(24,17,12);t.generateTexture("tree",64,64);t.destroy();}
  this.player=this.physics.add.sprite(1200,900,"player").setCollideWorldBounds(true).setDepth(10).setDamping(true).setDrag(.82).setMaxVelocity(190);
  const obstacles=this.physics.add.staticGroup();for(const [x,y] of [[1080,820],[1190,760],[1320,850],[1450,780],[1550,910],[970,1040],[1740,1050],[1260,1120],[1510,1190],[1850,820],[880,730],[1640,650]])obstacles.create(x,y,"tree").setOrigin(.5,.85).setDepth(y).refreshBody();
  this.physics.add.collider(this.player,obstacles);this.cameras.main.startFollow(this.player,true,.09,.09);
  const kb=this.input.keyboard;if(!kb)throw new Error("Keyboard unavailable");this.cursors=kb.createCursorKeys();this.wasd=kb.addKeys({up:"W",down:"S",left:"A",right:"D"}) as typeof this.wasd;
  this.add.text(16,16,"EVERWORLD  •  GREENWOOD",{fontFamily:"Arial",fontSize:"13px",color:"#f3ead2",backgroundColor:"#17251cdd",padding:{x:10,y:8}}).setScrollFactor(0).setDepth(100);
  this.add.text(16,54,"WASD / arrow keys to move",{fontSize:"11px",color:"#d0d7b8",backgroundColor:"#17251cbb",padding:{x:8,y:6}}).setScrollFactor(0).setDepth(100);
 }
 update(){const left=this.cursors.left.isDown||this.wasd.left.isDown,right=this.cursors.right.isDown||this.wasd.right.isDown,up=this.cursors.up.isDown||this.wasd.up.isDown,down=this.cursors.down.isDown||this.wasd.down.isDown;let x=Number(right)-Number(left),y=Number(down)-Number(up);if(x||y){const l=Math.hypot(x,y);x/=l;y/=l;}this.player.setVelocity(x*190,y*190);}
}