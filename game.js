'use strict';
// ~ = Terai, * = Himal, baki Pahad
const NP={
Koshi:'Bhojpur,Dhankuta,Ilam,Jhapa~,Khotang,Morang~,Okhaldhunga,Panchthar,Sankhuwasabha*,Solukhumbu*,Sunsari~,Taplejung*,Terhathum,Udayapur',
Madhesh:'Bara~,Dhanusha~,Mahottari~,Parsa~,Rautahat~,Saptari~,Sarlahi~,Siraha~',
Bagmati:'Bhaktapur,Chitwan~,Dhading,Dolakha*,Kathmandu,Kavrepalanchok,Lalitpur,Makwanpur,Nuwakot,Ramechhap,Rasuwa*,Sindhuli,Sindhupalchok*',
Gandaki:'Baglung,Gorkha,Kaski,Lamjung,Manang*,Mustang*,Myagdi,Nawalpur~,Parbat,Syangja,Tanahun',
Lumbini:'Arghakhanchi,Banke~,Bardiya~,Dang,Gulmi,Kapilvastu~,Parasi~,Palpa,Pyuthan,Rolpa,Rukum East,Rupandehi~',
Karnali:'Dailekh,Dolpa*,Humla*,Jajarkot,Jumla*,Kalikot,Mugu*,Rukum West,Salyan,Surkhet',
Sudurpashchim:'Achham,Baitadi,Bajhang*,Bajura,Dadeldhura,Darchula*,Doti,Kailali~,Kanchanpur~'};
const $=id=>document.getElementById(id);
for(const [p,list] of Object.entries(NP)){
  const g=document.createElement('optgroup');g.label=p;
  for(const d of list.split(',')){const o=new Option(d.replace(/[~*]/,''),d);g.append(o);}
  $('district').append(g);
}
const R=new THREE.WebGLRenderer({antialias:true});
R.setPixelRatio(Math.min(devicePixelRatio,1.5));document.body.prepend(R.domElement);
const S=new THREE.Scene(),C=new THREE.PerspectiveCamera(65,1,.1,200);
function size(){R.setSize(innerWidth,innerHeight);C.aspect=innerWidth/innerHeight;C.updateProjectionMatrix();}
addEventListener('resize',size);size();
S.add(new THREE.HemisphereLight(0xdfeee0,0x2a1d10,.9));
const sun=new THREE.DirectionalLight(0xffdfa0,.8);sun.position.set(2,6,-8);S.add(sun);
const FX=makeFX(R,S);
const mat=c=>new THREE.MeshStandardMaterial({color:c,roughness:.8,flatShading:true});
const ground=mat(0x35552b),leaf=mat(0x2f6b2f);
function mesh(geo,m,x,y,z,parent=S){const o=new THREE.Mesh(geo,m);o.position.set(x,y,z);parent.add(o);return o;}
const g1=mesh(new THREE.PlaneGeometry(200,400),ground,0,0,-150);g1.rotation.x=-Math.PI/2;ground.map=ground.bumpMap=FX.tex('#ccc',1500,60);
const g2=mesh(new THREE.PlaneGeometry(8,400),FX.pbr(0x6a452b,30),0,.02,-150),g3=mesh(g2.geometry,FX.wet,0,.04,-150);g2.rotation.x=g3.rotation.x=-Math.PI/2;
const trunk=new THREE.CylinderGeometry(.2,.3,3,6),crown=new THREE.IcosahedronGeometry(1.5),rock=new THREE.DodecahedronGeometry(.5);
const scenery=[];
for(let i=0;i<160;i++){
  const t=new THREE.Group(),side=i%2?1:-1;
  if(i%5){mesh(trunk,mat(0x4a3222),0,1.5,0,t);mesh(crown,leaf,0,3.6,0,t);mesh(crown,leaf,.6,4.8,0,t).scale.setScalar(.7);}
  else mesh(rock,mat(0x6b6f68),0,.3,0,t);
  t.position.set(side*(5.5+Math.random()*16),0,-Math.random()*140);S.add(t);scenery.push(t);
}
// jeep
const car=new THREE.Group();S.add(car);
const paint=mat(0xd9601f),dark=mat(0x151515);
mesh(new THREE.BoxGeometry(2,.8,3.2),paint,0,.9,0,car);
mesh(new THREE.BoxGeometry(1.85,.8,1.9),paint,0,1.7,.4,car);
mesh(new THREE.BoxGeometry(1.6,.5,.05),dark,0,1.75,1.38,car);
mesh(new THREE.BoxGeometry(1.7,.25,1.6),dark,0,2.25,.4,car);
mesh(new THREE.TorusGeometry(.35,.18,8,16),dark,0,1.1,1.75,car);
for(const x of[-1,1])for(const z of[-1.1,1.1])mesh(new THREE.CylinderGeometry(.45,.45,.4,14),dark,x,.45,z,car).rotation.z=Math.PI/2;
// glow (bloom jasto)
const cv=document.createElement('canvas');cv.width=cv.height=64;const c=cv.getContext('2d');
const gr=c.createRadialGradient(32,32,2,32,32,32);gr.addColorStop(0,'#fff');gr.addColorStop(1,'rgba(255,255,255,0)');c.fillStyle=gr;c.fillRect(0,0,64,64);
const tex=new THREE.CanvasTexture(cv);
function glow(color,x,y,z,s){const g=new THREE.Sprite(new THREE.SpriteMaterial({map:tex,color,blending:THREE.AdditiveBlending,depthWrite:false}));g.position.set(x,y,z);g.scale.setScalar(s);car.add(g);}
glow(0xff2a10,-.85,1,1.65,.9);glow(0xff2a10,.85,1,1.65,.9);glow(0xffe0a0,-.7,2.3,-.6,1.4);glow(0xffe0a0,.7,2.3,-.6,1.4);glow(0xffe8b0,0,1.2,-7,6);
// rain
const drops=new Float32Array(1500*6);
function drop(i,y){const x=Math.random()*30-15,z=6-Math.random()*35;drops.set([x,y,z,x,y-.5,z],i*6);}
for(let i=0;i<1500;i++)drop(i,Math.random()*14);
const rg=new THREE.BufferGeometry();rg.setAttribute('position',new THREE.BufferAttribute(drops,3));
const rain=new THREE.LineSegments(rg,new THREE.LineBasicMaterial({color:0xbfd4e0,transparent:true,opacity:.35}));S.add(rain);

const keys={};let on=false,speed=0,dist=0,name='',last=0,trips=0;
try{trips=Number(localStorage.getItem('trips'))||0;}catch(e){}
addEventListener('keydown',e=>keys[e.code]=true);addEventListener('keyup',e=>keys[e.code]=false);
for(const b of $('pad').children){
  const set=v=>()=>keys[b.dataset.k]=v;
  b.onpointerdown=set(true);b.onpointerup=b.onpointercancel=b.onpointerleave=set(false);
}
function theme(){
  const v=$('district').value,snow=v.endsWith('*'),terai=v.endsWith('~');
  const sky=snow?0xc5d3dd:terai?0xb9b98a:0x8fa58c;
  S.background=new THREE.Color(sky);S.fog=new THREE.Fog(sky,8,snow?55:70);
  ground.color.set(snow?0xdfe6e8:terai?0x56702c:0x35552b);
  leaf.color.set(snow?0x3d5c52:terai?0x4f8a2c:0x2f6b2f);
  name=$('place').value.trim()||$('district').selectedOptions[0].text;
}
$('district').onchange=theme;theme();
$('go').onclick=()=>{theme();on=true;dist=0;$('menu').hidden=true;$('place').blur();};
$('real').onclick=()=>{theme();location.href='city.html?q='+encodeURIComponent(($('place').value.trim()?$('place').value.trim()+', ':'')+$('district').selectedOptions[0].text+', Nepal');};
for(const c of 'Pokhara,Biratnagar,Dharan,Itahari,Birgunj,Janakpur,Bharatpur,Hetauda,Butwal,Bhairahawa,Nepalgunj,Birendranagar,Dhangadhi,Bhadrapur,Lalitpur,Bhaktapur,Kathmandu'.split(','))$('major').append(new Option(c));
$('ride').onclick=()=>{const c=$('major').value;location.href=c==='Pokhara'?'city.html?pokhara':'city.html?bike&q='+encodeURIComponent(c+', Nepal');};
$('back').onclick=()=>{on=false;speed=0;$('menu').hidden=false;};
function loop(t){
  const dt=Math.min((t-last)/1000,.05);last=t;
  const up=keys.ArrowUp||keys.KeyW,down=keys.ArrowDown||keys.KeyS;
  if(on){
    speed=Math.max(0,Math.min(30,speed+(up?10:down?-25:-4)*dt));
    const turn=((keys.ArrowRight||keys.KeyD)?1:0)-((keys.ArrowLeft||keys.KeyA)?1:0);
    car.position.x=Math.max(-5,Math.min(5,car.position.x+turn*6*dt));car.rotation.y=-turn*.12;
    if(Math.abs(car.position.x)>3.3)speed=Math.min(speed,8);
    dist+=speed*dt;
    if(dist>=1000){dist=0;trips++;try{localStorage.setItem('trips',trips);}catch(e){}}
  }
  for(const o of scenery){o.position.z+=speed*dt;if(o.position.z>12)o.position.z-=150;}
  for(let i=0;i<1500;i++){drops[i*6+1]-=18*dt;drops[i*6+4]-=18*dt;if(drops[i*6+1]<0)drop(i,14);}
  rg.attributes.position.needsUpdate=true;
  car.position.y=Math.sin(t/60)*speed*.001;
  C.position.set(car.position.x*.6,4,8);C.lookAt(car.position.x*.6,1.2,-4);
  $('hud').textContent=`${name} | ${Math.round(speed*3.6)} km/h | ${Math.round(dist)}/1000 m | Trip: ${trips}`;
  FX.render(C,[g1,g2,g3],car.position,t);requestAnimationFrame(loop);
}
requestAnimationFrame(loop);
if('serviceWorker' in navigator)navigator.serviceWorker.register('sw.js');
