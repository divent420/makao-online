import Phaser from "phaser";
import { WorldScene } from "./scenes/WorldScene";
import "./style.css";
new Phaser.Game({type:Phaser.AUTO,parent:"game",backgroundColor:"#17251c",pixelArt:true,antialias:false,scale:{mode:Phaser.Scale.RESIZE,width:960,height:600},physics:{default:"arcade",arcade:{debug:false}},scene:[WorldScene]});