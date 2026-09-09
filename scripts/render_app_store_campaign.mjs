import fs from 'node:fs/promises';
import path from 'node:path';
import {createRequire} from 'node:module';
import {fileURLToPath} from 'node:url';
const require=createRequire(import.meta.url);
let canvasLib;
try { canvasLib=require('@napi-rs/canvas'); }
catch { canvasLib=require('/Users/ethan/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/@napi-rs/canvas'); }
let sharp;
try { sharp=require('sharp'); }
catch { sharp=require('/Users/ethan/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/sharp'); }
const {createCanvas,loadImage,GlobalFonts}=canvasLib;
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'..');
const campaign=path.join(root,'docs/app-store/campaign-v2');
const assets=path.join(campaign,'assets');
const out=path.join(campaign,'iphone-6.9');
await fs.mkdir(out,{recursive:true});
GlobalFonts.registerFromPath(path.join(assets,'InstrumentSerif-Regular.ttf'),'Instrument Serif');
GlobalFonts.registerFromPath(path.join(assets,'InstrumentSerif-Italic.ttf'),'Instrument Serif Italic');
GlobalFonts.registerFromPath(path.join(assets,'InstrumentSans-Regular.ttf'),'Instrument Sans');
const paper=await loadImage(path.join(assets,'paper-light.png'));
const W=1320,H=2868;
const P={ink:'#28362e',ivory:'#f5f1e7',rust:'#c54f32',sage:'#dbe0ce',muted:'#647065'};
const panels=[
 {name:'01-Cover-Worthy',source:'03-Finished-Cover.png',bg:'paper',label:'PHOTO COVERS',lines:['Your life.','Cover worthy.'],sub:['Turn an ordinary photo','into something worth keeping.'],italic:1},
 {name:'02-Entirely-You',source:'02-Editor.png',bg:'dark',label:'MAKE IT PERSONAL',lines:['One photo.','Entirely you.'],sub:['A headline. A feeling.','Your point of view.'],italic:1},
 {name:'03-Signature-Styles',source:'07-Studio.png',bg:'sage',label:'THE STYLE COLLECTION',lines:['Make it','feel like you.'],sub:['Three signature styles.','Postcard + Film require Plus.'],italic:1},
 {name:'04-Daily-Inspiration',source:'01-Today.png',bg:'paper',label:'NOTICE THE EVERYDAY',lines:['A little','inspiration.'],sub:['A fresh invitation to notice','what’s already around you.'],italic:1}
];
function rr(ctx,x,y,w,h,r){ctx.beginPath();ctx.roundRect(x,y,w,h,r);}
function tracked(ctx,text,x,y,spacing){for(const ch of text){ctx.fillText(ch,x,y);x+=ctx.measureText(ch).width+spacing;}return x;}
function sun(ctx,x,y,color){ctx.save();ctx.translate(x,y);ctx.strokeStyle=color;ctx.fillStyle=color;ctx.lineWidth=5;ctx.lineCap='round';ctx.beginPath();ctx.arc(0,0,11,0,Math.PI*2);ctx.fill();for(let k=0;k<8;k++){let a=k*Math.PI/4;ctx.beginPath();ctx.moveTo(Math.cos(a)*19,Math.sin(a)*19);ctx.lineTo(Math.cos(a)*26,Math.sin(a)*26);ctx.stroke();}ctx.restore();}
const made=[];
for(let i=0;i<panels.length;i++){
 const panel=panels[i], canvas=createCanvas(W,H),ctx=canvas.getContext('2d');
 const dark=panel.bg==='dark',fg=dark?P.ivory:P.ink,muted=dark?'#c7cfbf':P.muted;
 ctx.fillStyle=panel.bg==='sage'?P.sage:dark?P.ink:P.ivory;ctx.fillRect(0,0,W,H);
 if(panel.bg==='paper') {ctx.globalAlpha=.57;ctx.drawImage(paper,0,0,W,H);ctx.globalAlpha=1;}
 if(dark){ctx.save();ctx.globalAlpha=.065;ctx.globalCompositeOperation='screen';ctx.drawImage(paper,0,0,W,H);ctx.restore();}
 // The signature and edition marker use one consistent optical grid.
 sun(ctx,123,118,dark?'#e7a477':P.rust);
 ctx.fillStyle=fg;ctx.font='72px "Instrument Serif"';ctx.fillText('afterglow',169,139);
 ctx.font='27px "Instrument Sans"';ctx.fillStyle=muted;ctx.textAlign='right';ctx.fillText(`0${i+1}  /  04`,1214,131);ctx.textAlign='left';
 ctx.strokeStyle=dark?'#607163':'#b7bead';ctx.lineWidth=1;ctx.beginPath();ctx.moveTo(98,188);ctx.lineTo(1222,188);ctx.stroke();
 ctx.font='27px "Instrument Sans"';ctx.fillStyle=muted;tracked(ctx,panel.label,102,251,5);
 // Large headlines stay legible even at App Store thumbnail size.
 for(let j=0;j<2;j++){
  ctx.font=`176px "${panel.italic===j?'Instrument Serif Italic':'Instrument Serif'}"`;
  if(ctx.measureText(panel.lines[j]).width>1110)throw Error(`Headline too wide: ${panel.lines[j]}`);
  ctx.fillStyle=fg;ctx.fillText(panel.lines[j],96,437+j*170);
 }
 ctx.font='43px "Instrument Sans"';ctx.fillStyle=muted;
 panel.sub.forEach((line,j)=>{if(ctx.measureText(line).width>1120)throw Error('Subtitle overflow');ctx.fillText(line,103,704+j*57);});
 // An original, unretouched screen sits in a simple product presentation frame.
 const shot=await loadImage(path.join(root,'docs/app-store/screenshots',panel.source));
 const x=203,y=870,fw=914,pad=15,sw=fw-2*pad,sh=sw*shot.height/shot.width,fh=sh+2*pad;
 ctx.save();ctx.shadowColor=dark?'rgba(0,0,0,.48)':'rgba(39,48,36,.25)';ctx.shadowBlur=68;ctx.shadowOffsetX=13;ctx.shadowOffsetY=42;ctx.fillStyle='#192019';rr(ctx,x,y,fw,fh,90);ctx.fill();ctx.restore();
 let edge=ctx.createLinearGradient(x,y,x+fw,y+fh);edge.addColorStop(0,'#778176');edge.addColorStop(.10,'#2c322c');edge.addColorStop(.48,'#10170f');edge.addColorStop(.86,'#6f756a');edge.addColorStop(1,'#242d24');ctx.fillStyle=edge;rr(ctx,x,y,fw,fh,90);ctx.fill();
 ctx.strokeStyle=dark?'#8e9a88':'#c4cabb';ctx.lineWidth=1.4;rr(ctx,x+2,y+2,fw-4,fh-4,88);ctx.stroke();
 ctx.save();rr(ctx,x+pad,y+pad,sw,sh,76);ctx.clip();ctx.drawImage(shot,x+pad,y+pad,sw,sh);ctx.restore();
 ctx.strokeStyle='rgba(0,0,0,.44)';ctx.lineWidth=2;rr(ctx,x+pad,y+pad,sw,sh,76);ctx.stroke();
 // Remove the fully opaque alpha channel for Apple's RGB PNG requirement.
 const filename=path.join(out,panel.name+'.png');await sharp(await canvas.encode('png')).removeAlpha().png().toFile(filename);made.push({panel,filename,canvas});
}
// A separate overview is a review artifact, never an App Store upload.
const cw=430,ch=Math.round(cw*H/W),gap=28;
const contact=createCanvas(cw*4+gap*5,ch+gap*2),c=contact.getContext('2d');c.fillStyle='#ebe9e1';c.fillRect(0,0,contact.width,contact.height);
for(let i=0;i<made.length;i++)c.drawImage(made[i].canvas,gap+i*(cw+gap),gap,cw,ch);
await fs.writeFile(path.join(campaign,'Campaign-Overview.png'),await contact.encode('png'));
console.log(JSON.stringify({width:W,height:H,files:made.map(m=>m.filename)},null,2));
