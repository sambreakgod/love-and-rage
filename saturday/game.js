'use strict';
const canvas = document.querySelector('canvas'), ctx = canvas.getContext('2d');
const bg = new Image();
bg.src = '../art/home.png';
const ink='#2d132e', cream='#fff6dc', gold='#ffd247', pink='#ff5060', mint='#58e5ac', blue='#75deff';
const tau=Math.PI*2, sin=Math.sin, clamp=(x,a=0,b=1)=>Math.min(b,Math.max(a,x));
const reduced=matchMedia('(prefers-reduced-motion: reduce)').matches;
ctx.scale(2,2);
ctx.lineJoin='round';
ctx.lineCap='round';
function paint(fill,stroke,width){
  if(fill){ctx.fillStyle=fill;ctx.fill()}
  if(stroke && width){ctx.strokeStyle=stroke;ctx.lineWidth=width;ctx.stroke()}
}
function rect(x,y,w,h,r,c,s=ink,b=3){
  ctx.beginPath();ctx.roundRect(x-w/2,y-h/2,w,h,r);paint(c,s,b);
}
function oval(x,y,w,h,c,s=ink,b=3,a=0){
  ctx.beginPath();ctx.ellipse(x,y,w,h,a,0,tau);paint(c,s,b);
}
function line(c,w,...p){
  ctx.beginPath();ctx.moveTo(p[0],p[1]);
  for(let i=2;i<p.length;i+=2)ctx.lineTo(p[i],p[i+1]);
  paint(null,c,w);
}
function label(t,x,y,size,c=cream,max=400,edge=0){
  ctx.font=size+'px Titan, sans-serif';ctx.textAlign='center';ctx.textBaseline='middle';
  if(edge){ctx.lineWidth=edge;ctx.strokeStyle=ink;ctx.strokeText(t,x,y,max)}
  ctx.fillStyle=c;ctx.fillText(t,x,y,max);
}
function at(x,y,angle,z,fn){
  ctx.save();ctx.translate(x,y);ctx.rotate(angle);ctx.scale(z,z);fn();ctx.restore();
}
function burst(x,y,r,c,n=9){
  ctx.beginPath();
  for(let i=0;i<2*n;i++){
    const a=i*Math.PI/n, k=i%2?r:r*.61;
    ctx.lineTo(x+sin(a)*k,y+Math.cos(a)*k);
  }
  ctx.closePath();paint(c,ink,3);
}
function button(t,x,y,w,c=gold,h=50){
  rect(x,y+4,w,h,17,'#110920');rect(x,y,w,h,17,c);
  line('#ffffff80',3,x-w/2+17,y-h/2+6,x+w/2-17,y-h/2+6);
  label(t,x,y+1,19,ink,w-18);
}
function arrow(x,y,dx,dy){
  const a=Math.atan2(dy,dx);
  at(x,y,a,1,()=>{
    const l=Math.hypot(dx,dy);
    for(const [c,w] of [[ink,11],[gold,6]]){
      line(c,w,0,0,l,0);line(c,w,l-12,-11,l,0,l-12,11);
    }
  });
}
let audio, muted=false;
function sound(freq,end,duration=.17,delay=0,type='triangle'){
  if(!audio || muted)return;
  const osc=audio.createOscillator(), gain=audio.createGain(), t=audio.currentTime+delay;
  osc.type=type;osc.frequency.setValueAtTime(freq,t);osc.frequency.exponentialRampToValueAtTime(end,t+duration);
  gain.gain.setValueAtTime(.12,t);gain.gain.exponentialRampToValueAtTime(.0001,t+duration);
  osc.connect(gain).connect(audio.destination);osc.start(t);osc.stop(t+duration);
}
const channels=[
  ['SHOP TV','£89','ONE SOCK','Great. We own 48 left socks.'],
  ['LIVE OPERA','Aaah!','THE HIGH C','The neighbours joined the chorus.'],
  ['WEATHER','99%','SIDEWAYS RAIN','Even the forecast ducked.']
];
let scene,age,time=0,drag=null,cell,notice,noticeTime,distraction,channel,misses,hammer,ending,perfect;
function go(next){scene=next;age=0;drag=null;noticeTime=0}
function reset(){
  cell=[false,false];misses=0;channel=0;hammer=-1;distraction=0;go('steal');
}
reset();
function say(s){notice=s;noticeTime=1.45;sound(230,80,.23)}
function looking(){return scene==='steal' && distraction<=0 && age%4.4>2.85}
function swap(i){
  cell[i]=true;sound(470,830,.19);
  if(cell.every(Boolean)){sound(720,1350,.2,.13);go('choose')}
}
function tune(i){
  channel=i;go('mash');sound(880,120,.32);
  if(i===1)sound(440,1050,1.8,.2,'sine');
  if(i===2)sound(84,30,.85,.18,'sawtooth');
  if(i===0)sound(660,990,.4,.15);
}
function finish(result){
  perfect=result==='duck' && age>=1.7;
  go('result');ending=result;
  if(perfect)sound(1300,2000,.34,.46);
  if(result==='duck'){
    [392,523,659,784].forEach((f,i)=>sound(f,f*1.1,.33,i*.1));
  } else {sound(180,44,.4);sound(120,55,.4,.26)}
}
function update(dt){
  time+=dt;age+=dt;noticeTime-=dt;distraction-=dt;
  if(scene==='steal' && drag?.kind==='remote' && looking() && drag.y>487){
    drag=null;misses++;say('Oi! Hands off the telly!');
  }
  if(scene==='mash'){
    const beat=Math.floor(age*age*1.75);
    if(beat!==hammer){hammer=beat;sound(140+beat*14,64,.10)}
    if(age>1.5 && !cell.every(Boolean))finish('fixed');
    else if(age>[2.7,3.1,2.2][channel]){go('incoming');sound(155,760,.8)}
  }
  if(scene==='incoming' && age>2.25)finish('hit');
}
function point(e){
  const r=canvas.getBoundingClientRect();
  return {x:(e.clientX-r.left)*420/r.width,y:(e.clientY-r.top)*780/r.height};
}
function near(p,x,y,w,h){return Math.abs(p.x-x)<=w/2 && Math.abs(p.y-y)<=h/2}
function start(e){
  if(drag || e.button!==0)return;
  if(!audio && window.AudioContext)audio=new AudioContext();
  if(audio?.state==='suspended')audio.resume().catch(()=>{});
  const p=point(e), grab=kind=>{
    canvas.setPointerCapture(e.pointerId);
    drag={...p,ox:p.x,oy:p.y,kind,id:e.pointerId};
  };
  if(p.y<72){
    if(p.x>348){muted=!muted;sound(330,660)}
    if(p.x<70)reset();
    return;
  }
  if(scene==='steal'){
    if(near(p,113,286,194,150)){
      distraction=3.6;sound(400,1060,.34);noticeTime=0;
    }else if(near(p,270,456,95,123))grab('remote');
    else say('Tap the TV to distract me!');
  }else if(scene==='cover'){
    if(near(p,210,405,220,300))grab('lid');
  }else if(scene==='cells'){
    if(near(p,210,738,310,55)){go('choose');return}
    const i=p.x<210?0:1;
    if(!cell[i] && near(p,85+i*250,466,108,200))grab(i);
  }else if(scene==='choose'){
    for(let i=0;i<3;i++)if(near(p,74+i*136,702,126,84))tune(i);
    if(near(p,113,286,194,150))grab('tuner');
  }else if(scene==='incoming'){
    if(near(p,210,738,320,74))finish('duck');
    else grab('duck');
  }else if(scene==='result' && near(p,210,738,320,74)){
    if(ending==='hit'){go('incoming');sound(155,760,.8)}
    else if(ending==='fixed')go('cells');
    else reset();
  }
}
function move(e){
  if(!drag || drag.id!==e.pointerId)return;
  Object.assign(drag,point(e));
  if(drag.kind==='duck' && (drag.y-drag.oy>66 || Math.abs(drag.x-drag.ox)>85))finish('duck');
}
function release(e){
  if(!drag || drag.id!==e.pointerId)return;
  move(e);
  if(!drag)return;
  const {x,y,ox,oy,kind}=drag;drag=null;
  if(kind==='remote'){
    if(looking()){misses++;say('Caught you! Tap the TV.')}
    else if(y-oy>64){go('cover');sound(350,880)}
    else say('Pull it down to the table.');
  }else if(kind==='lid'){
    if(y-oy>65){go('cells');sound(680,100)}
    else say('Slide the cover down.');
  }else if(typeof kind==='number'){
    if(near({x,y},210,400,170,230))swap(kind);
    else say('Drop it inside the remote.');
  }else if(kind==='tuner'){
    tune(Math.abs(x-ox)<32?0:x<ox?1:2);
  }
}
canvas.onpointerdown=start;canvas.onpointermove=move;canvas.onpointerup=release;
canvas.onlostpointercapture=canvas.onpointercancel=e=>{if(drag?.id===e.pointerId)drag=null};
let last=performance.now();
document.onvisibilitychange=()=>{drag=null;last=performance.now()};

function tv(){
  const show=['mash','incoming','result'].includes(scene) && !(scene==='result' && ending==='fixed');
  at(112,286,0,1,()=>{
    line(ink,9,-60,56,-75,75,75,75,60,56);
    rect(0,0,194,142,15,'#534260',ink,5);
    rect(0,-4,173,114,9,show?['#ef4a7a','#8659e7','#158ab1'][channel]:'#2b9860');
    if(!show){
      for(let j=-2;j<=2;j++)rect(j*32,-4,17,105,1,'#ffffff19',null);
      oval(0,2,26,25,null,cream,2);line(cream,2,0,-36,0,47);
      const x=reduced?0:sin(time*2.6)*60;
      oval(x,15+sin(x*.1)*12,10,10,cream);oval(x,16+sin(x*.1)*12,4,4,ink,null);
      rect(0,-43,154,26,6,ink);label('89:59   •   2 – 2',0,-42,16);
      if(distraction>0){burst(0,3,50,gold);label('VAR?!',0,5,26,ink)}
    }else{
      const [title,price,thing]=channels[channel];
      label(title,0,-43,16,cream);
      if(channel===0){
        line(ink,27,-47,-21,-47,9,-62,14);
        line(gold,21,-47,-21,-47,9,-62,14);
        line(pink,4,-55,-15,-39,-15);
      }else if(channel===1){
        line(ink,7,-48,12,-48,-17,-32,-22);oval(-57,13,10,8,gold);
      }else{
        for(let i=0;i<3;i++)oval(-63+i*14,-14,14,11,cream,null);
        for(let i=0;i<4;i++)line(blue,4,-60+i*12,3,-70+i*12,16);
      }
      label(price,25,0,27,gold,91,4);
      label(thing,0,35,16,cream,150,3);
    }
    oval(76,61,4,4,scene==='mash' && hammer%2?pink:mint,null);
  });
}
function remote(x,y,a,z){
  at(x,y,a,z,()=>{
    rect(0,3,44,99,11,ink);rect(0,0,43,98,11,'#554961');
    oval(-9,-35,6,6,pink,ink,2);
    for(let i=0;i<6;i++)oval(-10+i%3*10,-17+Math.floor(i/3)*10,3.5,3.5,cream,null);
    oval(0,15,13,13,ink);oval(0,15,7,7,blue,null);
    line(cream,3,-8,35,8,35);
  });
}
function cushion(x,y,a,z){
  at(x,y,a,z,()=>{
    ctx.beginPath();ctx.moveTo(-48,-37);
    ctx.quadraticCurveTo(0,-25,48,-37);ctx.quadraticCurveTo(36,0,48,37);
    ctx.quadraticCurveTo(0,26,-48,37);ctx.quadraticCurveTo(-36,0,-48,-37);
    paint('#9662df',ink,4);
    for(const s of [-1,1])for(const t of [-1,1])line('#64369e',3,s*44,t*33,s*32,t*24);
    burst(0,0,24,gold,5);
  });
}
function partner(){
  const caught=looking() || noticeTime>0;
  const hit=scene==='result' && ending==='hit';
  const mad=scene==='mash'||scene==='incoming'||(scene==='result' && ending==='duck');
  const effort=scene==='mash' && !reduced?sin(age*age*12)*clamp(age/2):0;
  const red=mad?clamp(scene==='mash'?age/2:1):0;
  const face='rgb(255,'+(176-98*red)+','+(115-53*red)+')';
  const bounce=reduced?0:sin(time*3)*2;
  at(300,342+bounce+effort*9,mad?effort*.14:caught?.09:-.09,1,()=>{
    oval(0,89,85,74,'#bf2a43',ink,5);
    for(let i=-1;i<=1;i++)rect(i*39,91,19,108,8,'#ff5460',null);
    line(cream,10,-39,49,0,77,39,49);label('11',0,112,41,cream,80,4);
    for(const s of [-1,1]){
      oval(s*76,-4,16,21,face);oval(s*77,-3,7,10,'#cd6044',null);
    }
    oval(0,-17,78,81,face,ink,5);
    oval(-7,-4,66,61,'#ffffff12',null);
    ctx.beginPath();ctx.moveTo(-73,-14);ctx.lineTo(-88,-75);ctx.lineTo(-66,-72);
    ctx.quadraticCurveTo(-91,-126,-32,-109);ctx.lineTo(-41,-131);
    ctx.quadraticCurveTo(-19,-110,14,-124);ctx.bezierCurveTo(72,-144,97,-102,70,-44);
    ctx.lineTo(65,-16);ctx.lineTo(47,-65);ctx.quadraticCurveTo(-13,-40,-57,-63);
    ctx.closePath();paint('#79331e',ink,5);
    line('#cb6531',8,-51,-89,-22,-83,27,-98,48,-97);
    const gaze=mad||caught?0:-11;
    for(const s of [-1,1]){
      const x=31*s;
      oval(x,-18,29,31,'#fff9f2',ink,3);
      oval(x+gaze,-15+(caught?10:0),mad?5:8,mad?7:11,ink,null);
      oval(x+gaze+2,-19+(caught?10:0),2,3,cream,null);
      line(ink,9,s*7,mad?-27:-48,s*52,mad?-58:-51+(caught?s*12:7));
      for(let i=0;i<4;i++)oval(s*(38+i*6),18+i%2*6,1.8,2,'#b24933',null);
    }
    oval(-3,9,12,8,'#ef8159');oval(-6,6,5,2,cream,null);
    if(mad || hit){
      const h=hit?17:12+red*8+effort*4;
      oval(0,38,30,h,ink);
      oval(0,38+h*.5,15,5,pink,null);rect(0,33-h*.4,41,8,4,cream,null);
      for(const s of [-1,1])for(let j=0;j<3;j++)oval(s*(79+j*9),-29-j*14+effort*5,6+j,6+j,cream,ink,2);
    }else line(ink,4,-22,32,1,caught?26:43,23,32);
  });
  // The free hand winds up before the cushion flies.
  const reach=scene==='incoming'?clamp(age*4):0;
  const arm=(x,y,tx,ty)=>{
    line(ink,37,x,y,tx,ty);line('#ffad6d',29,x,y,tx,ty);
    oval(x,y,23,24,'#c02845');line(cream,5,x-15,y+9,x+13,y+12);
    oval(tx,ty,22,19,face);
    for(let j=-1;j<=1;j++)oval(tx+j*10,ty-10,6,9,face,ink,2);
  };
  arm(242,419,249,467+effort*15);
  if(scene!=='mash')arm(366,424,363-reach*43,463-reach*58);
  if(scene==='mash'){
    const punch=hammer%2?15:0;
    remote(245,435+effort*22,-.4+effort*.3,1.1);
    line(ink,41,367,463,289-punch,424);line('#ffae6e',31,367,463,289-punch,424);
    oval(280-punch,421,21,18,'#ffae6e');
    burst(233,394,30,gold);label('!',233,395,26,ink);
  }
}
function battery(x,y,dead,z=1){
  at(x,y,0,z,()=>{
    rect(0,-42,15,10,3,'#beb4bb');
    rect(0,0,39,81,8,dead?'#655866':mint);
    rect(0,-28,38,21,5,'#faad56',ink,2);
    line('#ffffff66',3,-13,-13,-13,29);
    label('+',0,-27,18,ink);label(dead?'×':'✓',0,4,22,dead?cream:ink);
    label(dead?'0%':'99%',0,24,11,dead?cream:ink);
  });
}
function bench(){
  rect(210,362,450,544,0,'#1b102aba',null);
  rect(210,395,184,397,42,'#443a54',ink,6);
  rect(210,382,160,350,30,'#645471');
  for(let j=0;j<2;j++)oval(210,235+24*j,8,8,ink,null);
  rect(210,404,130,178,16,'#20162a');
  for(let i=0;i<2;i++){
    const x=179+62*i;
    battery(x,401,cell[i],1.31);
    if(scene==='cells' && !cell[i]){
      const start=85+250*i;
      if(drag?.kind!==i){
        battery(start,466,true,1.2);
        arrow(start,393,i?-48:48,-41);
      }
    }
  }
  if(scene==='cover'){
    const y=399+clamp((drag?.y-drag?.oy || 0)/160)*160;
    rect(210,y,149,204,18,'#80718c',ink,5);
    for(let j=-2;j<=2;j++)line(ink,4,171,y+j*10,249,y+j*10);
    arrow(210,y+35,0,66+(reduced?0:sin(time*5)*9));
  }else if(typeof drag?.kind==='number')battery(drag.x,drag.y,true,1.4);
}
function sceneArt(){
  if(bg.naturalWidth)ctx.drawImage(bg,2,2,621,621,0,92,420,532);
  tv();partner();
  if(scene==='steal'){
    cushion(117,449,-.12,1);
    const held=drag?.kind==='remote';
    const x=held?270+drag.x-drag.ox:270,y=held?456+drag.y-drag.oy:456;
    oval(211,527,78,25,'#31133160',cream,3);
    if(!held)arrow(221,466,0,45+(reduced?0:sin(time*6)*5));
    remote(x,y,-.23,1.1);
    if(!held)for(let i=0;i<3;i++)oval(253+3*i,450+10*i,10,6,'#ffb679',ink,2);
    if(looking())label('!',225,216,44,pink,44,6);
  }else if(scene==='cells'||scene==='cover')bench();
  else if(scene==='choose'){
    remote(243,496,-.35,1.25);cushion(117,449,-.12,1);
    burst(78,382,37,gold);label('LIVE',78,382,16,ink);
  }else if(scene==='incoming'){
    const f=clamp(age/2.25);
    cushion(313-103*f,445-175*sin(f*3.4),reduced?0:f*tau,reduced?1.5:.7+f*f*3.7);
    rect(210,589,340,19,9,ink);
    rect(45+(1-f)*165,589,Math.max(1,330*(1-f)),11,6,age>=1.7?gold:pink,null);
    line(gold,4,126,577,126,601);
  }else if(scene==='result'){
    if(ending==='hit')cushion(210,350,.25,4.4);
    else if(ending==='fixed')remote(244,448,.18,1.25);
    else{
      const f=reduced?1:clamp(age*2);
      cushion(210-99*f,363-76*f,f*3,.9+f*.4);
      if(f>.8){
        burst(110,291,89,gold);
        label(['SOLD!','ENCORE!','SPLASH!'][channel],110,291,25,ink,133);
      }
      if(!reduced && f>.8)for(let i=0;i<12;i++){
        const x=32+(i*151)%363, y=193+(age*158+i*93)%397;
        at(x,y,.33*sin(age*4+i),1,()=>{
          if(channel===0){
            line(ink,22,0,-17,0,9,-10,14);
            line(i%2?blue:gold,16,0,-17,0,9,-10,14);line(pink,4,-6,-10,6,-10);
          }else if(channel===1){
            line(ink,6,0,9,0,-16,11,-12);oval(-8,10,10,7,gold);
          }else line(blue,6,-6,9,5,-12);
        });
      }
      if(!reduced)for(let i=0;i<31;i++){
        const x=11+(i*157)%398,y=126+(age*160+i*49)%450;
        line([pink,blue,cream,gold][i%4],5,x,y,x+6,y+9*sin(time*5+i));
      }
    }
  }
}
const prompts={
  cover:['Battery cover','Slide the ridged panel down.','No tools. No witnesses.'],
  cells:['Swap in the dead batteries','Drag both 0% cells over the live ones.'],
  choose:['Ruin the equaliser','Pick a channel.'],
  incoming:['CUSHION!','Swipe down or tap DUCK!']
};
function hud(){
  rect(210,46,430,100,0,ink,null);
  label('LAST NERVE',210,23,17,gold);
  label('Saturday Morning',210,61,28,cream,264);
  button('↻',36,46,50,cream,48);button(muted?'OFF':'SFX',384,46,53,muted?cream:mint,48);
  rect(210,703,430,165,0,ink,null);
  let text=prompts[scene];
  let speech='';
  if(scene==='steal'){
    speech=looking()?'I can see those fingers.':distraction>0?'Ref! That’s never offside!':'One goal. That’s all we need.';
    text=looking()?['Freeze! They’re watching.','Tap the TV to distract them.']:['Steal the remote','Drag it down onto the table.'];
    const left=looking()?4.4-age%4.4:Math.max(distraction,2.85-age%4.4);
    const colour=looking()?pink:mint;
    label(looking()?'Watching you':'Eyes on the match',210,727,16,colour);
    rect(210,751,274,10,5,'#684164',null);
    const w=clamp(left/(looking()?1.55:2.85))*274;
    rect(73+w/2,751,Math.max(1,w),10,5,colour,null);
  }
  if(scene==='mash'){
    speech=age<.8?'Where’s the match?!':age<1.6?'Come on, you stupid thing!':'WHY. WON’T. IT. WORK?!';
    text=['Remote control meltdown',cell.every(Boolean)?'Watch out for the cushion…':'One good battery is all it takes.'];
  }
  if(scene==='cover'||scene==='cells')speech='Quick, before the replay!';
  if(scene==='choose')speech='Penalty! In the last minute!';
  if(scene==='incoming')speech=age>=1.7?'NOW!':'Special delivery!';
  if(scene==='result'){
    const won=ending==='duck';
    speech=won?channels[channel][3]:ending==='hit'?'That’s for the penalty.':'Nice try. Still works!';
    text=won?[perfect?'Last-second legend!':'You ducked!',perfect?'Gold timing   •   Close shave!':misses?'Spotted but survived!':'Try dodging when the timer turns gold.']:
      ending==='hit'?['Pillow to the face!','Dodge as soon as the cushion flies.']:['The match is back!','Replace both batteries this time.'];
    button(won?'Another channel?':ending==='fixed'?'Retry the swap':'Dodge again',210,738,285,gold,52);
  }
  if(noticeTime>0)speech=notice;
  if(speech){
    rect(210,146,382,65,21,cream,ink,4);
    label(speech,210,146,21,ink,352);
  }
  if(scene==='choose'){
    label('Pick a channel',210,652,24,gold);
    channels.forEach(([name],i)=>button(name,74+i*136,710,128,[pink,gold,blue][i],65));
  }else{
    label(text[0],210,652,25,gold,390);
    label(text[1],210,689,17,cream,386);
    if(text[2])label(text[2],210,742,17,blue);
    if(scene==='cells')button('Risk it with live batteries',210,738,300,cream);
    if(scene==='incoming')button('DUCK!',210,738,303,mint);
  }
  const spoken=text.slice(0,2).join(' ');
  const output=document.querySelector('output');
  if(output.textContent!==spoken)output.textContent=spoken;
}
function frame(now){
  const dt=clamp((now-last)/1000,0,.1);last=now;
  if(!document.hidden)update(dt);
  ctx.fillStyle=ink;ctx.fillRect(0,0,420,780);
  sceneArt();hud();requestAnimationFrame(frame);
}
document.fonts.load('24px Titan').finally(()=>requestAnimationFrame(frame));
