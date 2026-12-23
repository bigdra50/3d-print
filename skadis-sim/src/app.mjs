const $=s=>document.querySelector(s),NS='http://www.w3.org/2000/svg';
const S=(n,a={},...c)=>{const e=document.createElementNS(NS,n);for(const k in a)e.setAttribute(k,a[k]);e.append(...c);return e};
const H=(n,a={},...c)=>{const e=document.createElement(n);for(const k in a)k.startsWith('on')?e.addEventListener(k.slice(2),a[k]):a[k]===true?e.setAttribute(k,''):a[k]!==false&&a[k]!=null&&e.setAttribute(k,a[k]);e.append(...c);return e};
const demo=new URLSearchParams(location.search).get('demo'),STORE='skadis-sim-v1';
const WORD={overlap:'重なり',hook_taken:'穴の取り合い',off_side:'横へのはみ出し'};
const store={get(){try{return localStorage.getItem(STORE)}catch{return null}},set(v){try{localStorage.setItem(STORE,v)}catch{}}};
let hist,sel=null,msg='';
{ const saved=demo?null:store.get(),r=saved?parse(saved):null;
  if(saved&&!r.ok)msg='前回の配置を読めなかったので、提案の配置を開きました。';
  hist=history(r?.ok?r.state:build(things,demo==='now'?now:plan)); }
const st=()=>hist.now,get=id=>st().items.find(t=>t.id===id);
function commit(n){hist=push(hist,n);msg='';if(!demo)store.set(serialize(n));draw()}
function go(h){hist=h;if(sel&&!get(sel))sel=null;msg='';if(!demo)store.set(serialize(st()));draw()}
function load(text){const r=parse(text);if(r.ok){sel=null;commit(r.state)}else{msg='読み込めませんでした。'+r.why+'。今の配置はそのままです。';draw()}}

const ART={
 spools:(w,h)=>['#e8e8e4','#3a3d40','#c8463c'].map((c,i)=>S('g',{},S('rect',{x:w*(.06+.31*i),y:h*.12,width:w*.26,height:h*.76,rx:3,fill:c}),S('rect',{x:w*(.04+.31*i),y:h*.05,width:w*.04,height:h*.9,rx:1,fill:'#cfd5d6'}),S('rect',{x:w*(.28+.31*i),y:h*.05,width:w*.04,height:h*.9,rx:1,fill:'#cfd5d6'}))),
 jumper:(w,h)=>[S('rect',{x:0,y:0,width:w,height:h*.16,rx:3,fill:'#7cc4d8'}),...['#c8463c','#e08a2e','#e6cf3c','#4f9d5b','#3f7fc0','#8a62b0','#e8e8e4','#8a5a3a'].map((c,i)=>S('path',{d:`M${w*(.08+.11*i)} ${h*.1}V${h*.9}q${w*.03} ${h*.07} ${w*.06} 0V${h*.1}`,fill:'none',stroke:c,'stroke-width':2.4}))],
 nipper:(w,h)=>[S('path',{d:`M${w*.42} ${h*.36}Q${w*.02} ${h*.6} ${w*.16} ${h*.97}`,fill:'none',stroke:'#2f7fc1','stroke-width':w*.16,'stroke-linecap':'round'}),S('path',{d:`M${w*.58} ${h*.36}Q${w*.98} ${h*.6} ${w*.84} ${h*.97}`,fill:'none',stroke:'#2f7fc1','stroke-width':w*.16,'stroke-linecap':'round'}),S('path',{d:`M${w*.5} ${h*.03}L${w*.7} ${h*.36}H${w*.3}Z`,fill:'#b9c0c4'}),S('rect',{x:w*.1,y:h*.24,width:w*.8,height:h*.12,rx:3,fill:'#7cc4d8'})],
 stripper:(w,h)=>[S('path',{d:`M${w*.42} ${h*.4}Q${w*.05} ${h*.65} ${w*.2} ${h*.97}`,fill:'none',stroke:'#3f9a55','stroke-width':w*.17,'stroke-linecap':'round'}),S('path',{d:`M${w*.58} ${h*.4}Q${w*.95} ${h*.65} ${w*.8} ${h*.97}`,fill:'none',stroke:'#3f9a55','stroke-width':w*.17,'stroke-linecap':'round'}),S('path',{d:`M${w*.36} ${h*.03}H${w*.64}L${w*.7} ${h*.4}H${w*.3}Z`,fill:'#aab2b6'}),S('rect',{x:w*.08,y:h*.28,width:w*.84,height:h*.12,rx:3,fill:'#7cc4d8'})]};
const box=(w,h)=>[S('rect',{width:w,height:h,rx:4,fill:'#7cc4d8','fill-opacity':.55})];
const drawn=t=>t.photo&&outline[t.id]?[S('g',{transform:`scale(${t.w/t.pw} ${t.h/t.ph}) translate(${-t.photo[0]} ${-t.photo[1]}) scale(.5)`},...(patchShape[t.id]?[S('polygon',{points:patchShape[t.id],fill:'#3a3d40'})]:[]),PHOTO?S('g',{'clip-path':`url(#c-${t.id})`},S('use',{href:'#photo'})):S('polygon',{points:outline[t.id],fill:'#8e979b'}))]:(ART[t.art]??box)(t.w,t.h);

const svg=$('#board');
{ const defs=S('defs');if(PHOTO)defs.append(S('image',{id:'photo',href:PHOTO,width:1520,height:1480}));
  for(const id in outline)defs.append(S('clipPath',{id:'c-'+id},S('polygon',{points:outline[id]})));
  const holes=S('g',{fill:'#eceeed','fill-opacity':.5});for(const[x,y]of HOLES)holes.append(S('rect',{x:x-2.5,y:y-7.5,width:5,height:15,rx:2.5}));
  const screws=S('g',{fill:'#a9b0b3'});for(const[x,y]of SCREWS)screws.append(S('circle',{cx:x,cy:y,r:6}));
  svg.append(defs,S('rect',{width:760,height:560,rx:10,fill:'#1f2225'}),holes,screws,S('g',{id:'items'}),S('g',{id:'marks','pointer-events':'none'})); }

function itemNode(t){
  const r=rect(st(),t),up=t.y-r.y,g=S('g',{class:'item',transform:`translate(${t.x} ${t.y})`,'data-id':t.id,tabindex:0,role:'button','aria-label':t.name});
  if(up)g.append(S('rect',{x:4,y:-up,width:t.w-8,height:up,rx:3,fill:'#eceeed','fill-opacity':.28}));
  g.append(...drawn(t),S('rect',{class:'frame',width:t.w,height:t.h,rx:4,fill:'transparent',stroke:t.isNew?'#7cc4d8':'none','stroke-width':2}));
  const isSel=t.id===sel;
  if(isSel)g.append(S('rect',{x:-3,y:-3,width:t.w+6,height:t.h+6,rx:6,fill:'none',stroke:'#f2c230','stroke-width':4,'pointer-events':'none'}));
  if(t.isNew||isSel||!PHOTO){const tx=S('text',{class:'name',x:t.w/2,y:Math.min(t.h-6,540-t.y),'text-anchor':'middle'},t.name);g.append(tx)}
  return g;
}
const pt=e=>{const p=svg.createSVGPoint();p.x=e.clientX;p.y=e.clientY;return p.matrixTransform(svg.getScreenCTM().inverse())};
let drag=null;
svg.addEventListener('pointerdown',e=>{
  const g=e.target.closest('.item');if(e.button)return;
  if(!g){if(sel){sel=null;draw()}return}
  const t=get(g.dataset.id),p=pt(e);drag={id:t.id,dx:p.x-t.x,dy:p.y-t.y,moved:false,sx:e.clientX,sy:e.clientY,pid:e.pointerId};
  sel=t.id;// ここで描き直すと触れた要素が消え、touchstart が届かずスクロールになる
  svg.setPointerCapture(e.pointerId);e.preventDefault();
});
// touch-action だけでは、物の上の縦ドラッグがスクロールになる
svg.addEventListener('touchstart',e=>{if(e.target.closest('.item'))e.preventDefault()},{passive:false});
svg.addEventListener('pointermove',e=>{
  if(!drag||e.pointerId!==drag.pid)return;if(!drag.moved&&Math.hypot(e.clientX-drag.sx,e.clientY-drag.sy)<4)return;
  drag.moved=true;const t=get(drag.id),p=pt(e),x=p.x-drag.dx,y=p.y-drag.dy;drag.p=snap(t,x,y);
  drag.out=p.x<-20||p.x>780||p.y<-30||p.y>760;
  const g=svg.querySelector(`[data-id="${t.id}"]`);g.setAttribute('transform',`translate(${x} ${y})`);g.style.opacity=.75;
  const m=$('#marks');m.replaceChildren();if(drag.out)return;
  m.append(S('rect',{x:drag.p.x,y:drag.p.y,width:t.w,height:t.h,rx:4,fill:'none',stroke:'#f2c230','stroke-width':3,'stroke-dasharray':'8 5'}));
  for(const[hx,hy]of hooks(t,drag.p))m.append(S('rect',{x:hx-4,y:hy-9,width:8,height:18,rx:4,fill:'#f2c230'}));
});
const drop=e=>{if(!drag||e.pointerId!==drag.pid)return;const d=drag;drag=null;
  if(e.type==='pointercancel'||!d.moved)return draw();
  const t=get(d.id);if(d.out)return commit(setPlace(st(),d.id,'off'));
  if(t.x===d.p.x&&t.y===d.p.y)return draw();commit(patch(st(),d.id,d.p))};
svg.addEventListener('pointerup',drop);svg.addEventListener('pointercancel',drop);
svg.addEventListener('focusin',e=>{const g=e.target.closest('.item');if(g&&!drag&&g.dataset.id!==sel){sel=g.dataset.id;draw();svg.querySelector(`[data-id="${sel}"]`)?.focus()}});
const STEP={ArrowLeft:[-40,0],ArrowRight:[40,0],ArrowUp:[-20,-20],ArrowDown:[20,20]};
addEventListener('keydown',e=>{
  const field=/INPUT|SELECT/.test(e.target.tagName);
  if((e.metaKey||e.ctrlKey)&&e.key.toLowerCase()==='z'&&!field){e.preventDefault();return go(e.shiftKey?redo(hist):undo(hist))}
  const g=e.target.closest?.('.item');if(!g)return;const t=get(g.dataset.id);
  if(STEP[e.key]){e.preventDefault();const[dx,dy]=STEP[e.key],p=snap(t,t.x+dx,t.y+dy);commit(patch(st(),t.id,p));svg.querySelector(`[data-id="${t.id}"]`)?.focus()}
  else if(e.key==='Delete'||e.key==='Backspace'){e.preventDefault();commit(setPlace(st(),t.id,'off'))}
});
function hang(id){const t=get(id),p=freeSpot(st(),t);sel=id;commit(patch(st(),id,{...(p??snap(t,(BOARD.w-t.w)/2,(BOARD.h-t.h)/2)),place:'wall'}));
  if(!p){msg='空いている場所が無いので、中央に置きました。まわりの物を動かしてください。';draw()}}
function smallRow(t){
  const s=H('select',{'aria-label':t.name+'の置き場所',onchange:e=>commit(setPlace(st(),t.id,e.target.value))},H('option',{value:'desk'},'机'),H('option',{value:'drawer'},'引き出し'),
    ...st().items.filter(q=>q.place==='wall').map(q=>H('option',{value:'in:'+q.id},q.name)));
  s.value=t.place;return H('li',{},H('span',{},t.name),s);
}
function draw(){
  const s=st(),ps=problems(s),wall=s.items.filter(t=>t.place==='wall');
  const order=[...wall].sort((a,b)=>(a.id===sel)-(b.id===sel));
  $('#items').replaceChildren(...order.map(itemNode));
  const m=$('#marks');m.replaceChildren();
  for(const p of ps){if(p.at)m.append(S('rect',{x:p.at.x,y:p.at.y,width:p.at.w,height:p.at.h,fill:'#d92d20','fill-opacity':.75}));
    else{const t=get(p.a);m.append(S('rect',{x:t.x,y:t.y,width:t.w,height:t.h,rx:4,fill:'none',stroke:'#d92d20','stroke-width':4}))}}
  $('#msg').textContent=msg;
  $('#undo').disabled=!hist.past.length;$('#redo').disabled=!hist.next.length;
  $('#issues').replaceChildren(...(ps.length?[H('h2',{},`直す所 ${ps.length}件`),H('ul',{},...ps.map((p,i)=>H('li',{'data-ui-issue':'i'+i,'data-ui-issue-role':'detail'},
    H('button',{class:'issue',onclick:()=>{sel=p.b??p.a;draw()}},H('span',{'data-ui-label':true},WORD[p.kind]),H('br'),get(p.a).name+(p.b?' と '+get(p.b).name:'')))))]
    :[H('h2',{},'直す所はありません'),H('p',{class:'muted'},wall.length?'新しく重なる所はありません。':'壁には何も掛かっていません。')]));
  const t=sel&&get(sel),box=$('#picked');box.hidden=!t;
  if(t){const size=(k,v)=>H('input',{type:'number',min:k==='w'?20:10,max:k==='w'?400:500,value:Math.round(v),'aria-label':k==='w'?'幅':'高さ',onchange:e=>{
      const n=Number(e.target.value);if(!e.target.value||n<Number(e.target.min)||n>Number(e.target.max)){msg=`${k==='w'?'幅':'高さ'}は ${e.target.min}〜${e.target.max} mm で入れてください。`;return draw()}
      commit(resize(st(),t.id,k==='w'?n:t.w,k==='h'?n:t.h))}});
    box.replaceChildren(H('h2',{},t.name,...(t.isNew?[' ',H('small',{class:'muted','data-ui-label':true},'新規')]:[])),
      H('div',{class:'dims'},'幅',size('w',t.w),'高さ',size('h',t.h),'mm'),
      H('p',{class:'muted'},t.photo?'写真からの目測です。':'仮の寸法です。測った値に直してください。'),
      ...(inside(s,t.id).length?[H('p',{class:'muted'},'入れる物: '+inside(s,t.id).map(q=>q.name).join('、'))]:[]),
      H('div',{class:'dims'},t.place==='wall'?H('button',{onclick:()=>commit(setPlace(st(),t.id,'off'))},'壁から外す'):H('button',{onclick:()=>hang(t.id)},'壁に掛ける'),
        t.isNew?H('button',{onclick:()=>{const id=t.id;sel=null;commit(remove(st(),id))}},'一覧から消す'):''));}
  const list=(id,title,rows)=>$(id).replaceChildren(H('h2',{},title),rows.length?H('ul',{},...rows):H('p',{class:'muted'},'なし'));
  const small=s.items.filter(q=>q.kind==='small');
  list('#desk','机',small.filter(q=>q.place==='desk').map(smallRow));
  list('#drawer','引き出し',small.filter(q=>q.place==='drawer').map(smallRow));
  list('#held','壁のホルダーに入れる物',small.filter(q=>q.place.startsWith('in:')).map(smallRow));
  list('#off','壁から外した物',s.items.filter(q=>q.place==='off').map(q=>H('li',{},H('span',{},q.name),H('button',{onclick:()=>hang(q.id)},'壁に掛ける'))));
}
$('#now').onclick=()=>{sel=null;commit(build(things,now))};
$('#plan').onclick=()=>{sel=null;commit(build(things,plan))};
$('#undo').onclick=()=>go(undo(hist));$('#redo').onclick=()=>go(redo(hist));
$('#save').onclick=()=>{const u=URL.createObjectURL(new Blob([serialize(st())],{type:'application/json'}));H('a',{href:u,download:'skadis-layout.json'}).click();setTimeout(()=>URL.revokeObjectURL(u),1e3)};
$('#open').onclick=()=>$('#file').click();
$('#file').onchange=async e=>{const f=e.target.files[0];e.target.value='';if(f)load(await f.text())};
$('#add').onsubmit=e=>{e.preventDefault();const f=new FormData(e.target),name=f.get('name').trim(),w=Number(f.get('w')),h=Number(f.get('h'));if(!name)return;
  const id='u'+Date.now().toString(36);hist=push(hist,{...st(),items:[...st().items,{id,kind:'mount',name,w,h,hy:Math.min(20,h),isNew:true,place:'off',x:0,y:0}]});e.target.reset();hang(id)};
if(demo==='selected'){sel='nipper';hist=push(hist,patch(st(),'nipper',snap(get('nipper'),get('cells').x,get('cells').y)))}
if(demo==='empty')hist=history({...st(),items:st().items.map(t=>({...t,place:t.kind==='mount'?'off':'drawer'}))});
draw();if(demo==='loaderror')load('{}');
