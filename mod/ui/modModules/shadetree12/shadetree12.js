import {manual210 as manual805} from './manual210.js'
import {welcome800} from './welcome800.js'
import {computer500} from './desk500.js'
import {race500} from './race500.js'
import {pick119} from './pick119.js'
import {careerPanel} from './scenarios.js'
import {meshes} from './geometry.js'
import {mountViewer} from './viewer.js'
const host=document.createElement('div')
host.style.cssText='position:fixed;inset:0;pointer-events:none;z-index:2147483000'
host.id='shadetree-workshop'
document.body.appendChild(host)
const root=host.attachShadow({mode:'open'})
root.innerHTML=`<style>
*{box-sizing:border-box}button{font:inherit;color:inherit;cursor:pointer;border:none;background:none;text-align:left}button:hover{filter:brightness(1.22);background-color:#365054}h1,h2,h3,p{margin:0} :host{font:clamp(11px,min(1.18vw,1.9vh),22px)/1.4 "Segoe UI",Arial,sans-serif;color:#ecede8}
#terminal{pointer-events:auto;position:absolute;inset:0;display:grid;place-items:center;background:radial-gradient(ellipse,#0c161d80,#030912dd)}
#terminal:empty,#hud:empty{display:none}
main{width:min(94vw,158vh);height:90vh;background:#101b20;border:.75em solid #252d31;border-radius:1.1em;box-shadow:0 0 0 2px #50595b,0 2em 4em #0009;display:flex;flex-direction:column;overflow:hidden}
header,nav,footer,.line{display:flex;align-items:center;gap:.85em}header,footer{justify-content:space-between;padding:.8em 1.4em}header{background:#17262d}header strong{font:italic 950 1.65em "Arial Black",Arial;letter-spacing:-.06em}strong i,b,.accent{color:#ffa958}small,label,footer,.idx{font:600 .84em/1.45 Consolas,monospace;letter-spacing:.06em;text-transform:uppercase;color:#98b0b7}
nav{gap:0;border-block:1px solid #38464a;padding:0 .7em}nav button{padding:.76em 1em;font-weight:600;border-bottom:3px solid transparent}nav .on{border-color:#ffa958;color:#ffb977}
.workspace{min-height:0;flex:1;display:grid;grid-template-columns:33% 67%}
aside{overflow:auto;background:#111e24;padding:0 .55em .65em;border-right:1px solid #324149}
aside button{width:100%;display:flex;align-items:center;gap:.83em;border-radius:.34em;padding:.6em .72em;border-bottom:1px solid #ffffff10;font-weight:600}
aside .on{background:linear-gradient(110deg,#503825,#352d26);box-shadow:inset .24em 0 #ffac55,inset 0 0 0 1px #925d32;color:#ffbf79}aside .on small{color:#ffce93}aside small:last-child{margin-left:auto}
article{min-width:0;min-height:0;overflow:auto;display:flex;flex-direction:column;gap:.56em;padding:1.15em 1.6em}
.view{position:relative;flex:1;min-height:9em;overflow:hidden;background:linear-gradient(#ffffff09 1px,transparent 1px),linear-gradient(90deg,#ffffff09 1px,transparent 1px),radial-gradient(ellipse at 55% 35%,#3e515c,#15232b 84%);background-size:24px 24px,24px 24px,100% 100%;border:1px solid #435358;border-radius:.48em}
canvas,svg{width:100%;height:100%;display:block;object-fit:contain}canvas{cursor:grab;touch-action:none}canvas:active{cursor:grabbing}
.view label{position:absolute;left:1em;bottom:.5em;pointer-events:none;color:#c0d2d8;font-size:.72em}
.line{justify-content:space-between}h2{font-size:1.85em;line-height:1.15;letter-spacing:-.035em}.tip{color:#bdd0d5}.controls{display:flex;margin-top:.35em;gap:.52em;flex-wrap:wrap}.controls button,.close{border:1px solid #48606a;border-radius:.3em;padding:.48em .9em;font-weight:600}
button.hot{background:#ffac55;color:#132127;border-color:#ffa958}footer{border-top:1px solid #36474d;letter-spacing:0;min-height:3.4em}footer b{max-width:76%}section{background:#203238;padding:.6em .82em;border-radius:.35em}section h3{margin:.3em 0}
#hud{pointer-events:auto;position:absolute;right:2vw;bottom:5vh;background:#101b20ee;border-radius:.6em;border:1px solid #506269;padding:.95em;width:22em;box-shadow:0 .8em 2em #0006;cursor:move;touch-action:none}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:.45em}.value{font:700 1.75em Consolas,monospace;color:#feffed}meter{display:block;width:100%;height:.45em;background:#3a514f}meter::-webkit-meter-bar{background:#36474d;border:0}meter::-webkit-meter-optimum-value{background:#56d0ac}.warn .value{color:#ff7045}.warn meter::-webkit-meter-optimum-value{background:#ff7045}
#hud button{padding:.2em;color:#f6c687}#hud .line{gap:.45em}#hud .grid{margin-top:.6em}
#terminal:not(:empty)~div,#hint:empty{display:none}
#hint{position:absolute;bottom:6vh;left:50%;transform:translateX(-50%);border:1px solid #637279;background:#101b20f5;box-shadow:0 .55em 1.7em #0005;padding:.7em 1.1em;border-radius:.5em;min-width:23em;max-width:44vw}
#hint strong{font-size:1.1em;display:block;margin-top:.22em;white-space:pre-wrap}
#hint b{color:#ffaf58;letter-spacing:.1em;font-size:.8em}
#hint small{color:#b3d2d0}#hint progress{height:.36em;display:block;margin-top:.55em;width:100%;accent-color:#62dbaf}
button:focus-visible,canvas:focus-visible{outline:2px solid #82ebcf;outline-offset:-2px}
button{transition:background-color .12s,color .12s}
::-webkit-scrollbar{width:.38em;height:.38em}::-webkit-scrollbar-thumb{background:#48636e;border-radius:1em}
nav{overflow:auto;flex-shrink:0;white-space:nowrap}
header{background:linear-gradient(102deg,#22343c,#142127);padding-block:.68em}
header strong{display:flex;align-items:center;gap:.23em}
.logo{width:1.35em;height:.91em;transform:skew(-21deg);background:repeating-linear-gradient(90deg,#ffac55 0 24%,transparent 24% 36%);margin-right:.22em}
header .line{justify-content:flex-end;margin-left:auto}header .pill{color:#8fe8d2}
.pill{border:1px solid #405861;background:#172b31;border-radius:1.5em;padding:.3em .85em;display:inline-flex;gap:.58em;align-items:center;white-space:nowrap}
.pill:before{content:"";background:currentColor;width:.54em;height:.54em;border-radius:50%}
#shipping.pending{color:#ffc37a;border-color:#8a5b35;background:#392c1e}
aside .line{padding:.83em .8em;position:sticky;top:0;background:#111e24;z-index:1}
aside canvas{width:4em;height:2.8em;pointer-events:none;background:radial-gradient(#445660,#223239);border-radius:.32em;flex-shrink:0;box-shadow:0 0 0 1px #ffffff1c}
aside .on canvas{background:radial-gradient(#5c5852,#2a3034)}
aside small:last-child{white-space:nowrap;color:#cfdbde}
.price{color:#ffbc73;font:700 1.46em Consolas,monospace}
.view canvas{filter:drop-shadow(0 .82em .58em #030f1599)}
.view label{font-size:.75em;left:1.12em;bottom:1em}
.view .ref{position:absolute;left:1.1em;top:1em;pointer-events:none;color:#d4dfde}
.tools{display:flex;position:absolute;right:.7em;bottom:.7em;gap:.35em}
.tools button{background:#0d1a20cc;border:1px solid #52636c;border-radius:.28em;text-align:center;width:2em;height:1.9em}
.tools button:hover{background:#394851}
.line .pill{flex-shrink:0}
.workorder{color:#273739;background:repeating-linear-gradient(0deg,#0000 0,#0000 1.64em,#364e5412 1.68em),#eee7d3;display:flex;flex-direction:column;justify-content:space-between;padding:1.45em 1.65em;border-radius:3px;gap:.7em;flex:1;overflow:auto;min-height:8em;box-shadow:inset .4em 0 #d86936}
.workorder .stub b{color:inherit}.workorder .stub{display:flex;justify-content:space-between;font:600 .91em Consolas,monospace;letter-spacing:.07em;color:#904321;border-bottom:1px dashed #ae9e80;padding-bottom:.66em}
.workorder .stub:last-child{border:0;border-top:1px dashed #ae9e80;padding:.8em 0 0;color:#344c51}
.workorder h3{font-size:1.65em;margin:.2em 0;letter-spacing:-.03em}
.workorder p{font:1.13em/1.55 Consolas,monospace;margin:0;max-width:53ch}
.match{display:flex;justify-content:space-between;gap:.4em;background:#132329;border-left:3px solid #ffac55;padding:.5em .85em;font-size:.95em}.match small{display:block;color:#80cdbe;font-size:.72em;letter-spacing:.11em;margin-bottom:.2em}.spec{padding-top:.3em}
.tip{line-height:1.38}
.controls button{padding:.6em 1em}
footer{background:#17262d;padding-block:.7em}
footer b{color:#bed1d5}
footer .feedback{color:#ffbc73}
kbd{font:600 .9em Consolas,monospace;color:#ebf1ef;background:#283e48;border-radius:.25em;padding:.08em .32em;border:1px solid #54717d}
article ol{list-style:none;counter-reset:instructions;margin:.45em 0;padding:0}
article li{counter-increment:instructions;display:flex;align-items:center;gap:1em;padding:.9em;border-bottom:1px solid #31434a}
article li:before{content:counter(instructions,decimal-leading-zero);font:700 1.2em Consolas,monospace;color:#ffbf73}
#hud{background:#101b20f5;padding:.8em;width:21em}
#hud button{border-radius:.3em;padding:.22em .45em;background:#23363d;color:#e1e8eb}
#hud button:hover{background:#455f6a}
#hud .line b{white-space:nowrap}#hud section{background:linear-gradient(130deg,#223740,#1c2c32);padding:.5em .74em}
#hud section.warn{box-shadow:inset 0 0 0 1px #ff855d;background:#412924}
#hud section.warn small{color:#ffb688}
#hud meter{margin-top:.18em;opacity:.96}
#hint,#measure{border:1px solid #617780;border-top:.18em solid #ffaf58;background:#101b20f5}
#measure{position:absolute;top:5vh;left:3vw;width:min(29em,42vw);padding:1.3em;border-radius:.65em;box-shadow:0 1em 2em #0005}
#measure:empty{display:none}
#measure h2{font-size:1.36em;margin-top:.8em}
#measure .reading{font:700 3.35em/1.45 Consolas,monospace;letter-spacing:-.035em;background:linear-gradient(#65888a77,#65888a77) left bottom / 100% 1px no-repeat,repeating-linear-gradient(90deg,#65888a77 0 1px,transparent 1px 3.33%) left bottom / 100% .16em no-repeat}
#measure .reading small{font-size:.42em}
#measure p{margin:.68em 0}
#measure .foot{padding-top:.75em;border-top:1px solid #3c5158;display:block}
.good{color:#89e7ca}.bad{color:#ffba81}
@media(max-width:970px){header small.meta{display:none}header .line{margin-left:0}footer span{display:none}footer b{max-width:none}nav button{padding:.68em}.view label{display:none}aside canvas{width:3em;height:2.3em}}
@media(max-height:620px){article{padding:.7em 1em}main{height:97vh}header,footer{padding-block:.35em}.controls button{padding:.42em .7em}}
main{height:94vh;width:min(96vw,171vh);border-width:.52em}
nav{display:grid;grid-template-columns:repeat(9,1fr);padding:0;background:#0b151b}
nav button{font-size:.9em;padding:.64em .55em;text-align:center;border-right:1px solid #344249;border-bottom:1px solid #344249}
nav .on{background:#ffa958;color:#18232a;border-color:#ffa958}
nav button:hover{color:#ffbc74;background:#203239}
.controls{display:flex;flex-wrap:wrap;gap:.46em}.controls button{margin:0;padding:.62em .77em}
article{padding:.94em 1.27em}
.card{background:linear-gradient(145deg,#21343b,#122229);border:1px solid #384d54;padding:1em;border-radius:.42em;overflow:auto;flex:1;min-height:10em}
.card p{border-bottom:1px solid #405359;margin:0;padding:.48em .2em;white-space:pre-wrap}
.card small{color:#91dfca}
.metrics{display:grid;grid-template-columns:repeat(3,1fr);gap:.6em;margin:.65em 0}
.metrics div{padding:.83em;background:#0c191f;border:1px solid #364a51;border-radius:.42em}
.metrics b{font:700 1.6em Consolas,monospace;display:block;margin-top:.21em;color:#f0f5ef}
.bores{height:9.6em;display:flex;gap:.55em;margin:.6em 0}
.bores button{background:#0f1c21;padding:.4em;flex:1;display:flex;align-items:center;justify-content:end;flex-direction:column;gap:.2em;border-radius:.27em}
.bores .on{outline:2px solid #ffa958}
.bores i{width:65%;background:linear-gradient(#9af3d6,#208279);border-radius:.16em}
.bores .low i{background:#ef9062}
#road{position:absolute;right:3vw;top:6vh;background:#0c181ef5;border:1px solid #67818b;border-top:3px solid #ffad50;border-radius:.45em;padding:1em;width:min(31em,40vw);box-shadow:0 1em 3em #0007}
#road:empty{display:none}#road .metrics div{padding:.54em}#road .metrics b{font-size:1.22em}
#road p{margin:.6em 0}.track{height:.52em;border-radius:4px;background:linear-gradient(90deg,#566870 43%,#6ac9ab 43% 57%,#566870 57%);margin:.9em 0}
.track i{display:block;width:.42em;height:1em;position:relative;top:-.23em;background:white}
aside .num{color:#95cfca;font-size:.85em;min-width:2em}
.compare{font-size:.9em;color:#b9deda;border-left:3px solid #93d9cf;padding-left:.6em}
.mixture{display:flex;gap:1em;align-items:center;margin-top:1.2em}.mixture small:last-child{margin-left:auto}
.band{background:linear-gradient(90deg,#729cc3,#82e6c4 43%,#ebb463 65%,#e47750);height:.43em;border-radius:.3em;margin:.8em 0}
.band i{display:block;height:1.24em;background:white;width:4px;position:relative;top:-.4em;box-shadow:0 0 5px #000}
#road svg{display:block;max-height:31vh}
#hands:empty,#strip:empty{display:none}
#hands{position:absolute;inset:0;pointer-events:auto;background:radial-gradient(ellipse,#0b141b45,#04080cd9);display:grid;place-items:center}
#hands .kit{width:min(94vw,68em);background:#101c21f7;border:1px solid #55707a;border-radius:.84em;overflow:auto;max-height:92vh;box-shadow:0 2em 5em #0007}
.kit header{padding:1em 1.45em}.kit header strong{font-size:1.42em}.kit header button{font-size:1.4em}
.kit .belt{padding:1.4em;display:grid;grid-template-columns:repeat(4,1fr);gap:.55em}
#hands .belt button{border:1px solid #374c55;background:linear-gradient(127deg,#263b43,#17242a);border-radius:.4em;display:flex;align-items:center;gap:.48em;padding:.72em .5em;font-weight:bold}
#hands button.chosen{box-shadow:inset 3px 0 #9debcb;background:#34483f;color:#9debcb;border-color:#6aad9f}
#hands .belt button:hover,#hands .belt button.cursor{background:#ffb262;color:#162127;border-color:#ffc47f}
#hands .belt svg{width:2.12em;height:2.12em;flex:none}
#hands .belt small{color:inherit;opacity:.7;display:block;font-size:.72em}
.kit .help{padding:0 1.55em 1.35em;font-size:1.02em;line-height:1.55;color:#c6d6db}
.kit .help p{padding:.74em;border-bottom:1px solid #344850}
#strip{position:absolute;top:8vh;right:2vw;width:min(27em,37vw);border-radius:.44em;background:#0b151cf5;border-top:3px solid #ffac55;box-shadow:0 .8em 2.5em #0006;padding:1em}
#strip .tree{display:flex;align-items:center;justify-content:space-between;padding:.75em 0}
#strip .tree span{width:.94em;height:.94em;background:#29383e;box-shadow:0 0 0 3px #050e14;border-radius:50%}
#strip .tree .lit{background:currentColor;box-shadow:0 0 .8em currentColor}
#strip .time{font:bold 2.6em Consolas;letter-spacing:-.03em}
#strip .receipt{margin:.8em 0 0;background:#eee8d6;color:#1d2021;padding:1em 1.2em;font:600 1em/1.65 Consolas,monospace;border-bottom:5px dashed #152530}
#strip .receipt div{display:flex;justify-content:space-between}
#strip .receipt strong{display:block;text-align:center;letter-spacing:.18em}
#strip .receipt .final{border-block:2px dashed #817c71;margin:.4em 0;padding:.28em 0;font-size:1.25em}
#strip .receipt em{display:block;font-size:.95em;font-style:normal}
#strip .receipt small{color:#41403b}
@media(max-width:960px){nav button{padding:.58em .18em;font-size:.82em}#hands .belt{grid-template-columns:repeat(2,1fr)}}
main{border:.38em solid #29353a;border-radius:.86em}
header{background:linear-gradient(112deg,#19313a,#0d191f 74%)}
header .close{padding:.38em .85em}
nav.apps{display:flex;gap:0;background:#101e25;border:0}
nav.apps button{flex:1;display:flex;justify-content:center;align-items:center;gap:.68em;color:#bbced4;padding:.85em .65em;border:0;box-shadow:inset 0 -1px #32444d;font-size:.99em}
nav.apps button.here{background:linear-gradient(#18272d,#39332c);color:#ffc383;box-shadow:inset 0 -3px #ffad5b}
.apps svg{width:1.45em;height:1.45em;stroke:currentColor;stroke-width:1.75;stroke-linecap:round;stroke-linejoin:round;fill:none}
nav.sub{display:flex;gap:.4em;padding:.48em 1em;border-top:0;background:#0c161b}
nav.sub button{border:0;padding:.36em 1em;border-radius:1em;color:#b9c9d0;font-size:.93em}
nav.sub button.on{background:#ffb066;color:#14232b}
.presets{display:flex;gap:.45em;align-items:center;margin-bottom:.8em;flex-wrap:wrap}
.presets button{background:#213941;color:#a5eedb;padding:.42em .65em;border-radius:.35em;font-weight:600;font-size:.89em}
.presets .selected{color:#162326;background:#8ce3cd}
.stations{display:grid;grid-template-columns:repeat(3,1fr);gap:.5em;margin-bottom:.85em}
.stations>*{background:#1c3038;border:1px solid #354a53;border-radius:.46em;padding:.68em .8em;font-weight:700}
.stations small{margin-top:.35em;display:block;text-transform:none;letter-spacing:0;font-size:.85em}
.stations .current{background:#283a38;border-color:#66b59e;color:#98e4cd}
.controls button:disabled{background:#253239;color:#b4c1c8;border-color:#405058;cursor:default;filter:none}
.controls .specChange{background:#173c37;color:#a4f5d8;border:1px solid #497f73}
#hint{max-width:94vw}#hint strong{overflow-wrap:anywhere}
@media(max-width:980px){nav.apps button{font-size:.83em;gap:.32em}.apps svg{display:none}.stations{font-size:.85em}}
#hint.paper111{min-width:0;bottom:15vh;background:#f2e7ce;color:#263134;border:0;border-radius:.18em;box-shadow:.3em .8em 3em #090a0b8a;padding:1.3em 1.6em;width:24em;font-size:min(2vh,2.55vw);transform:translateX(-50%) rotate(-1.25deg)}
#hint.paper111 header,#hint.paper111 footer{background:none;border:0;padding:0;color:#943a24;font:bold .83em Consolas,monospace}
#hint.paper111 header,#hint.paper111 div{display:flex;align-items:center;justify-content:space-between}
#hint.paper111 h2{font-size:1.85em;line-height:1.8;letter-spacing:-.045em}
#hint.paper111 div{line-height:1.75;border-bottom:1px solid #b8ae98}
#hint.paper111 kbd{color:#fff7de;background:#293b40;border:0;font:bold 1em Consolas,monospace;padding:.06em .44em}
#hint.paper111 p{margin:.85em 0;font-size:.92em;line-height:1.45}
#hint.contact111{--ink:#8cebd1;min-width:24em;max-width:min(94vw,40em);width:max-content;background:linear-gradient(112deg,#14262afa,#0a161af7);border:1px solid #97bdba62;border-left:3px solid var(--ink);padding:.67em .98em .75em;border-radius:.29em;bottom:5.5vh;font-family:"Segoe UI",Arial,sans-serif}
#hint.warn111{--ink:#ffb558}
#hint .toolrow111,#hint .name111,#hint .tip111,#hint .turn111,#hint .socket111{display:flex;align-items:center}
#hint .toolrow111,#hint .tip111{justify-content:space-between;gap:1.2em}
#hint .tip111{margin-top:.5em;color:#d9e3e2;font-size:.89em;line-height:1.3;white-space:pre-wrap}
#hint .name111{font-weight:700;font-size:1.13em;gap:.58em}
#hint .name111 svg{width:1.23em;height:1.23em;color:var(--ink);flex:none}
#hint .socket111{gap:.65em;color:#b5c8c8;font-weight:600;font-size:.88em;white-space:nowrap}
#hint .socket111 b{letter-spacing:.015em;color:#ffdb9f;background:#ffcc7e13;border:1px solid #ffbe6657;padding:.1em .48em;border-radius:.22em;font:700 1.07em Consolas,monospace}
#hint .turn111{gap:.32em;color:var(--ink);font:700 .88em Consolas,monospace;letter-spacing:.06em;white-space:nowrap}
#hint .turn111 i{height:.45em;width:1.55em;background:#425152;transform:skew(-14deg)}
#hint .turn111 i.on{background:var(--ink)}
#hint .turn111 i.half{background:linear-gradient(90deg,var(--ink) 50%,#425152 50%)}
#hint .turn111 span{margin-left:.52em}
</style><div id="terminal"></div><div id="hands"></div><div id="strip"></div><div id="road"></div><div id="hud"></div><div id="hint"></div><div id="measure"></div>`
const $=id=>root.getElementById(id),terminal=$('terminal'),hud=$('hud')
const safe=x=>String(x??'').replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]))
const tabs=['Top end','Bottom end','Engines','Storage','Machine shop','Projection','Manual','Garage','Classifieds','Diagnose','Tune','Account','Cart','Build log','Test cell','Sell','Rebuild parts','Custom shop','Bolt-ons','Job board']
const apps=[
 ['Parts Store',[1,2,19,18,13],'M3 7h18l-2-4H5L3 7v3q2 3 5 0 4 3 8 0 3 3 5 0V7M5 12v9h14v-9M10 21v-6h4v6'],
 ['My Builds',[4,14,3,9,16],'M3 8h4l2-3h7v3h3v3h3v7h-3v-3l-3 4H8l-3-4H3zM11 5V2M8 2h7M1 10v5'],
 ['Diagnostics',[10,7],'M2 12h5l3-9 4 18 3-9h5'],
 ['Performance & Racing',[15,11,6],'M3 19a10 10 0 1 1 18 0H3zM12 15l5-7M6 13h1M8 8l1 1M12 6v1'],
 ['Garage',[8,5,12,20],'M2 9l10-6 10 6M4 8v13h16V8M7 21V11h10v10M7 14h10M7 17h10']
]
function launcher(p,btn){
 const active=apps.findIndex(a=>a[1].includes(p.tab))
 const tab=id=>btn('tab',id===13?'Cart · '+(p.cart||0):tabs[id-1],id,p.tab===id?'on':'')
 if(p.book)return ''
 const bar=apps.map(([name,ids,path],i)=>btn('tab','<svg viewBox="0 0 24 24"><path d="'+path+'"/></svg>'+name,i===active?p.tab:ids[0],i===active?'here':'',true)).join('')
 return (p.counter?'':'<nav class="apps">'+bar+'</nav>')+'<nav class="sub">'+(p.counter?[1,2]:apps[active][1]).map(tab).join('')+'</nav>'
}
function stations(p,btn){
 const entries=[[p.cell?"Load console":"Engine stand",'Calculated crank output',1],['Rolling road','Pin the garage · Alt K',p.rows.findIndex(a=>a.name.startsWith('Rollers'))+1],['Alder Drag Strip','West Coast USA · Ctrl Shift J',p.rows.findIndex(a=>a.slip)+1]]
 return '<div class="stations">'+entries.map(([name,help,id])=>id?btn('row',name+'<small>'+ (id===1?'Crank output':'Latest result')+'</small>',id,id===p.i?'current':'',true):'<div>'+name+'<small>'+help+'</small></div>').join('')+'</div>'
}
let previous='',lastHUD,metric=false,compact=false,scale=1
function send(a,n=0){
 if(window.stgPreview)return window.stgPreview(a,n)
 if(!/^[a-z]+$/.test(a)||!Number.isInteger(n))return
 window.bngApi.engineLua("if shadetree_workshop then shadetree_workshop.desktop('"+a+"',"+n+") end")
}
terminal.onclick=e=>{
 const el=e.target.closest('button')
 if(!el||el.disabled)return
 if(el.dataset.tool==='Reset view')$('mesh').ondblclick()
 else if(el.dataset.tool)moveView(0,0,el.dataset.tool==='Zoom in'?1.2:1/1.2)
 else send(el.dataset.a,Number(el.dataset.n||0))
}
function chart(d,old,wheel=false){
 if(!wheel){d=d.sweep||d;old=old?.sweep||old}
 const inFeet=r=>r&&{...r,peakNm:r.peakNm*.7375621,points:Array.isArray(r.points)?r.points.map(q=>({...q,nm:q.nm*.7375621})):r.points}
 d=inFeet(d);old=inFeet(old)
 const points=Array.isArray(d.points)?d.points:[],prior=Array.isArray(old?.points)?old.points:[]
 const max=Math.ceil(Math.max(100,d.peakNm,d.peakHP,old?.peakNm||0,old?.peakHP||0)/100)*100
 const end=Math.ceil(Math.max(7000,...points.concat(prior).map(p=>p.rpm))/1000)*1000
 const line=(a,k,color,dash='')=>`<polyline fill="none" stroke="${color}" stroke-width="${dash?1.8:3}" stroke-dasharray="${dash}" points="${a.map(v=>[43+530*v.rpm/end,217-v[k]*164/max].join(',')).join(' ')}"/>`
 return `<svg viewBox="0 0 600 260" style="width:100%;height:100%;font:13px Consolas;fill:#c4d5d8">
 <text x="42" y="28" fill="#ffa958">${wheel?'WHEEL':'CRANK'}   ${Math.round(d.peakHP)} HP</text>
 <text x="255" y="28" fill="#8ee6d0">${Math.round(d.peakNm)} lb-ft</text>
 <text x="416" y="28">${prior.length?'– – REFERENCE':''}</text>
 ${[0,1,2,3,4].map(j=>`<path stroke="#c1dee233" d="M43 ${217-41*j}h530"/><text x="6" y="${221-41*j}">${Math.round(max*j/4)}</text>`).join('')}
 ${Array.from({length:end/1000},(_,j)=>`<text x="${29+530*j*1000/end}" y="241">${j*1000}</text>`).join('')}<text x="542" y="241">RPM</text>
 ${line(prior,'hp','#ffbb8b','5 5')+line(prior,'nm','#87caca','5 5')+line(points,'hp','#ffa958')+line(points,'nm','#8ee6d0')}</svg>`
}
function metrics(fields){
 return '<div class="metrics">'+fields.map(([k,v])=>`<div><small>${safe(k)}</small><b>${safe(v)}</b></div>`).join('')+'</div>'
}
function detail(p,r){
 let html=''
 if(r.slip)html='<small>ALDER DRAG STRIP &nbsp; / &nbsp; TIME SLIP</small>'
 else if(p.tab===10){
  const bores=p.rows.slice(1,9).map(v=>parseInt(v.spec)||0)
  html=`<small>${safe(p.mode)}   /   Compression   ·   PSI</small><div class="bores">${bores.map((n,i)=>`<button class="${n<Math.max(...bores)*.86?'low ':''}${p.i===i+2?'on':''}" data-a="row" data-n="${i+2}">${n||'–'}<i style="height:${Math.min(66,n*.28)}%"></i><small>${i+1}</small></button>`).join('')}</div>`
 }else if(p.tab===11){
  const a=p.report
  html=`<small>Calibration   /   Selected setting</small><h2>${safe(r.value||'Baseline')}</h2>`+metrics([['Full load AFR',a.afr.toFixed(2)],['Dynamic CR',a.dcr.toFixed(2)],['Advance',a.advance.toFixed(1)+'°'],['Airflow',Math.round(a.cfm)+' cfm'],['Fuel',a.octane+' AKI'],['Limiter',Math.round(a.limit)]])+`<div class="mixture"><small>Rich &nbsp; / &nbsp; Load lambda</small><b>${a.lambda.toFixed(2)}</b><small>Lean</small></div><div class="band"><i style="left:${Math.max(1,Math.min(99,(a.lambda-.60)*160))}%"></i></div>`
 }else if(p.tab===14)html='<small>Setup record   /   '+safe(r.spec)+'</small>'
 return '<div class="card">'+html+(r.lines||[]).map(x=>'<p>'+safe(x)+'</p>').join('')+'</div>'
}
const icons=[
 'M6 4h7l2 6-4 3v16H7V13l-3-3z M8 8h3',
 'M4 6h18v9h-8l2 10h3v3H7v-3h3L8 15H4z M22 8h6v5h-6',
 'M7 29V12a5 5 0 1 1 5 0v17z M8 18h3m-3 4h3m-3 4h3',
 'M4 9h24v5H4z M8 14v8h16v-8M5 22h22v4H5z',
 'M17 2L6 18h9l-1 12 12-17h-9z',
 'M3 10h26v12H3zM8 14h16v4H8z M6 22v5h20v-5',
 'M5 16h22v10H5z M9 16V8h5v8m4 0V8h5v8M3 5h26',
 'M3 6h11v9H3z M8 15l12 10m5-5L14 11 M26 24a4 4 0 1 1-8 0a4 4 0 1 1 8 0',
 'M4 28h25M8 27V5h17v9m0 0c8 10-7 12-6 4M8 16L18 5',
 'M6 15a10 10 0 1 1 4 10M2 10l4 6 6-5',
 'M3 8h26v5H3zM7 13v12h4V13m8 0v9h3v-9M8 8V4m12 4V4',
 'M21 21l8 8M24 14a10 10 0 1 1-20 0a10 10 0 1 1 20 0',
 'M3 8h22v10H15v10H8V18H3zM25 10l5-3m-5 8 5 3',
 'M3 5h26v22H3zM6 17h5l3-8 4 14 3-6h5',
 'M4 28V5h24v23M7 11h18M7 17h18M7 23h18',
 'M16 29Q0 12 10 6a9 9 0 0 1 12 0Q32 12 16 29M13 12h6',
]
function suppliesPanel(root,safe){
 const screen=document.createElement("div")
 screen.id='counter'
 root.appendChild(screen)
 const button=(a,n,t,c='')=>`<button data-order="${a}" data-n="${n}" class="${c}">${safe(t)}</button>`
 screen.onclick=e=>{
  const b=e.target.closest('[data-order]')
  if(b)window.bngApi.engineLua(`shadetree_workshop.supplies('${b.dataset.order}',${Number(b.dataset.n)})`)
 }
 const colors=['#ca4339','#f78830','#486ed0','#17191c','#c0c7c9','#398b60']
 return a=>{
  if(!a){screen.innerHTML='';return}
  const finish=a.tab===2, r=a.rows[a.i-1], browse=finish&&a.i>2&&a.i<=8
  screen.innerHTML=`<style>
  #counter:not(:empty){position:absolute;inset:0;pointer-events:auto;background:#04090db8;display:grid;place-items:center}
  #counter main{width:min(86vw,126vh);height:79vh}
  #counter .counterbody{display:grid;grid-template-columns:54% 46%;min-height:0;flex:1}
  #counter article{overflow:auto;padding:.8em;background:#0d171b}
  #counter article button{display:flex;align-items:center;gap:.9em;padding:.68em .85em;width:100%;border-bottom:1px solid #26363b;border-left:3px solid transparent}
  #counter article em{border-radius:50%;width:1em;height:1em;box-shadow:0 0 0 2px #dbe4dc44,inset 0 2px 3px #fff4}
  #counter .pick{color:#ffb16d;background:#28383c;border-color:#f59c55}
  #counter .order{display:flex;flex-direction:column;gap:.9em;padding:1.55em;overflow:auto;background:linear-gradient(135deg,#1c3036,#111b22)}
  #counter h2{font-size:1.78em;line-height:1.1}
  #counter .bill{background:#f7a85d;color:#161d1f;font-weight:800;flex:1;text-align:center}
  #counter .line button{padding:.75em 1.1em;border-radius:.35em;border:1px solid #71848b}
  #counter footer{min-height:3.5em;border-top:1px solid #324047}
  </style><main><header><strong><i>SHADE</i>TREE</strong><small>Parts counter &nbsp; / &nbsp; 353 V8</small><b>${a.cash==null?'Sandbox':'$'+safe(a.cash)}</b>${button('close',0,'Close  ×')}</header>
  <nav>${button('tab',1,'01   Systems',finish?'':'pick')}${button('tab',2,'02   Paint & trim',finish?'pick':'')}</nav>
  <div class="counterbody"><article>${a.rows.map((x,i)=>`<button data-order="row" data-n="${i+1}" class="${i+1===a.i?'pick':''}">${x.color?`<em style="background:${colors[x.color-1]}"></em>`:`<small>${String(i+1).padStart(2,'0')}</small>`}<span>${safe(x.label)}</span><small style="margin-left:auto">${x.price?'$'+safe(x.price):''}</small></button>`).join('')}</article>
  <div class="order"><small>${safe(r.spec||'Gavril • 353')}</small><h2>${safe(r.label)}</h2><b>${safe(r.value.replace(/U \/ O browse/g,"‹ › browse"))}</b><p>${safe(r.detail||(r.key==='can'?'Take the can from the paint rack by the stand. Coat both sides with K.':browse?'Browse finishes, then confirm your choice. Owned finishes can be refitted free.':'Choose a can below and spray both sides on the stand.'))}</p>
  <small style="margin-top:auto">${Number(a.volts).toFixed(1)} V &nbsp; / &nbsp; ${Math.round(a.charge)}% battery &nbsp; / &nbsp; ${Number(a.psi).toFixed(1)} psi fuel</small>
  <div class="line">${browse?button('browse',-1,'‹'):''}${button('use',0,r.action||(browse?'Buy / fit':r.key==='can'?'Buy can':'Paint instructions'),'bill')}${browse?button('browse',1,'›'):''}</div></div></div><footer>${safe(a.message||'Select a line to inspect   •   Alt T to close')}</footer></main>`
  screen.querySelector('article .pick')?.scrollIntoView({block:'nearest'})
 }
}
const supplies=suppliesPanel(root,safe)
// Before the desk, so an open list gets its keys first.
pick119(root)
const careers=typeof careerPanel==='function'?careerPanel(root):()=>{}
icons[26]='M4 26V6M28 26V6M3 26h5m16 0h5M4 19H28M8 17V12l4-5h8l4 5v5M10 14h12M11 17v3m10-3v3'
icons[27]='M7 5h10M12 5v9L5 25q-1 2 2 2h17q3 0 2-2l-10-11V5M10 18h10M21 7h7M24 4v6'
icons[28]='M5 6h22v16H5zM2 26h28M10 11l4 3-4 3m7 0h5'
const label7={4:"Induction",5:"Electrics",6:"Engine",7:"Engine",8:"Engine",9:"Hoist",10:"Stand",11:"Metrology",12:"Inspect",13:"Timing",14:"Electrical",15:"Garage",16:"Garage",21:"Guide",23:"Tuning",24:"Stand",25:"Service",26:"Supplies",27:"Undercar",28:"Test cart",29:"Redline",30:"Body"}
function tools(p){
 if(!p)careers(null)
 const el=$('hands')
 el.dataset.named111=p&&p.named111?'1':'0'
 el.innerHTML=p?`<div class="kit"><header><strong><i class="logo"></i>WORKSHOP &nbsp; / &nbsp; 07</strong><small>${safe(p.stage)} · ${p.angle}° &nbsp; / &nbsp; ${safe(p.focus||p.mode)}</small><button data-careers style="color:#ffb66c;font-size:.96em;font-weight:bold">Garage files ↗</button><button data-id="0">×</button></header>
 <div class="belt">${p.rows.map((v,i)=>`<button class="${v.active?'chosen ':''}${p.selection===i+1?'cursor':''}" data-id="${v.id}"><svg viewBox="0 0 32 32" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"><path d="${icons[v.id-1]||'M5 5h22v22H5zM10 12h12m-12 5h12m-12 5h6'}"/></svg><span><small>${p.focus===v.name?'In view':v.id<4?'Tool':label7[v.id]||'Action'}</small>${safe(v.name)}</span></button>`).join('')}</div>
 <div class="help"><b>Shop tip</b> &nbsp; ${safe(p.tip)}</div><footer><span>${safe(p.tool)}</span><span>U / O &nbsp; Browse &nbsp; · &nbsp; ${p.named111?"E":"K"} &nbsp; Select &nbsp; · &nbsp; Alt T &nbsp; Close</span></footer></div>`:''
}
$('hands').onclick=e=>{
 if(e.target.closest('[data-careers]'))return window.bngApi.engineLua('if shadetree_workshop then shadetree_workshop.scenarios() end')
 const id=Number(e.target.closest('button')?.dataset.id)
 if(Number.isInteger(id))window.bngApi.engineLua('if shadetree_workshop then shadetree_workshop.choose('+id+') end')
}
function guide(){
 const el=$('hands').querySelector('.belt')
 if(el)el.closest('.kit').querySelector('footer span:last-child').textContent='Alt T   Close'
 if(el && $('hands').dataset.named111==='1'){
  el.outerHTML=`<div class="help"><p><b>01 &nbsp; Get close</b> &nbsp; Park, stop the engine and press E at the grille. Use Tab → Lean in beside a fender.</p><p><b>02 &nbsp; Air cleaner</b> &nbsp; Scroll down on the wing nut. Press E to lift the lid and nut together. Look at a clear surface and press E again to set them down.</p><p><b>03 &nbsp; Tools</b> &nbsp; Open Tab, pick your tool and size, then click Equip. Choose Empty hands to put it away.</p><p><b>04 &nbsp; Fasteners</b> &nbsp; Scroll down to loosen and up to tighten. Amber means check the tool or setting. Use Tab → Inspect to read the spec. Escape takes you back.</p><p><b>05 &nbsp; Final torque</b> &nbsp; In Tab, choose the torque wrench, socket size and torque. Equip it and scroll up to finish.</p></div>`
  return
 }
 if(el)el.outerHTML=`<div class="help"><p><b>01 &nbsp; First job</b> &nbsp; Select Intake. Stand beside the fender and aim at the wing nut on the red air cleaner. Hold U to loosen it, then K to lift.</p><p><b>02 &nbsp; Check the filter</b> &nbsp; Set the nut on the bench with K. Do the same with the lid and filter. Refit filter, lid and nut in that order. Hold O to tighten.</p><p><b>03 &nbsp; Buy parts</b> &nbsp; Use K at the laptop. Order replacements in Parts Store → Rebuild parts. Match the part to the cylinder before refitting.</p><p><b>04 &nbsp; Pull the engine</b> &nbsp; Only for deeper work, select Connections. Disconnect lines and gearbox, loosen both mounts and use the hoist twice. Turn the stand to reach the pan.</p><p><b>05 &nbsp; Test</b> &nbsp; Reconnect everything, close the shop and secure the hood. Alt K arms the rollers. Ctrl Shift J stages a solo pass at Alder.</p></div>`
}
// Keep BeamNG's timing logic intact. Only suppress duplicate display widgets
// for the duration of an armed Shadetree session, including a restart.
function strip(p){
 const el=$('strip')
 let mask=document.getElementById('stg900-drag-mask')
 if(p&&!mask){
  mask=document.createElement('style')
  mask.id='stg900-drag-mask'
  mask.textContent='.distance-to-stage:has(.distance-direction-glyph),.lights-container:has(>.circles-wrapper>.light-circle),.drag-info:has(.strip-name),.bngApp#container.is-interactive:has(>.slide>.clear-progress-track),.stage-indicator-container:has(.grey-segment){display:none!important}'
  document.head.appendChild(mask)
 }else if(!p&&mask)mask.remove()
 el.style.top=p&&['approach','stage','countdown'].includes(p.state)?'22vh':'8vh' 
 if(!p||p.quiet&&!p.creep){el.replaceChildren();return}
 if(p.quiet){el.innerHTML='<div class="line"><b>'+safe(p.creep)+'</b></div>';return}
 const time=n=>Number.isFinite(n)?n.toFixed(3):'—'
 if(p.state==='results'&&!p.expanded){
  el.innerHTML='<div class="line"><b>ALDER · ¼ MI</b><small>'+safe(p.lane)+' lane</small></div><div class="line"><strong style="font:700 1.8em Consolas">'+time(p.quarter)+' s</strong><b>'+Number(p.quarterSpeed).toFixed(2)+' mph</b></div><small>'+(p.message?.includes('not saved')?'Save failed · slow for slip':'Slow to 15 mph for the full slip')+'</small>'
  return
 }
 const lamp=(on,color)=>`<span class="${on?'lit':''}" style="color:${color}"></span>`
 const split=(name,t)=>`<div>${name}<span>${time(t)}</span></div>`
 const lights=lamp(p.pre,'#fff')+lamp(p.staged,'#fff')+[1,2,3,4,5].map(i=>lamp(p.light===i,i===5?'#ff503f':i===4?'#62ffd1':'#ffbb4b')).join('')
 el.innerHTML=`<div class="line"><b>/// ALDER</b><small>${safe(p.lane)} lane · ${safe(p.state)}</small></div>${p.state==='results'?`<div class="receipt"><strong>ALDER DRAG STRIP</strong><small>${safe(p.build)}</small>${split('Reaction',p.rt)+split('60 ft',p.feet60)+split('330 ft',p.ft330)+split('1/8 mile',p.eighth)+split('MPH',p.eighthSpeed)+split('1,000 ft',p.ft1000)}<div class="final">1/4 mile <span>${time(p.quarter)}</span></div>${split('Trap mph',p.quarterSpeed)}<em>${p.delta==null?'First pass':p.delta<0?'New best · '+time(-p.delta)+' s quicker':'Best +'+time(p.delta)+' s'}</em></div>`:`${p.own?`<div class="tree">${lights}</div>`:''}<div class="time">${p.state==='running'?time(p.elapsed)+' s':p.state==='foul'?'RED LIGHT':p.light===4?'GO':p.state==='countdown'?'SET':Math.round((p.mph||0)*10)/10+' mph'}</div>`}<p>${safe(p.message)}</p>`
}
function road(p){
 const el=$('road')
 if(!p){el.replaceChildren();return}
 const n=x=>Math.round(x||0)
 const done=p.state==='results'
 const peak=done&&Array.isArray(p.points)?p.points.reduce((a,b)=>a.hp>=b.hp?a:b,{hp:0,rpm:0}):null
 const axis=(name,v)=>`<small>${name}   ${n(100*v)} cm</small><div class="track"><i style="left:${Math.max(0,Math.min(99,50+v*45))}%"></i></div>`
 el.innerHTML=`<div class="line"><b>/// ROLLING ROAD</b><small>${safe(p.state)}</small></div>${p.state==='approach'?axis('Lateral',p.dx||0)+axis('Fore / aft',p.dy||0):metrics([[done?'Peak HP rpm':'RPM',done?(peak?.rpm||'—'):n(p.rpm)],['Peak whp',n(p.peakHP)],['Peak lb-ft',n(p.peakNm*.7375621)]])+(p.points?.length>1?chart(p,p.previous?{points:p.previous}:null,true):'')}${['armed','running'].includes(p.state)?'<div class="line"><small>Gear '+(p.gear==null?'–':p.gear===0?'N':p.gear<0?'R':n(p.gear))+'</small><small>Drums '+n(p.speed*.621371)+' mph</small></div>':''}<p>${safe(p.message)}</p><small>Alt K &nbsp; / &nbsp; ${p.state==='results'?'Dismiss':p.state==='approach'?'Lock rollers':'Finish pull'}</small>`
}
const thumbs=new Map()
function thumbnail(mesh){
 if(!thumbs.has(mesh)){
   const tile=document.createElement('canvas')
   mountViewer(tile,mesh,true)
   thumbs.set(mesh,tile)
 }
 return thumbs.get(mesh)
}
let shippingTimer,lastRow,moveView,activeTab
function shipping(p){
 clearInterval(shippingTimer)
 const el=$('shipping')
 const remaining=Number(p.wait)||0
 const end=Date.now()+remaining*1000
 const update=()=>{
   const seconds=Math.max(0,Math.ceil((end-Date.now())/1000))
   el.classList.toggle('pending',seconds>0)
   el.textContent=seconds?'In transit · '+seconds+' s':remaining?'Arriving':p.counter?'Local pickup':p.shelf?'Stockroom':p.carb?'At engine':p.instrument?'Analyzer':p.cell?'Dyno 01':p.book?'Field manual':'Garage laptop'
   if(!seconds)clearInterval(shippingTimer)
 }
 update()
 if(remaining>0)shippingTimer=setInterval(update,500)
}
function draw(p){
 if(!p){previous='';lastRow=null;clearInterval(shippingTimer);terminal.replaceChildren();return}
 const {revision,wait,...data}=p
 const hash=JSON.stringify(data)
 if(hash===previous){shipping(p);return}
 previous=hash
 const i=p.i-1,t=p.tab,r=p.rows[i]
 if(t===7&&p.book){
  clearInterval(shippingTimer)
  const top=terminal.querySelector('.toc')?.scrollTop||0
  terminal.innerHTML=manual805(p,safe)
  const list=terminal.querySelector('.toc')
  list.scrollTop=top
  list.querySelector('.on')?.scrollIntoView({block:'nearest'})
  activeTab=7;lastRow=null
  return
 }
 const scroll=t===activeTab?terminal.querySelector('aside')?.scrollTop||0:0
 const rowKey=t+'-'+i+'-'+r.mesh+'-'+(r.wear||0)
 const current=rowKey===lastRow?$('mesh'):null
 const focus=root.activeElement?.dataset
 const btn=(a,s,n=0,cls='',markup=false)=>'<button class="'+cls+'" data-a="'+a+'" data-n="'+n+'">'+(markup?s:safe(s))+'</button>'
 let actions
 switch(t){
   case 1:case 2:
     actions=btn('use',p.counter?'Buy at counter':'Order part',0,'hot')+btn('check','Check fit')+btn('select','Select & close')
     break
   case 3:actions=btn('use','Buy project',0,'hot');break
   case 4:actions=i===0?btn('rename','Cycle name'):btn('use','Swap onto stand',0,'hot')+btn('scrap',p.confirm?'Confirm salvage':'Salvage');break
   case 5:actions=btn('use',i?'Submit job':'Inspect',0,'hot');break
   case 6:actions=btn('use','Recalculate');break
   case 7:actions=btn('next','Next page',0,'hot');break
   case 17:actions=btn('use',r.action,0,'hot')+(!p.bins&&(r.stock>0||i>=11)?btn('store','Store in bins'):'')+(p.shelf?'':btn('bins',p.bins?'Project rack':'Garage bins'));break
   case 18:case 11:actions=(r.value?btn('minus','−')+btn('reset','Reset'):'')+btn('use',r.action||'+',0,'hot');break
   default:actions=btn('use',r.action||'Refresh',0,'hot');break
 }
 if(t<=2)actions+=btn('pin','Compare')+(p.counter?'':btn('cart','+ Cart'))
 if(t===15&&i>0&&p.crank)actions=btn("reference",p.pinned?"Clear reference":"Set reference",0,"hot")+btn("row","New pull",1)
 if(t===15&&i===0&&(r.locked||p.sweeping))actions='<button disabled>'+safe(p.sweeping?'Sweep in progress':r.locked)+'</button>'
 if(t===18&&r.value)actions=btn('minus','Decrease',0,'specChange')+btn('use','Increase',0,'specChange')+btn('reset','Reset spec')
 const count=p.carb?7:p.rows.length
 const units=(t===7?'page':t===4||t===6?'project':'item')+(count===1?'':'s')
 const presets=t===18?'<div class="presets"><small>Presets</small>'+p.rows.slice(12).map((v,k)=>btn('row',v.name,k+13,i===k+12?'selected':'')).join('')+'</div>':''
 const title=t===20?'JOB BOARD':t===19?'BOLT-ONS':p.cell?'DYNO 01':t===18?'SPEED SHOP':t===17?(p.bins?'GARAGE BINS':'REBUILD'):t===9?'SWAP MEET':t===10?'SCOPE':t===11?(p.carb?'CARBURETOR':'CALIBRATION'):t===15?'TEST CELL':t===5?'CRAWFORD':t<4?'REDLINE':'SHADETREE'
 const ref=String(i+1).padStart(2,'0')
 const price=x=>x?'$'+Number(x).toLocaleString('en-US'):''
 const tool=(title,symbol)=>'<button type="button" title="'+title+'" aria-label="'+title+'" data-tool="'+title+'">'+symbol+'</button>'
 const viewer=`<canvas id="mesh" tabindex="0" aria-label="Rotate with arrow keys. Use plus or minus to zoom. Home resets the view."></canvas>
   <small class="ref">3D &nbsp; / &nbsp; ${tabs[t-1]} &nbsp; ${ref}</small>
   <label>Drag to rotate &nbsp; · &nbsp; Scroll to zoom</label>
   <div class="tools">${tool('Zoom out','−')+tool('Zoom in','+')+tool('Reset view','↺')}</div>`
 const delta=p.previous&&p.plot&&!p.sweeping?p.plot.peakHP-p.previous.peakHP:null
 const guide=r.guide?'<div class="match"><span><small>POWER BAND</small>'+safe(r.guide[0])+' rpm</span><span><small>IDLE</small>'+safe(r.guide[1])+'</span><span><small>PAIRS WELL WITH</small>'+safe(r.guide[2])+'</span></div>':''
 const ticket=t===20?'<section class="workorder"><div class="stub"><b>SHADETREE &nbsp; / &nbsp; '+(i===0?'DISPATCH':i<5?'CUSTOMER REQUEST':'SHOP CHALLENGE')+'</b><span>ST-'+ref+'</span></div><h3>'+safe(r.spec)+'</h3><p>'+safe(r.tip)+'</p><div class="stub"><b>'+safe(p.rows[0].spec)+'</b><span>'+safe(p.balance)+'</span></div></section>':''
 const body=t===20?ticket:r.slip||t===18&&r.lines?.length?detail(p,r):[10,11,14].includes(t)?detail(p,r):t===7?'<ol>'+r.lines.map(x=>'<li>'+safe(x)+'</li>').join('')+'</ol>':'<div class="view">'+(p.plot?chart(p.plot,p.previous,!!r.name.startsWith("Rollers")):viewer)+'</div>'
 terminal.innerHTML=`<main>
 <header><strong><i class="logo"></i>${title}</strong>${p.cell||p.book||p.carb||p.shelf?'':btn('supplies','Parts counter',0,'close')}
 <div class="line"><small class="meta">${safe(p.balance)} &nbsp; / &nbsp; ${safe(p.engine)}</small><small class="pill" id="shipping"></small></div>
 ${btn('close','Close  ×',0,'close')}</header>
 ${launcher(p,btn)}
 <div class="workspace">
 <aside><div class="line"><small>${tabs[t-1]}</small><small>${count} ${units}</small></div>
 ${p.rows.map((a,j)=>p.carb&&(j<1||j>7)?"":`<button data-a="row" data-n="${j+1}" class="${j===i?'on':''}" aria-pressed="${j===i}">
 ${t===7||(t>=9&&t!==17&&t!==19)?'<small class="num">'+String(j+1).padStart(2,'0')+'</small>':'<canvas aria-hidden="true"></canvas>'}
 ${safe(a.name)}<small>${a.plot?Number(a.plot.peakHP).toFixed(1)+" hp":a.value?safe(a.value):price(a.price)}</small></button>`).join('')}</aside>
 <article>${presets}${t===15?stations(p,btn):''}<div class="line"><h2>${safe(r.name)}</h2><b class="price">${price(r.price)}</b></div>
 ${body}
 ${t===20?"":guide+`<div class="line spec"><b>${safe(r.spec)}</b>${delta==null?'':'<span class="pill">'+(delta>=0?'+':'')+delta.toFixed(1)+' hp vs reference</span>'}${r.stock!=null?'<small class="pill '+(r.stock?'good':'')+'">Rack × '+safe(r.stock)+'</small>':''}</div>
 ${p.pin&&t<=2?'<div class="compare">Pinned · '+safe(p.pin.name)+' &nbsp; '+safe(p.pin.spec)+' · '+price(p.pin.price)+'</div>':''}
 <div class="tip">${safe(r.tip)}</div>`}<div class="controls">${t===20&&i>0?btn("row","Select engine",1):""}${actions}</div></article></div>
 <footer><b role="status" class="${p.message?'feedback':''}">${safe(p.message||p.status)}</b><span><kbd>U</kbd> <kbd>O</kbd> Browse &nbsp; <kbd>K</kbd> Use</span></footer></main>`
 activeTab=t;lastRow=rowKey
 shipping(p)
 const list=terminal.querySelector('aside')
 list.scrollTop=scroll
 const selected=list.querySelector('.on')
 selected.style.scrollMarginTop='3.2em'
 selected.scrollIntoView({block:'nearest'})
 if(current&&$('mesh'))$('mesh').replaceWith(current)
 else if($('mesh'))moveView=mountViewer($('mesh'),meshes[r.mesh]||meshes.longblock,false,r.wear||0)
 list.querySelectorAll('canvas').forEach((canvas,j)=>{
   const image=thumbnail(meshes[p.rows[j].mesh]||meshes.longblock)
   canvas.width=image.width;canvas.height=image.height
   canvas.getContext('2d').drawImage(image,0,0)
 })
 if(focus?.a)terminal.querySelector('button[data-a="'+focus.a+'"][data-n="'+focus.n+'"]')?.focus({preventScroll:true})
}
const launch120=document.createElement('div')
launch120.style.cssText='position:absolute;left:50%;transform:translateX(-50%);bottom:2vh;width:max-content;max-width:94vw;flex-wrap:wrap;justify-content:center;pointer-events:auto;display:none;align-items:center;gap:.55em;padding:.46em .6em;background:#101c22f2;border:1px solid #516368;border-radius:6px;box-shadow:0 .42em 1.2em #0006;user-select:none;font-size:.9em'
launch120.innerHTML='<span style="padding:0 .5em;font:600 .9em Consolas;color:#fbaf66"></span><button style="background:#263e45;padding:.48em .8em;border-radius:4px" title="Cycle Off, Burnout and Launch"></button><button style="padding:.48em .9em;border-radius:4px;font-weight:700;color:#122426">Hold to stage</button>'
root.appendChild(launch120)
const [cycle120,stage120]=launch120.querySelectorAll('button')
function nitrousControl170(action){
 const b=document.createElement('button')
 b.style.cssText='background:#263e45;padding:.48em .8em;border-radius:4px;color:white'
 b.onclick=()=>window.bngApi.engineLua("if shadetree_workshop then shadetree_workshop.nitrous170('"+action+"') end")
 launch120.appendChild(b)
 return b
}
const arm170=nitrousControl170('arm'),mode170=nitrousControl170('mode')
let vehicle120=0,pressed120=0
function launchCommand(id,n){
 if(id)window.bngApi.engineLua("if shadetree_workshop then shadetree_workshop.launch120("+Number(id)+","+n+") end")
}
function release120(){
 if(pressed120){launchCommand(pressed120,0);pressed120=0}
}
function switches120(state){
 if(!state||vehicle120!==state.id)release120()
 vehicle120=state?.id||0
 launch120.style.display=state?'flex':'none'
 if(!state)return
 const on=state.mode!=='off'
 const name=state.mode==='burnout'?'Burnout':on?'Launch':'Off'
 const staged=[state.brake?'TRANSBRAKE ON':state.lock?'LINE LOCK ON':'',state.limit?'TWO-STEP':''].filter(Boolean).join(' + ')
 launch120.firstChild.textContent=[state.warning,staged||state.event,state.n2o].filter(Boolean).join('  ·  ')||'DRAG'
 arm170.hidden=mode170.hidden=!state.n2o
 arm170.textContent=state.armed?'Disarm':'Arm N₂O'
 arm170.style.background=state.armed?'#a84020':'#263e45'
 mode170.textContent=state.auto?'Use button':'Use auto WOT'
 mode170.title='Manual spray uses the spray binding (Alt B by default). Auto sprays at full throttle within the safe RPM range.'
 cycle120.hidden=!state.switches
 cycle120.textContent='Mode · '+name+'  ↻'
 stage120.hidden=!on||!state.switches
 stage120.style.background=state.held?'#ffb163':'#88e3c6'
 stage120.textContent=state.held?(staged?'Release':'Staging…'):state.mode==='burnout'?'Hold front brakes':state.transbrake?'Hold transbrake':'Hold to stage'
 stage120.title=state.mode==='launch'&&state.transbrake?'Stop in Drive. Hold until TRANSBRAKE ON, apply throttle and release to launch.':'Hold to engage. Release to let go.'
}
cycle120.onclick=()=>launchCommand(vehicle120,2)
stage120.onpointerdown=e=>{
 if(e.button!==0||pressed120)return
 stage120.setPointerCapture(e.pointerId)
 pressed120=vehicle120
 launchCommand(vehicle120,1)
}
stage120.onlostpointercapture=stage120.onpointerup=stage120.onpointercancel=release120
window.addEventListener('blur',release120)
function gauges(v){
 lastHUD=v
 if(!v){hud.replaceChildren();return}
 const temp=x=>metric?(x-32)*5/9:x
 const ecu=v.efi130, turbo=v.turbo130, pressure=x=>metric?x*6.895:x, pUnit=metric?'kPa':'psi'
 const cell=(k,x,u,m,warn)=>'<section class="'+(warn?'warn':'')+'"><small>'+k+'</small><div class="value">'+(u==='V'||k==='Fuel pressure'||k==='Boost'?Number(x).toFixed(1):Math.round(x))+' <small style="font-size:.5em">'+u+'</small></div><meter max="'+m+'" value="'+x+'"></meter></section>'
 const fueling=v.fuelPsi==null?'':cell('Fuel pressure',pressure(v.fuelPsi),pUnit,pressure(ecu?100:10),v.rpm>400&&(ecu?v.fuelPsi<40:v.fuelPsi<3||v.fuelPsi>7.5))
 const charge=turbo||(v.kit?.roots?v.kit:null)
 const voltageLow=v.fire270?.cranking?(v.fire270.weak>.25||v.volts<9.6):v.volts<11.8||v.rpm>900&&v.volts<13
 const extra=compact?'':(charge?cell('Boost',pressure(turbo?turbo.psi:charge.boost),pUnit,pressure(20),charge.knock>.2)+cell('Charge air',temp(charge.iat),metric?'°C':'°F',temp(250),charge.iat>165):'')+(ecu?cell('Injector duty',ecu.duty,'%',100,ecu.duty>95)+cell('Lambda',ecu.lambda*100,'%',140,ecu.zone===3&&ecu.lambda>.94):'')
 hud.innerHTML='<div class="line"><b>/// VITALS</b><small>#'+v.id+'</small><button data-k="unit">'+(metric?'SI':'US')+'</button><button data-k="scale">Size</button><button data-k="mode">'+(compact?'Full':'Mini')+'</button></div><div class="grid">'+cell('Engine',v.rpm,'rpm',6500,v.rpm>5800)+cell('Oil pressure',metric?v.psi*6.895:v.psi,metric?'kPa':'psi',metric?550:80,v.rpm>400&&v.psi<10)+cell('Coolant',temp(v.coolantTemp),metric?'°C':'°F',temp(275),v.coolantTemp>230)+cell('Oil temp',temp(v.oilTemp),metric?'°C':'°F',temp(310),v.oilTemp>270)+(compact?'':cell('Oil level',100*v.oil/5,'%',100,v.oil<2)+cell('Coolant fill',v.coolant,'%',100,v.coolant<50)+(v.volts==null?'':cell('Voltage',v.volts,'V',16,voltageLow)+fueling ))+extra+'</div>'
 const run=v.fire270
 if(run && run.cranking){
  const line=document.createElement('div')
  line.style.cssText='padding:.52em .9em;font-size:.87em;border-top:1px solid #456166;color:#94ead2'
  line.textContent='Cranking   ·   '+Math.round(run.rpm)+' rpm   ·   Oil '+Math.round(metric?v.psi*6.895:v.psi)+(metric?' kPa':' psi')+(run.efi?'':'   ·   Bowl '+Math.round(run.bowl)+'%')
  hud.appendChild(line)
 }
 if(v.note155&&!compact){
  const note=document.createElement('div')
  note.style.cssText='padding:.55em .9em;color:'+(v.oilLamp155?'#ff9772':'#c4dfdc')+';font-size:.86em;line-height:1.32'
  note.textContent=v.note155
  hud.appendChild(note)
 }
}
hud.onpointerdown=e=>{
 const k=e.target.dataset.k
 if(k){if(k==='unit')metric=!metric;if(k==='mode')compact=!compact;if(k==='scale'){scale=scale>=1.25?.75:scale+.25;hud.style.fontSize=scale+'em'}gauges(lastHUD);return}
 hud.setPointerCapture(e.pointerId)
}
hud.onpointermove=e=>{if(hud.hasPointerCapture(e.pointerId)){hud.style.left=Math.max(0,Math.min(innerWidth-hud.offsetWidth,hud.offsetLeft+e.movementX))+'px';hud.style.top=Math.max(0,Math.min(innerHeight-hud.offsetHeight,hud.offsetTop+e.movementY))+'px'}}
function measure(p){
 const el=$('measure')
 if(!p){el.replaceChildren();return}
 el.innerHTML=`<div class="line"><small>Inspection &nbsp; / &nbsp; 353</small><small class="pill ${p.ok?'good':'bad'}">${p.ok?'Within spec':'Check fit'}</small></div>
 <h2>${safe(p.name)}</h2><div class="reading">${safe(p.value)} <small>${safe(p.unit)}</small></div>
 <p class="${p.ok?'good':'bad'}">${safe(p.target)}</p><p>${safe(p.tip)}</p>
 <small class="foot">U / O cycle · K installed / selected<br>Ctrl Shift C close</small>`
}
window.shadetreeRender=draw;window.shadetreeVitals=gauges
if(window.angular)window.angular.module('shadetree12',[]).run(['$rootScope',function(scope){
 welcome800(root,scope,safe)
 scope.$on('Shadetree12',(_,data)=>{draw(data);if(data)requestAnimationFrame(()=>send('ready',data.revision))})
 let inspect155=false
 scope.$on('ShadetreeInspection155',(_,on)=>{inspect155=!!on})
 window.addEventListener('shadetree-assist',()=>{$('hint').replaceChildren()})
 scope.$on('ShadetreeHint',(_,p)=>{
   try{if(!inspect155&&['Expert','Experienced'].includes(localStorage.getItem('shadetree.assist155')))p=null}catch{}
   const el=$('hint')
   el.className=''
   if(!p){el.replaceChildren();return}
   if(p.fit==='card'){
    const line=(key,text)=>'<div><kbd>'+safe(p.keys?.[key]||key)+'</kbd><span>'+text+'</span></div>'
    el.className='paper111'
    el.innerHTML='<header>SHADETREE &nbsp; / &nbsp; 353<span>FIELD NOTES &nbsp; 01</span></header><h2>At the fender</h2>'+
     line('wheel','Choose tools, size or view')+line('use','Use, fit or place a part')+line('pause','Back or put probes away')+
     '<p>Scroll down to loosen and up to tighten. Press '+safe(p.keys?.use||'E')+' to lift or fit a part. The wing nut stays on the lid.</p><footer>'+safe(p.text)+'</footer>'
    return
   }
   if(p.fit){
    const why={mismatch:'NO FIT',setting:'CHECK SETTING',empty:'TOOL NEEDED',final:'FINAL TORQUE',tight:'SWITCH TOOL'}[p.fit]
    const tool=String(p.tool||'').split(/\s{2,}/)
    const names={'SAE combination set':'Spanner','Click torque wrench':'Torque','3/8 drive ratchet':'Ratchet','Cordless ratchet':'Cordless','Spark plug socket':'Plug socket'}
    const title=String(p.name).split(/\s{2,}/)
    const stop=(title[1]||'').match(/^([0-3])\/3/)
    const part=title[0]
    const cutoff=stop?Number(stop[1]):0
    let status=''
    if(why)status=why
    else if(stop){
     const progress=cutoff+(title[2]==='-' ? -0.5 : title[2]==='+' ? 0.5 : 0)
     for(let i=0;i<3;i++)status+='<i class="'+(progress>=i+1?'on':progress>i?'half':'')+'"></i>'
     status+='<span>'+progress+'/3</span>'
    }else status=p.fit==='hand'?'BY HAND':'FITS'
    const path=why?'M12 2L23 21H1ZM12 8v6m0 2v2':'M12 2L21 7V17L12 22L3 17V7ZM8 12l3 3 5-6'
    const icon='<svg viewBox="0 0 24 24" aria-hidden="true"><path d="'+path+'" fill="none" stroke="currentColor" stroke-linejoin="round" stroke-width="1.9"/></svg>'
    const size=tool.slice(1).join('  ·  ').replace(' in spark',' in')
    el.className='contact111'+(why?' warn111':'')
    el.innerHTML='<div class="toolrow111"><div class="name111">'+icon+safe(part)+'</div><div class="socket111">'+safe(names[tool[0]]||tool[0])+(size?'<b>'+safe(size)+'</b>':'')+'</div></div><div class="tip111"><span>'+safe(p.text).replace(/ +\/ +/g,'   ·   ')+'</span><div class="turn111">'+status+'</div></div>'
    return
   }
   // Every other prompt wears the same label as a fastener.
   const torque=p.text.match(/([0-9.]+) *\/ *([0-9.]+) ft-lb/)||p.text.match(/\b([0-3])\/(3)\b/)
   const kit=String(p.tool||'').split(/\s{2,}/)
   const parts=String(p.name).split(/\s+\/\s+|\s{2,}/)
   let words=String(p.text)
   // A plain shop prompt names its part first. Make that the title.
   const cut=/^workshop$/i.test(parts[0])&&words.match(/^([^\n]{2,46}?)\s{2,}(?:\/\s+)?(\S[\s\S]*)$/)
   if(cut){parts[0]=cut[1];words=cut[2]}
   kit[0]=({'SAE combination set':'Spanner','Click torque wrench':'Torque','3/8 drive ratchet':'Ratchet','Cordless ratchet':'Cordless','Spark plug socket':'Plug socket'})[kit[0]]||kit[0]
   el.className='contact111 plain099'
   el.innerHTML='<div class="toolrow111"><div class="name111">'+safe(parts[0])+(parts.length>1?'<em>'+safe(parts.slice(1).join('  ·  '))+'</em>':'')+'</div>'+(kit[0]?'<div class="socket111">'+safe(kit[0])+(kit.length>1?'<b>'+safe(kit.slice(1).join('  ·  ').replace(' in spark',' in'))+'</b>':'')+'</div>':'')+'</div><div class="tip111"><span>'+safe(words).replace(/ +\/ +/g,'   ·   ')+'</span></div>'+(torque?'<progress value="'+torque[1]+'" max="'+torque[2]+'"></progress>':'')
 })
 scope.$on('ShadetreeCareers',(_,p)=>careers(p))
 const desk500=computer500(root,safe)
 scope.$on('ShadetreeComputer',(_,p)=>desk500(p))
 scope.$on('ShadetreeScale160',(_,p)=>{
  let el=root.getElementById('corner160')
  if(!el){
   el=document.createElement('section')
   el.id='corner160'
   el.style.cssText='pointer-events:none;position:absolute;right:2.5vw;top:13vh;width:18em;background:linear-gradient(125deg,#192c34fa,#0a161dfc);color:#f9f5e8;border:1px solid #94babe55;border-top:3px solid #ffae53;border-radius:.62em;box-shadow:0 12px 32px #0005;padding:1em 1.2em;font:600 clamp(12px,1.25vw,18px)/1.4 Segoe UI,sans-serif;font-variant-numeric:tabular-nums'
   root.appendChild(el)
  }
  if(!p){el.remove();return}
  const lb=x=>(x*2.20462262).toFixed(1)
  const row=(a,b)=>'<div style="display:flex;align-items:baseline;justify-content:space-between">'+a+'<span>'+b+'</span></div>'
  const label='<div style="font:bold .78em Consolas,monospace;color:#ffbc70;letter-spacing:.12em;margin-bottom:.7em">SHADETREE &nbsp; / &nbsp; WEIGH BAY</div>'
  if(p.busy||p.pending){el.innerHTML=label+(p.busy?'Settling pads…':'Close the garage to apply panel changes, then weigh again.');return}
  const grid=p.loads?'<div style="display:grid;grid-template-columns:1fr 1fr;gap:.3em;margin:.75em 0">'+['FL','FR','RL','RR'].map(k=>'<div style="background:#2c414b;border-radius:.24em;padding:.44em .65em">'+row('<small style="color:#8fead5">'+k+'</small>',lb(p.loads[k]))+'</div>').join('')+'</div>'+
   row('Front axle',p.front.toFixed(1)+'%')+row('Cross &nbsp; FR + RL',p.cross.toFixed(1)+'%'):'<p>'+(p.note||'Settle all four tires and weigh again for corner loads.')+'</p>'
  el.innerHTML=label+'<div style="color:#accaD1;font-size:.83em;margin:.3em 0">'+(p.occupied?'On pads with driver':'Workshop · driver out')+'</div>'+row('<strong style="font-size:1.48em">'+lb(p.kg)+' lb</strong>',p.kg.toFixed(1)+' kg')+grid+
   (Number.isFinite(p.delta)?'<div style="border-top:1px solid #55666b;color:#8fead5;margin-top:.6em;padding-top:.52em">'+row('Since last weigh-in',(p.delta>0?'+':'')+lb(p.delta)+' lb')+'</div>':'')
 })
 scope.$on('ShadetreeRace500',(_,p)=>race500(root,p))
 scope.$on('ShadetreeSupplies',(_,p)=>supplies(p))
 scope.$on('ShadetreeHands',(_,p)=>tools(p))
 scope.$on('ShadetreeGuide',()=>guide())
 const offer230=document.createElement('div')
 offer230.style.cssText='display:none;position:absolute;left:50%;top:9vh;transform:translateX(-50%);width:min(26em,34vw);padding:.8em 1em;background:#0d2028f5;border-top:3px solid #fbaf66;border-radius:6px;color:#edf4ef;pointer-events:none'
 root.appendChild(offer230)
 scope.$on('ShadetreeStage230',(_,card)=>{
  offer230.replaceChildren()
  offer230.style.display=card?'block':'none'
  if(!card)return
  function row(text,style=''){
   const el=document.createElement('div')
   el.style.cssText=style
   el.textContent=text
   offer230.appendChild(el)
   return el
  }
  const title='color:#ffbf77;font:700 .88em Consolas,monospace;letter-spacing:.06em'
  if(typeof card==='string'){
   row(card+' lane  ·  Stop before the beams to choose a pass.',title)
   return
  }
  row((card.night?'FRIDAY NIGHT AT ALDER':'ALDER DRAGWAY')+'   /   '+card.where,title)
  if(card.pending){
   row('Unfinished bracket heat. Ctrl Shift J records the withdrawal as a loss.')
   return
  }
  row(card.note,'margin:.4em 0')
  if(card.goal)row(card.goal,'margin:0 0 .5em;font-weight:700;color:#ffd9a8')
  if(card.talk)row('Wes: “'+card.talk+'”','margin:0 0 .6em;font-style:italic;color:#ffe3bd')
  const buttons=row('','display:flex;gap:.45em')
  function enter(text,mode,fee=0){
   const button=document.createElement('button')
   button.style.cssText='flex:1;padding:.48em .7em;font-weight:700;pointer-events:auto;border-radius:4px;text-align:center;'+(mode===1?'background:#ffb766;color:#0b1d23':'background:#26454f')
   button.textContent=text
   button.onclick=()=>window.bngApi.engineLua('if shadetree_strip then shadetree_strip.enter290('+mode+','+fee+') end')
   buttons.appendChild(button)
  }
  enter('Free pass',1)
  enter(card.record?'Rematch Wes':'Race Wes',19)
  const sub='font-size:.9em;color:#c1d4d7;margin-top:.35em'
  row((card.record||'Wes')+'   ·   '+card.car+'   ·   Free'+(card.bonus?'   ·   $'+card.bonus+' first win':''),sub)
  const c=card.challenge
  if(c&&Number.isInteger(c.id)&&c.id>=20&&c.id<=25&&Number.isInteger(c.fee)&&c.fee>=0){
   enter(c.name+(c.fee?' · $'+c.fee:' · Free'),c.id,c.fee)
   if(c.fee)row(c.name+' pays $'+c.purse+' to win. Entry charged at staging.',sub)
  }
  if(card.selected)row('Ctrl Shift J   ·   '+card.selected,sub)
 })
 scope.$on('ShadetreeStrip',(_,p)=>strip(p))
 scope.$on('$destroy',()=>document.getElementById('stg900-drag-mask')?.remove())
 scope.$on('ShadetreeRollers',(_,p)=>road(p))
 scope.$on('ShadetreeMeasure',(_,p)=>measure(p))
 scope.$on('ShadetreeLaunch120',(_,state)=>switches120(state))
 scope.$on('ShadetreeFluid130',(_,p)=>fluid130(p))
 scope.$on('ShadetreeVitals',(_,v)=>gauges(v))
}])

// Physical oil / coolant check. Non-modal, no cursor capture or menus.
let fluidExpiry130
function fluid130(p) {
 clearTimeout(fluidExpiry130)
 let panel=root.querySelector('#fluid130')
 if (!p || !['oil','coolant'].includes(p.kind) || !Number.isFinite(p.value)) {
   panel?.remove()
   return
 }
 if (!panel) {
   panel=document.createElement('div')
   panel.id='fluid130'
   panel.setAttribute('role','status')
   panel.style.cssText='pointer-events:none;position:absolute;top:6.5vh;left:50%;transform:translateX(-50%);width:min(28em,48vw);background:linear-gradient(135deg,#1d2b32f7,#0c171dfc);border:1px solid #79939b91;border-radius:.65em;box-shadow:0 1em 3em #0007;padding:.95em 1.2em 1.05em;font-feature-settings:"tnum"'
   root.appendChild(panel)
 }
 const oil=p.kind==='oil',max=oil?5:100,over=oil&&p.value>5.05,v=Math.max(0,Math.min(p.value,over?5.45:max)),full=v>=max-.005
 const color=oil?'#ffbf57':'#6bddf2',hot=!oil&&p.temp>=210,low=v<(oil?4:70),pour=p.mode==='pour',carry=p.mode==='carry'||p.mode==='stop'||p.mode==='full'
 const why=typeof p.issue==='string'?p.issue.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'):''
 const status=hot?'HOT':why?'CHECK':pour?'POURING':over?'OVER FULL':full?'FULL':low?'LOW':'TOP UP'
 const tone=hot||over||low&&!pour?'#ff8c71':full?'#70eac0':color
 const wet=Math.max(0,Math.round((v-3)*141))
 // 0.57: the stain itself carries the engine's condition. No words, only
 // colour, pale beads of emulsion and metal flecks that catch the light.
 const look=p.look&&typeof p.look==='object'?p.look:{}
 const unit=x=>Number.isFinite(x)?Math.max(0,Math.min(1,x)):0
 const tint=oil&&typeof look.tint==='string'&&/^#[0-9a-f]{6}$/i.test(look.tint)?look.tint:''
 const film=unit(look.film),glint=unit(look.glitter),sheen=unit(look.sheen)
 const marks=(n,f)=>Array.from({length:n},(_,i)=>f(i,((i*37)%97)/97,((i*61)%89)/89)).join('')
 const stain=!tint||!wet?'':
  marks(film>.05?Math.round(4+film*16):0,(i,a,b)=>`<ellipse cx="${(8+a*(wet-6)).toFixed(1)}" cy="${(27+b*18).toFixed(1)}" rx="${(2.2+b*2.6).toFixed(1)}" ry="1.6" fill="#f4e9d4" opacity="${(.3+.55*film).toFixed(2)}"/>`)+
  marks(glint>.05?Math.round(3+glint*26):0,(i,a,b)=>`<rect x="${(8+b*(wet-8)).toFixed(1)}" y="${(25+a*21).toFixed(1)}" width="1.8" height="1.8" transform="rotate(45 ${(9+b*(wet-8)).toFixed(1)} ${(26+a*21).toFixed(1)})" fill="${look.copper?'#ffb07a':'#eef6fa'}" opacity="${(.55+.45*glint).toFixed(2)}"/>`)
 const oilFill=tint?'url(#stgGaugeOil057)':'url(#stgGaugeOil)'
 const display=oil?
 `<svg viewBox="0 0 360 77" width="100%" style="display:block;margin:.18em 0 .32em">
  <defs>
   <linearGradient id="stgGaugeSteel" x2="0" y2="1"><stop stop-color="#e3ebed"/><stop offset=".22" stop-color="#a3b2b6"/><stop offset=".69" stop-color="#cadae3"/><stop offset="1" stop-color="#6a808d"/></linearGradient>
   <linearGradient id="stgGaugeOil" x2="0" y2="1"><stop stop-color="#ffe18b"/><stop offset=".16" stop-color="#ffb337"/><stop offset=".66" stop-color="#bf660b"/><stop offset="1" stop-color="#713809"/></linearGradient>
   ${tint?`<linearGradient id="stgGaugeOil057" x2="0" y2="1"><stop stop-color="${tint}" stop-opacity=".72"/><stop offset=".3" stop-color="${tint}"/><stop offset="1" stop-color="${tint}" stop-opacity=".9"/></linearGradient>`:''}
   <pattern id="stgGaugeHatch" width="12" height="12" patternUnits="userSpaceOnUse"><path d="M0 0L12 12M12 0L0 12" stroke="#192421" opacity=".47" stroke-width="1"/></pattern>
   <clipPath id="stgGaugeBlade"><path d="M20 22H321L339 28H370V44H339L321 50H20A14 14 0 0 1 20 22"/></clipPath>
  </defs>
  <g clip-path="url(#stgGaugeBlade)"><rect y="22" width="360" height="28" fill="url(#stgGaugeSteel)"/>
   <rect x="6" width="${wet}" y="22" height="28" fill="${oilFill}"/>${stain}
   <rect x="147" width="141" y="22" height="28" fill="url(#stgGaugeHatch)"/>
   <path d="M147 22V50M288 22V50" stroke="#334047" stroke-width="3"/>
   <path d="M8 26H321" stroke="#fff" opacity=".4" stroke-width="2"/>
   ${wet?'<rect x="'+(4+wet)+'" y="22" width="3" height="28" fill="#ffdb84"/>':''}</g>
   <g fill="#11232d" stroke="#e3ebed"><circle cx="147" cy="36" r="4"/><circle cx="288" cy="36" r="4"/></g>
   <g font-family="Consolas,monospace" font-weight="bold" font-size="12" fill="#bdcbd1" text-anchor="middle">
    <text x="147" y="15">ADD</text><text x="288" y="15">FULL</text>
    <path d="M147 55v5h41m59 0h41v-5" stroke="#6b848b" fill="none"/><text x="217.5" y="65">1 QT</text>
   </g>

 </svg>`:
 `<svg viewBox="0 0 360 62" width="100%" style="display:block;margin:.25em 0 .35em">
  <defs><linearGradient id="stgCoolant" x2="0" y2="1"><stop stop-color="#48d3e4"/><stop offset="1" stop-color="#007b9b"/></linearGradient></defs>
  <rect x="2" y="5" width="356" height="27" rx="5" fill="#060f14" stroke="#93acb4"/><rect x="5" y="8" height="21" width="${3.5*v}" rx="3" fill="url(#stgCoolant)"/>${sheen>.05&&v>0?`<rect x="5" y="8" height="5" width="${3.5*v}" rx="2" fill="#5a3b14" opacity="${(.25+.6*sheen).toFixed(2)}"/>`+marks(Math.round(2+sheen*8),(i,a,b)=>`<ellipse cx="${(9+a*(3.5*v-10)).toFixed(1)}" cy="${(12+b*4).toFixed(1)}" rx="${(3+b*5).toFixed(1)}" ry="1.4" fill="#2c1c08" opacity="${(.3+.5*sheen).toFixed(2)}"/>`):''}
  <path d="${Array.from({length:21},(_,i)=>'M'+(5+i*17.5)+' 5v'+(i%5?6:13)).join('')}" stroke="#cee9ef" stroke-width="1.3"/>
  <g font-family="Consolas,monospace" font-size="12" fill="#bdcbd1"><text x="2" y="52">EMPTY</text><text x="180" y="52" text-anchor="middle">50%</text><text x="358" y="52" text-anchor="end">FULL</text></g>
 </svg>`
 const where=p.moved?' where you left it.':' under the left bench.'
 const detail=hot?'Let the engine cool before filling.':why?why+(carry?'  ·  E on a clear surface sets the jug down.':''):pour?'E to pause. Pouring stops at full.':full?(carry?'E on a clear surface sets the jug down. Alt X returns it.':'No top-up needed.'):carry?'E at the funnel pours. E on a clear surface sets the jug down. Alt X returns it.':oil?
   'Add '+(5-v).toFixed(1)+' qt with the black jug'+where:'Take the blue coolant jug'+where
 panel.innerHTML=`<div style="display:flex;align-items:center;gap:.75em">
  <div style="flex:1"><small style="color:${color};font-weight:700;letter-spacing:.14em">${oil?(p.mode==='dipstick'?'OIL DIPSTICK':'ENGINE OIL'):'COOLANT LEVEL'}</small>
  <div style="font-size:1.52em;font-weight:750">${oil?(over?p.value:v).toFixed(1)+' qt':Math.round(v)+'%'} <span style="font-size:.63em;color:#b8ccd3;font-weight:500">${oil?'of 5 qt':Number.isFinite(p.temp)?Math.round(p.temp)+' °F':''}</span></div></div>
  <b style="font:700 .95em Consolas,monospace;letter-spacing:.08em;padding:.38em .65em;border-radius:.32em;color:${tone};background:${tone}1f">${status}</b></div>
  ${display}<div style="line-height:1.36;font-weight:500;color:#d9e6e9">${detail}</div>`
 fluidExpiry130=setTimeout(()=>panel.remove(),pour?1600:p.mode==='full'?1700:7000)
}
