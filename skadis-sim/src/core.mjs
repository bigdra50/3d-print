// 単位は mm。原点はボードの左上で、y は下向き。
export const BOARD={w:760,h:560};
// 壁の写真を正面向きに直して合わせた並び。奇数段が18個、偶数段が19個
export const HOLES=[];
for(let j=0;j<27;j++)for(let x=j%2?20:40;x<760;x+=40)if(x<=(j%2?740:720))HOLES.push([x,20+20*j]);
const KEY=new Set(HOLES.map(h=>h.join()));
export const isHole=(x,y)=>KEY.has(Math.round(x)+','+Math.round(y));
// 写真でねじが入っている4か所
export const SCREWS=[[60,40],[740,40],[40,500],[720,500]];
const MIN=2;
export const hooksOf=w=>Math.min(5,Math.max(1,Math.floor((w-12)/40)+1));
export const hooks=(t,p=t)=>{const n=t.nh??hooksOf(t.w);return Array.from({length:n},(_,k)=>[p.x+(t.hx??t.w/2)+40*(k-(n-1)/2),p.y+t.hy])};
export function snap(t,x,y){
  const off=hooks(t,{x:0,y:0});let best=null,bd=Infinity;
  for(const[hx,hy]of HOLES){const p={x:hx-off[0][0],y:hy-off[0][1]};
    const d=(p.x-x)**2+(p.y-y)**2;
    if(d<bd&&off.every(o=>isHole(p.x+o[0],p.y+o[1]))){bd=d;best=p}}
  return best;
}
export const intersect=(a,b)=>{const x=Math.max(a.x,b.x),y=Math.max(a.y,b.y),w=Math.min(a.x+a.w,b.x+b.w)-x,h=Math.min(a.y+a.h,b.y+b.h)-y;
  return w>MIN&&h>MIN?{x,y,w,h}:null};
export const inside=(st,id)=>st.items.filter(t=>t.place==='in:'+id);
// 中の物がホルダーより上へ出る分も、場所を取る
export const rect=(st,t)=>{const up=Math.max(t.up??0,...inside(st,t.id).map(q=>q.rise));return{x:t.x,y:t.y-up,w:t.w,h:t.h+up}};
// 今その位置に掛かっている物どうしは、奥行きをずらして実際に収まっている
export const asPhoto=t=>{if(!t.photo)return false;const q=snap(t,...t.photo);return Math.hypot(q.x-t.x,q.y-t.y)<1};
const base=t=>({x:t.x,y:t.y-(t.up??0),w:t.w,h:t.h+(t.up??0)});
export function problems(st){
  const out=[],wall=st.items.filter(t=>t.place==='wall'),used=new Map(SCREWS.map(s=>[s.join(),null]));
  wall.forEach((a,i)=>{const ra=rect(st,a);
    if(!asPhoto(a)&&(ra.x<-MIN||ra.x+ra.w>BOARD.w+MIN))out.push({kind:'off_side',a:a.id});
    for(const b of wall.slice(i+1)){if(asPhoto(a)&&asPhoto(b)&&intersect(base(a),base(b)))continue;const at=intersect(ra,rect(st,b));if(at)out.push({kind:'overlap',a:a.id,b:b.id,at})}
    for(const h of hooks(a)){const k=h.map(Math.round).join();if(used.has(k)){const b=used.get(k);
      if(asPhoto(a)&&(b===null||asPhoto(st.items.find(t=>t.id===b))))continue;
      if(!out.some(o=>o.a===(b??a.id)&&(b===null?o.kind==='hook_taken':o.b===a.id)))out.push(b===null?{kind:'hook_taken',a:a.id}:{kind:'hook_taken',a:b,b:a.id})}
      else used.set(k,a.id)}});
  return out;
}
export const patch=(st,id,ch)=>({...st,items:st.items.map(t=>t.id===id?{...t,...ch}:t)});
export function setPlace(st,id,place){
  const n=patch(st,id,{place});
  return place==='off'?{...n,items:n.items.map(t=>t.place==='in:'+id?{...t,place:'drawer'}:t)}:n;
}
export const remove=(st,id)=>{const n=setPlace(st,id,'off');return{...n,items:n.items.filter(t=>t.id!==id)}};
export const history=now=>({past:[],now,next:[]});
export const push=(h,now)=>({past:[...h.past,h.now].slice(-200),now,next:[]});
export const undo=h=>h.past.length?{past:h.past.slice(0,-1),now:h.past.at(-1),next:[h.now,...h.next]}:h;
export const redo=h=>h.next.length?{past:[...h.past,h.now],now:h.next[0],next:h.next.slice(1)}:h;
// 写真の物は、近い穴にフックがあるとみなし、写真の位置のまま掛かるようにする
export function fit(t){
  if(!t.photo)return t;const[x,y]=t.photo,q=snap(t,x,y);
  return{...t,hx:t.w/2+q.x-x,hy:t.hy+q.y-y};
}
export function resize(st,id,w,h){
  const t=st.items.find(q=>q.id===id),n={...t,w,h,hy:Math.min(t.hy,h)};
  if(t.hx!==undefined)n.hx=t.hx*w/t.w;
  return patch(st,id,t.place==='wall'?{...n,...snap(n,t.x,t.y)}:n);
}
// 直す所が増えない場所のうち、左上に近いもの。無ければ null
export function freeSpot(st,t){
  const base=problems(setPlace(st,t.id,'off')).length;
  for(let y=0;y<=BOARD.h-t.h;y+=20)for(let x=0;x<=BOARD.w-t.w;x+=20){
    const p=snap(t,x,y);if(p.x<0||p.y<0||p.x+t.w>BOARD.w||p.y+t.h>BOARD.h)continue;
    if(problems(patch(st,t.id,{...p,place:'wall'})).length<=base)return p}
  return null;
}
export function build(things,places){
  return{items:things.map(fit).map(t=>{const p=places[t.id];
    if(Array.isArray(p)){const q=snap(t,...p);return{...t,place:'wall',x:q.x,y:q.y}}
    return{...t,place:p??(t.kind==='mount'?'off':'drawer'),x:0,y:0}})};
}
export const serialize=st=>JSON.stringify({app:'skadis-sim',v:1,items:st.items});
const num=(v,a,b)=>typeof v==='number'&&Number.isFinite(v)&&v>=a&&v<=b;
export function parse(text){
  const no=why=>({ok:false,why});let d;
  try{d=JSON.parse(text)}catch{return no('ファイルの中身を読めません')}
  if(!d||d.app!=='skadis-sim'||d.v!==1||!Array.isArray(d.items))return no('このシミュレーターの保存ファイルではありません');
  const ids=new Set();
  for(const t of d.items){
    if(!t||typeof t.id!=='string'||!/^[\w-]{1,40}$/.test(t.id)||typeof t.name!=='string'||t.name.length>60||ids.has(t.id))return no('物の名前か番号が正しくありません');
    ids.add(t.id);
    if(t.kind!=='mount'&&t.kind!=='small')return no('物の種類が正しくありません');
    if(t.kind==='mount'&&!(num(t.w,20,400)&&num(t.h,10,500)&&num(t.hy,0,500)&&(t.up===undefined||num(t.up,0,400))&&(t.nh===undefined||num(t.nh,1,5)&&Number.isInteger(t.nh))&&(t.hx===undefined||num(t.hx,0,400))&&num(t.x,-1000,1000)&&num(t.y,-1000,1000)))return no(t.name+'の寸法が正しくありません');
    if(t.kind==='small'&&!num(t.rise,0,400))return no(t.name+'の寸法が正しくありません');
    if(t.photo&&!(num(t.pw,1,1000)&&num(t.ph,1,1000)&&Array.isArray(t.photo)&&t.photo.length===2&&t.photo.every(v=>num(v,-1000,1000))))return no(t.name+'の写真の位置が正しくありません');
  }
  for(const t of d.items){
    const ok=t.kind==='mount'?t.place==='wall'||t.place==='off':t.place==='desk'||t.place==='drawer'||d.items.some(h=>h.kind==='mount'&&h.place==='wall'&&t.place==='in:'+h.id);
    if(!ok)return no(t.name+'の置き場所が見つかりません');
    if(t.place==='wall'&&!hooks(t).every(h=>isHole(...h)))return no(t.name+'のフックが穴に合っていません');
  }
  return{ok:true,state:{items:d.items}};
}
