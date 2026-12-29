'use strict';
function makeFX(R,S){
const T=THREE,buf=new T.Vector2();
const rt=()=>new T.WebGLRenderTarget(2,2);
const main=rt(),mir=rt(),small=rt();
const cam=new T.OrthographicCamera(-1,1,1,-1,0,1),q=new T.Scene(),quad=new T.Mesh(new T.PlaneGeometry(2,2));q.add(quad);
const vs='varying vec2 v;void main(){v=uv;gl_Position=vec4(position.xy,0.,1.);}';
const sm=(f,u)=>new T.ShaderMaterial({uniforms:u,vertexShader:vs,fragmentShader:'varying vec2 v;'+f,depthTest:false});
const bright=sm('uniform sampler2D a;void main(){vec3 c=texture2D(a,v).rgb;gl_FragColor=vec4(c*smoothstep(.65,1.,max(c.r,max(c.g,c.b))),1.);}',{a:{value:main.texture}});
// bloom + color grading
const final=sm(`uniform sampler2D a,b;uniform vec2 px;void main(){vec3 c=texture2D(a,v).rgb,g=vec3(0.);
for(int i=0;i<24;i++){float n=float(i),r=3.+n;g+=texture2D(b,v+vec2(cos(n*2.4),sin(n*2.4))*r*px).rgb;}
c+=g/11.;float l=dot(c,vec3(.3,.6,.1));c=mix(vec3(l),c,1.15);c*=mix(vec3(.9,1.,1.08),vec3(1.1,1.02,.9),l);
c=(c-.5)*1.08+.5;c*=1.-.6*dot(v-.5,v-.5);gl_FragColor=vec4(c,1.);}`,{a:{value:main.texture},b:{value:small.texture},px:{value:new T.Vector2()}});
// planar reflection (paani jameko khalto)
const wet=new T.ShaderMaterial({transparent:true,depthWrite:false,polygonOffset:true,polygonOffsetFactor:-2,
uniforms:{m:{value:mir.texture},res:{value:buf},t:{value:0}},
vertexShader:'varying vec3 w;void main(){vec4 p=modelMatrix*vec4(position,1.);w=p.xyz;gl_Position=projectionMatrix*viewMatrix*p;}',
fragmentShader:`uniform sampler2D m;uniform vec2 res;uniform float t;varying vec3 w;void main(){
vec2 u=gl_FragCoord.xy/res;u.x+=sin(w.z*9.+t*7.)*.002;
float k=smoothstep(.2,1.3,sin(w.x*.9)*sin(w.z*.37)+sin(w.x*.23+w.z*.71));
gl_FragColor=vec4(texture2D(m,u).rgb*.85,.12+.6*k);}`});
function tex(base,n,rep){const c=document.createElement('canvas');c.width=c.height=128;const x=c.getContext('2d');
x.fillStyle=base;x.fillRect(0,0,128,128);
for(let i=0;i<n;i++){x.fillStyle=Math.random()<.5?'rgba(0,0,0,.25)':'rgba(255,255,255,.18)';const s=1+Math.random()*4;x.fillRect(Math.random()*128,Math.random()*128,s,s);}
const t=new T.CanvasTexture(c);t.wrapS=t.wrapT=T.RepeatWrapping;t.repeat.set(rep,rep);return t;}
function pbr(color,rep){const t=tex('#bbb',1400,rep);return new T.MeshStandardMaterial({color,map:t,bumpMap:t,bumpScale:.08,roughnessMap:t,metalness:.05});}
// volumetric fog (narm kuhiro ko tah)
const c=document.createElement('canvas');c.width=c.height=64;const x=c.getContext('2d'),gr=x.createRadialGradient(32,32,0,32,32,32);
gr.addColorStop(0,'rgba(255,255,255,1)');gr.addColorStop(1,'rgba(255,255,255,0)');x.fillStyle=gr;x.fillRect(0,0,64,64);
const mt=new T.SpriteMaterial({map:new T.CanvasTexture(c),color:0xd8e0d0,opacity:.07,transparent:true,depthWrite:false});
const mist=[];for(let i=0;i<50;i++){const s=new T.Sprite(mt);s.scale.set(14,5,1);s.userData=[Math.random()*60-30,1+Math.random()*2,Math.random()*60-30];S.add(s);mist.push(s);}
function render(C,ground,at,time){
  R.getDrawingBufferSize(buf);
  if(main.width!==buf.x||main.height!==buf.y){main.setSize(buf.x,buf.y);mir.setSize(buf.x>>1,buf.y>>1);small.setSize(buf.x>>2,buf.y>>2);final.uniforms.px.value.set(1/buf.x*2,1/buf.y*2);}
  mist.forEach((s,i)=>s.position.set(at.x+s.userData[0]+Math.sin(time/4000+i)*3,s.userData[1],at.z+s.userData[2]));
  wet.uniforms.t.value=time/1000;
  ground.forEach(o=>o.visible=false);S.scale.y=-1;R.setRenderTarget(mir);R.render(S,C);
  S.scale.y=1;ground.forEach(o=>o.visible=true);R.setRenderTarget(main);R.render(S,C);
  quad.material=bright;R.setRenderTarget(small);R.render(q,cam);
  quad.material=final;R.setRenderTarget(null);R.render(q,cam);
}
return{render,wet,pbr,tex};
}
