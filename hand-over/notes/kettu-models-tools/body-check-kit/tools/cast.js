const fs=require('fs');const [,,ft,fr,fo]=process.argv;
const rd=f=>{const b=fs.readFileSync(f);return new Float64Array(b.buffer.slice(b.byteOffset,b.byteOffset+b.length))};
const T=rd(ft),R=rd(fr),n=T.length/9,m=R.length/6;
let ord=[...Array(n).keys()];const C=new Float64Array(n*3);
for(let i=0;i<n;i++)for(let k=0;k<3;k++)C[i*3+k]=(T[i*9+k]+T[i*9+3+k]+T[i*9+6+k])/3;
const nodes=[];
function build(l){const lo=[1e9,1e9,1e9],hi=[-1e9,-1e9,-1e9];for(const i of l)for(let v=0;v<3;v++)for(let k=0;k<3;k++){const x=T[i*9+v*3+k];if(x<lo[k])lo[k]=x;if(x>hi[k])hi[k]=x}
 const id=nodes.length;nodes.push({lo:lo.map(x=>x-1e-7),hi:hi.map(x=>x+1e-7),l:null,a:0,b:0});
 if(l.length<=4){nodes[id].l=l;return id}
 const clo=[1e9,1e9,1e9],chi=[-1e9,-1e9,-1e9];for(const i of l)for(let k=0;k<3;k++){clo[k]=Math.min(clo[k],C[i*3+k]);chi[k]=Math.max(chi[k],C[i*3+k])}
 let ax=0;for(let k=1;k<3;k++)if(chi[k]-clo[k]>chi[ax]-clo[ax])ax=k;
 l.sort((p,q)=>C[p*3+ax]-C[q*3+ax]);const h=l.length>>1;nodes[id].a=build(l.slice(0,h));nodes[id].b=build(l.slice(h));return id}
build(ord);
const out=new Float64Array(m*3),st=new Int32Array(256);
for(let r=0;r<m;r++){const ox=R[r*6],oy=R[r*6+1],oz=R[r*6+2],dx=R[r*6+3],dy=R[r*6+4],dz=R[r*6+5];
 const ix=1/dx,iy=1/dy,iz=1/dz;let best=Infinity,bi=-1,bf=1,sp=0;st[sp++]=0;
 while(sp){const N=nodes[st[--sp]];
  let a=(N.lo[0]-ox)*ix,b=(N.hi[0]-ox)*ix,t0=Math.min(a,b),t1=Math.max(a,b);
  a=(N.lo[1]-oy)*iy;b=(N.hi[1]-oy)*iy;t0=Math.max(t0,Math.min(a,b));t1=Math.min(t1,Math.max(a,b));
  a=(N.lo[2]-oz)*iz;b=(N.hi[2]-oz)*iz;t0=Math.max(t0,Math.min(a,b));t1=Math.min(t1,Math.max(a,b));
  if(!(t1>=Math.max(t0,0))||t0>best)continue;
  if(!N.l){st[sp++]=N.a;st[sp++]=N.b;continue}
  for(const i of N.l){const q=i*9,ax=T[q],ay=T[q+1],az=T[q+2],e1x=T[q+3]-ax,e1y=T[q+4]-ay,e1z=T[q+5]-az,e2x=T[q+6]-ax,e2y=T[q+7]-ay,e2z=T[q+8]-az;
   const px=dy*e2z-dz*e2y,py=dz*e2x-dx*e2z,pz=dx*e2y-dy*e2x,det=e1x*px+e1y*py+e1z*pz;if(Math.abs(det)<1e-13)continue;
   const tx=ox-ax,ty=oy-ay,tz=oz-az,u=(tx*px+ty*py+tz*pz)/det;if(u<-1e-9||u>1+1e-9)continue;
   const qx=ty*e1z-tz*e1y,qy=tz*e1x-tx*e1z,qz=tx*e1y-ty*e1x,v=(dx*qx+dy*qy+dz*qz)/det;if(v<-1e-9||u+v>1+1e-9)continue;
   const t=(e2x*qx+e2y*qy+e2z*qz)/det;if(t>1e-6&&t<best){best=t;bi=i;bf=det>0?1:0}}}
 out[r*3]=best;out[r*3+1]=bi;out[r*3+2]=bf}
fs.writeFileSync(fo,Buffer.from(out.buffer));
