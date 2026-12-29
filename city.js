'use strict';
const T=THREE,$=id=>document.getElementById(id),rnd=a=>a[Math.random()*a.length|0];
const Q=new URLSearchParams(location.search),LAKE=Q.has('pokhara'),POK=LAKE||Q.has('bike');
const R=new T.WebGLRenderer({antialias:true});R.setPixelRatio(Math.min(devicePixelRatio,1.25));document.body.prepend(R.domElement);
const S=new T.Scene(),C=new T.PerspectiveCamera(65,1,.5,900),FX=makeFX(R,S);
function size(){R.setSize(innerWidth,innerHeight);C.aspect=innerWidth/innerHeight;C.updateProjectionMatrix();}
addEventListener('resize',size);size();
S.background=new T.Color(0x9aa8a4);S.fog=new T.Fog(0x9aa8a4,20,160);
S.add(new T.HemisphereLight(0xe8f0ff,0x403020,.85));const sun=new T.DirectionalLight(0xffdfa8,.7);sun.position.set(3,8,2);S.add(sun);
const std=(c,e)=>new T.MeshStandardMaterial({color:c,emissive:e||0,roughness:.6});
function add(geo,m,x,y,z,p=S){const o=new T.Mesh(geo,m);o.position.set(x,y,z);p.add(o);return o;}
const box=(w,h,d)=>new T.BoxGeometry(w,h,d);
const flat=new T.PlaneGeometry(2000,2000);flat.rotateX(-Math.PI/2);
const earth=add(flat,FX.pbr(0x7a6a52,500),0,-.05,0),grounds=[earth];
const dark=std(0x151515),red=std(0x551100,0xff2a10),lamp=std(0xffffee,0xffe0a0);
function vehicle(color,w,h,l){const g=new T.Group();
  add(box(w,h*.55,l),std(color),0,.5+h*.27,0,g);add(box(w*.92,h*.45,l*.6),std(color),0,.5+h*.77,.1,g);
  add(box(w*.94,h*.3,l*.5),dark,0,.5+h*.78,.1,g);
  for(const x of[-1,1]){add(box(.25,.15,.05),red,x*w*.35,.7,l/2,g);add(box(.25,.2,.05),lamp,x*w*.35,.7,-l/2,g);
    for(const z of[-1,1])add(new T.CylinderGeometry(.35,.35,.25,12),dark,x*w/2,.35,z*l*.32,g).rotation.z=Math.PI/2;}
  S.add(g);return g;}
function bike(){const g=new T.Group();add(box(.3,.4,1.3),std(rnd([0xaa1111,0x1133aa,0x111111])),0,.6,0,g);
  add(box(.4,.7,.3),std(0x334455),0,1.15,.1,g);add(new T.SphereGeometry(.22,10,8),std(0xdddddd),0,1.7,0,g);
  for(const z of[-.6,.6])add(new T.TorusGeometry(.25,.09,6,12),dark,0,.34,z,g).rotation.y=Math.PI/2;S.add(g);return g;}
function cow(){const g=new T.Group(),m=std(rnd([0x8a5a35,0xe8e0d0,0x222222]));add(box(.7,.7,1.6),m,0,1,0,g);add(box(.4,.45,.5),m,0,1.35,-.95,g);
  for(const x of[-.25,.25])for(const z of[-.6,.6])add(box(.15,.7,.15),m,x,.35,z,g);S.add(g);return g;}
const car=POK?bike():vehicle(0xd9601f,2,1.6,3.4);
if(POK){add(box(.5,.4,.5),std(0xd9601f),0,1.2,.55,car);add(box(.2,.2,.05),red,0,.8,.85,car);add(box(.25,.25,.05),lamp,0,1,-.7,car);}else add(box(1.7,.3,1.6),dark,0,2.2,.1,car);
// Machhapuchhre (uttar tira)
const himal=new T.Group();if(LAKE){S.add(himal);for(const[x,h,r]of[[-30,190,90],[0,170,70],[-190,110,120],[170,130,140],[330,90,120]]){
const m=new T.MeshBasicMaterial({color:0x7890a8,fog:false}),w=new T.MeshBasicMaterial({color:0xf4f6ff,fog:false});
add(new T.ConeGeometry(r,h,5),m,x,h/2,-600,himal);add(new T.ConeGeometry(r*.5,h*.5,5),w,x,h*.755,-598,himal);}}
const goal=add(new T.CylinderGeometry(2,2,14,16,1,true),new T.MeshBasicMaterial({color:0xffaa22,transparent:true,opacity:.5,side:T.DoubleSide}),0,7,0);goal.visible=false;let done=0;
function newGoal(){const p=rnd(rnd(roads));goal.position.set(p.x,7,p.z);goal.visible=true;}
const n=1500,rp=new Float32Array(n*6),rg=new T.BufferGeometry();
function drop(i,y){const x=Math.random()*40-20,z=Math.random()*40-20;rp.set([x,y,z,x,y-.6,z],i*6);}
for(let i=0;i<n;i++)drop(i,Math.random()*15);rg.setAttribute('position',new T.BufferAttribute(rp,3));
const rain=new T.LineSegments(rg,new T.LineBasicMaterial({color:0xc8d8e8,transparent:true,opacity:.35}));rain.frustumCulled=false;S.add(rain);

async function getJSON(u){const r=await fetch(u);if(!r.ok)throw Error(r.status);return r.json();}
async function load(){
  const q=LAKE?'Pokhara Lakeside':new URLSearchParams(location.search).get('q')||'Bhadrapur, Nepal';
  $('msg').textContent=q+' ko naksa aaudai chha…';
  const key='map:'+q;let d;
  try{d=JSON.parse(localStorage.getItem(key));}catch(e){}
  if(!d){
    const f=LAKE?[{lat:28.209,lon:83.958}]:await getJSON('https://nominatim.openstreetmap.org/search?format=json&limit=1&countrycodes=np&q='+encodeURIComponent(q));
    if(!f.length)throw Error('thau bhetiena');
    const at=`(around:400,${f[0].lat},${f[0].lon})`;
    const o=await getJSON('https://overpass-api.de/api/interpreter?data='+encodeURIComponent(`[out:json][timeout:25];(way[highway]${at};way[building]${at};way[natural=water]${at};relation[natural=water]${at};);out geom;`));
    d={lat:+f[0].lat,lon:+f[0].lon,ways:o.elements};
    try{localStorage.setItem(key,JSON.stringify(d));}catch(e){}
  }
  build(d,q);
}
const roads=[],npcs=[];
function build(d,q){
  const k=111320*Math.cos(d.lat*Math.PI/180);
  const pts=w=>w.geometry.map(p=>new T.Vector3((p.lon-d.lon)*k,0,-(p.lat-d.lat)*110540));
  const asphalt=FX.pbr(0x34343a,1),walls=[0xc96f4a,0xd8c9a8,0x6f9fb0,0xb55a6a,0xe0b44c,0x8a9a6a].map(c=>FX.pbr(c,.4)),tank=std(0x111111),sign=[std(0x220000,0xff3322),std(0x002211,0x22ff88),std(0x221100,0xffaa22)];
  let count=0;
  // Phewa Tal: tukra outer line jodera paani
  const lake=std(0x2f6f8f);lake.metalness=.6;lake.roughness=.15;
  for(const w of d.ways){if(!w.tags||w.tags.natural!=='water')continue;
    const parts=(w.members?w.members.filter(m=>m.role==='outer'&&m.geometry):[w]).map(pts);
    while(parts.length){const ring=parts.shift();let found=true;
      while(found){found=false;const e=ring[ring.length-1];
        for(let i=0;i<parts.length;i++){const p=parts[i];if(p[0].distanceTo(e)<1)ring.push(...p.slice(1));else if(p[p.length-1].distanceTo(e)<1)ring.push(...p.reverse().slice(1));else continue;parts.splice(i,1);found=true;break;}}
      if(ring.length>2){const g=new T.ShapeGeometry(new T.Shape(ring.map(v=>new T.Vector2(v.x,-v.z))));g.rotateX(-Math.PI/2);add(g,lake,0,-.02,0);}}}
  for(const w of d.ways){
    if(!w.geometry||w.tags.natural)continue;const p=pts(w);
    if(w.tags.highway){
      if(/footway|path|steps/.test(w.tags.highway))continue;
      roads.push(p);
      for(let i=1;i<p.length;i++){const a=p[i-1],b=p[i],len=a.distanceTo(b),g=new T.PlaneGeometry(7,len+3);g.rotateX(-Math.PI/2);
        const y=.01+Math.random()*.01,r=add(g,asphalt,(a.x+b.x)/2,y,(a.z+b.z)/2),w2=add(g,FX.wet,r.position.x,y+.02,r.position.z);
        r.rotation.y=w2.rotation.y=Math.atan2(b.x-a.x,b.z-a.z);grounds.push(r,w2);}
    }else if(count<250){
      count++;const h=3*(Math.min(+w.tags['building:levels']||2+(count%3),8));
      const sh=new T.Shape(p.map(v=>new T.Vector2(v.x,-v.z))),g=new T.ExtrudeGeometry(sh,{depth:h,bevelEnabled:false});g.rotateX(-Math.PI/2);
      add(g,rnd(walls),0,0,0);const v=p[0];
      add(new T.CylinderGeometry(.5,.5,1,10),tank,v.x,h+.5,v.z);
      if(count%3===0)add(box(1.6,.5,.15),rnd(sign),v.x,2.6,v.z);
    }
  }
  if(!roads.length)throw Error('yaha sadak ko data chhaina');
  for(let i=0;i<30;i++){
    const kind=rnd(['bike','bike','bike','micro','truck','tempo','cow']);
    const m=kind==='bike'?bike():kind==='cow'?cow():kind==='micro'?vehicle(0xeeeeee,1.8,2,3.8):kind==='truck'?vehicle(rnd([0x1d6fb8,0xc0272d]),2.2,2.8,5):vehicle(0x2e8b45,1.4,1.7,2.4);
    const road=rnd(roads);
    npcs.push({m,road,i:Math.random()*(road.length-1)|0,u:0,dir:1,kind,v:kind==='cow'?.3:kind==='bike'?9:5,stop:0});
  }
  const a=roads[0][0],b=roads[0][1];car.position.copy(a);heading=Math.atan2(a.x-b.x,a.z-b.z);
  $('msg').textContent='';name=q;ready=true;if(POK)newGoal();
}
const keys={};let ready=false,speed=0,heading=0,name='',last=0,hits=0,cool=0;
addEventListener('keydown',e=>keys[e.code]=true);addEventListener('keyup',e=>keys[e.code]=false);
for(const b of $('pad').children){const set=v=>()=>keys[b.dataset.k]=v;b.onpointerdown=set(true);b.onpointerup=b.onpointercancel=b.onpointerleave=set(false);}
function traffic(x,dt,t){
  let a=x.road[x.i+(x.dir<0?1:0)],b=x.road[x.i+(x.dir<0?0:1)];
  const len=a.distanceTo(b)||1;
  if(x.kind==='micro'&&Math.random()<dt*.08)x.stop=3; // jaha pani rokne
  x.stop-=dt;
  if(x.stop<=0&&x.m.position.distanceTo(car.position)>4)x.u+=x.v*dt/len;
  if(x.u>=1){x.u=0;x.i+=x.dir;if(x.i<0||x.i>x.road.length-2){x.dir*=-1;x.i+=x.dir;}return;}
  const dx=(b.x-a.x)/len,dz=(b.z-a.z)/len;
  let off=x.kind==='cow'?.3:1.8; // Nepal: baya side
  if(x.kind==='bike')off+=Math.sin(t/600+x.v*x.i)*1.2;
  x.m.position.set(a.x+(b.x-a.x)*x.u+dz*off,0,a.z+(b.z-a.z)*x.u-dx*off);
  x.m.rotation.y=Math.atan2(-dx,-dz);
}
function loop(t){
  const dt=Math.min((t-last)/1000,.05);last=t;
  if(ready){
    const up=keys.ArrowUp||keys.KeyW,down=keys.ArrowDown||keys.KeyS;
    speed=Math.max(-5,Math.min(20,speed+(up?9:down?-16:speed>0?-4:4)*dt));
    if(!up&&!down&&Math.abs(speed)<.2)speed=0;
    const turn=((keys.ArrowLeft||keys.KeyA)?1:0)-((keys.ArrowRight||keys.KeyD)?1:0);
    heading+=turn*dt*1.6*Math.max(-1,Math.min(1,speed/5));
    car.position.x-=Math.sin(heading)*speed*dt;car.position.z-=Math.cos(heading)*speed*dt;car.rotation.y=heading;
    cool-=dt;
    for(const x of npcs){traffic(x,dt,t);if(cool<=0&&x.m.position.distanceTo(car.position)<2.2){speed*=-.3;hits++;cool=1.5;}}
    $('pad').hidden=false;
  }
  for(let i=0;i<n;i++){rp[i*6+1]-=18*dt;rp[i*6+4]-=18*dt;if(rp[i*6+1]<0)drop(i,15);}
  rg.attributes.position.needsUpdate=true;rain.position.set(car.position.x,0,car.position.z);
  C.position.set(car.position.x+Math.sin(heading)*9,4.5,car.position.z+Math.cos(heading)*9);C.lookAt(car.position.x,1.5,car.position.z);
  if(ready)$('msg').textContent='',$('hud').textContent=`${name} | ${Math.round(Math.abs(speed)*3.6)} km/h | Thakkar: ${hits}`;
  himal.position.set(car.position.x,0,car.position.z);
  if(ready&&POK){const dx=goal.position.x-car.position.x,dz=goal.position.z-car.position.z,m=Math.hypot(dx,dz);
    let a=Math.atan2(-dx,-dz)-heading;a=Math.atan2(Math.sin(a),Math.cos(a));
    if(m<4){done++;newGoal();}
    $('hud').textContent+=` | Momo delivery: ${done} | ${Math.abs(a)<.4?'⬆':Math.abs(a)>2.6?'⬇':a>0?'⬅':'➡'} ${Math.round(m)} m`;}
  FX.render(C,grounds,car.position,t);requestAnimationFrame(loop);
}
requestAnimationFrame(loop);
load().catch(e=>$('msg').textContent='Naksa aayena: '+e.message+'. Menu ma gaera arko thau try garnus.');
let eve=false;$('time').onclick=()=>{eve=!eve;const c=eve?0x6b4a5a:0x9aa8a4;S.background.set(c);S.fog.color.set(c);sun.color.set(eve?0xff7a3a:0xffdfa8);$('time').blur();};
