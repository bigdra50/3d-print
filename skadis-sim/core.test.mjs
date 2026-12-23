import test from 'node:test';import assert from 'node:assert/strict';
import * as C from './src/core.mjs';import {things,now,plan} from './src/data.mjs';
let s=7;const R=()=>(s=(s*1103515245+12345)%2147483648)/2147483648,ri=(a,b)=>a+Math.floor(R()*(b-a+1));
const many=f=>{for(let i=0;i<400;i++)f()};
const mount=()=>{const h=ri(20,300);return{id:'m'+ri(0,1e9),kind:'mount',name:'x',w:ri(20,300),h,hy:ri(5,h)}};
test('穴は27段で、19個と18個が交互',()=>{const n={};for(const[x,y]of C.HOLES)n[y]=(n[y]||0)+1;
 assert.equal(Object.keys(n).length,27);assert.equal(n[20],18);assert.equal(n[40],19);assert.equal(C.HOLES.length,14*18+13*19)});
test('スナップ後のフックは全部、実在する穴に入る',()=>many(()=>{const t=mount(),p=C.snap(t,ri(-200,900),ri(-200,800));
 assert.ok(p);for(const[x,y]of C.hooks(t,p))assert.ok(C.isHole(x,y))}));
test('スナップは冪等',()=>many(()=>{const t=mount(),p=C.snap(t,ri(-200,900),ri(-200,800));assert.deepEqual(C.snap(t,p.x,p.y),p)}));
test('スナップは一番近い候補を選ぶ',()=>many(()=>{const t=mount(),x=ri(0,700),y=ri(0,500),p=C.snap(t,x,y),d=q=>(q.x-x)**2+(q.y-y)**2;
 for(const dx of[-40,-20,0,20,40])for(const dy of[-40,-20,0,20,40]){const q={x:p.x+dx,y:p.y+dy};if(C.hooks(t,q).every(h=>C.isHole(...h)))assert.ok(d(p)<=d(q)+1e-9)}}));
test('重なりは対称で、2mm以下は数えない',()=>{many(()=>{const a={x:ri(0,300),y:ri(0,300),w:ri(5,200),h:ri(5,200)},b={x:ri(0,300),y:ri(0,300),w:ri(5,200),h:ri(5,200)};
 assert.deepEqual(C.intersect(a,b),C.intersect(b,a))});
 const a={x:0,y:0,w:100,h:100};assert.equal(C.intersect(a,{x:98,y:0,w:9,h:9}),null);assert.ok(C.intersect(a,{x:97,y:0,w:9,h:9}))});
test('元に戻すとやり直すで配置が戻る',()=>many(()=>{let h=C.history({v:0});const n=ri(1,20);for(let i=1;i<=n;i++)h=C.push(h,{v:i});
 const k=ri(0,n);let g=h;for(let i=0;i<k;i++)g=C.undo(g);assert.equal(g.now.v,n-k);for(let i=0;i<k;i++)g=C.redo(g);assert.deepEqual(g,h)}));
test('保存して読むと同じ配置になる',()=>{for(const p of[now,plan]){const st=C.build(things,p),r=C.parse(C.serialize(st));assert.ok(r.ok);assert.deepEqual(r.state,st)}});
test('壊れたデータは理由を返し、例外にしない',()=>{const good=JSON.parse(C.serialize(C.build(things,plan)));
 const bad=['','{','null','[]','{}',JSON.stringify({...good,v:9}),JSON.stringify({...good,items:[{id:1}]}),
 JSON.stringify({...good,items:[good.items[0],good.items[0]]}),JSON.stringify({...good,items:good.items.map((t,i)=>i?t:{...t,w:-5})}),
 JSON.stringify({...good,items:good.items.map(t=>t.kind==='small'?{...t,place:'in:none'}:t)}),
 JSON.stringify({...good,items:good.items.map(t=>t.place==='wall'?{...t,x:t.x+7}:t)})];
 for(const b of bad)assert.equal(C.parse(b).ok,false,b.slice(0,50))});
test('ホルダーを外すと、中の物は引き出しへ移る',()=>{const st=C.build(things,plan),h=st.items.find(t=>st.items.some(q=>q.place==='in:'+t.id));
 const n=C.setPlace(st,h.id,'off');assert.ok(n.items.every(t=>t.place!=='in:'+h.id));assert.equal(n.items.length,st.items.length);assert.ok(C.parse(C.serialize(n)).ok)});
test('提案は直す所が0件',()=>assert.deepEqual(C.problems(C.build(things,plan)).map(p=>[p.kind,p.a,p.b]),[]));
test('今の壁は、写真の位置と1mm以内で同じ',()=>{for(const t of C.build(things,now).items)if(t.place==='wall'&&t.photo){assert.ok(Math.hypot(t.x-t.photo[0],t.y-t.photo[1])<=1,t.id)}});
test('今の壁は、直す所が0件',()=>assert.deepEqual(C.problems(C.build(things,now)),[]));
test('動かして重ねると、重なりが出る',()=>{const st=C.build(things,plan),q=st.items.find(t=>t.id==='cells'),n=C.patch(st,'nipper',C.snap(st.items.find(t=>t.id==='nipper'),q.x,q.y));assert.ok(C.problems(n).some(p=>p.kind==='overlap'&&[p.a,p.b].includes('nipper')))});
test('空き場所に掛けても、直す所は増えない',()=>{const st=C.build(things,plan);for(const id of['nipper','strip','wires']){const o=C.setPlace(st,id,'off'),t=o.items.find(q=>q.id===id),p=C.freeSpot(o,t);assert.ok(p,id);
 assert.ok(C.problems(C.patch(o,id,{...p,place:'wall'})).length<=C.problems(o).length)}});
test('寸法を変えてもフックは穴に入る',()=>many(()=>{const st=C.build(things,plan),w=st.items.filter(t=>t.place==='wall'),t=w[ri(0,w.length-1)],n=C.resize(st,t.id,ri(20,400),ri(10,500));
 assert.ok(C.hooks(n.items.find(q=>q.id===t.id)).every(h=>C.isHole(...h)));assert.ok(C.parse(C.serialize(n)).ok)}));
test('提案は、写真の重なりの例外に頼らず、どの2つも重ならない',()=>{const st=C.build(things,plan),w=st.items.filter(t=>t.place==='wall');
 w.forEach((a,i)=>w.slice(i+1).forEach(b=>assert.equal(C.intersect(C.rect(st,a),C.rect(st,b)),null,a.id+' '+b.id)))});
test('提案は、BOSCH 以外を全部掛け、上と左右にはみ出さず、下は今より低くならない',()=>{const st=C.build(things,plan);
 for(const t of st.items)if(t.kind==='mount'&&t.id!=='bosch'){assert.equal(t.place,'wall',t.id);const r=C.rect(st,t);assert.ok(r.x>=-2&&r.x+r.w<=762&&r.y>=-2&&r.y+r.h<=({quest:742,shelf:629}[t.id]??567),t.id)}});
