export function welcome800(root,scope,safe){
 const host=document.createElement('div'),css=document.createElement('style')
 root.append(css,host);host.style.cssText="position:relative;z-index:9999"
 const img=n=>'/ui/modModules/shadetree12/welcome'+n+'.jpg'
 css.textContent=`
 #st8,#st8 *,.st8cta {box-sizing:border-box;font-family:"Segoe UI",sans-serif;line-height:1.25;text-transform:none;letter-spacing:normal}
 #st8,.st8cta{position:fixed;color:#fffaf0;pointer-events:auto;z-index:500;font-size:clamp(14px,2.1vh,32px)}
 #st8{inset:0;background:#071213;overflow:hidden;text-align:left}
 .st8cta{right:3vw;top:3vh;display:flex;gap:1em;align-items:center;font-weight:bold;cursor:pointer;background:#121d20ed;border:1px solid #ffffff49;padding:.68em 1.1em;border-left:4px solid #ffad48;box-shadow:0 5px 24px #0006}
 .st8cta:hover{background:#ad4921}
 #st8 .image,#st8 .fog{position:absolute;inset:0;background-size:cover;background-position:center}
 #st8 .image{animation:st8float 26s ease-in-out infinite alternate;filter:sepia(.08) saturate(1.02)}
 @keyframes st8float{from{transform:scale(1.06)}to{transform:scale(1.17) translate(-2%,1%)}}
 #st8 .fog{background:linear-gradient(90deg,#071014f2,#081215bd 25%,#0b131510 66%),linear-gradient(0deg,#071214e8,transparent 48%,#0b17184d)}
 #st8 .wrap{position:absolute;inset:6.5vh 6vw;display:flex;flex-direction:column;justify-content:space-between}
 #st8 header,#st8 footer,#st8 .spread{display:flex;justify-content:space-between;align-items:center}
 #st8 small,#st8 label,#st8 .tag,.st8cta small{font:bold .78em Consolas,monospace;letter-spacing:.13em;text-transform:uppercase;color:#ffd397}
 #st8 h1,#st8 h2{color:#fff7e1;font:italic 1000 min(9vw,13vh)/.92 Arial,sans-serif;letter-spacing:-.075em;transform:skew(-5deg);margin:0 0 .14em 0}
 #st8 h2{font-size:3.1em;letter-spacing:-.05em}
 #st8 .stripe{display:inline-block;width:3.8em;height:.82em;background:linear-gradient(90deg,#e45030 30%,transparent 30% 35%,#ff8733 35% 65%,transparent 65% 70%,#ffc453 70%);transform:skew(-22deg);margin-right:1em}
 #st8 .sub{font-weight:700;letter-spacing:.46em;font-size:1.05em}
 #st8 button,#st8 input,#st8 select{font-size:1em;cursor:pointer;padding:.68em .95em;min-height:2.5em;color:#fffaf1;background:#152427ed;border:1px solid #91b2b345;text-align:left;border-radius:.16em;outline-offset:-2px}
 #st8 button{font-weight:600}
 #st8 button:hover,#st8 button:focus-visible,#st8 .go{background:#ffb458;color:#101d21;border-color:#ffb458}
 #st8 .go:hover{background:#ffda97}
 #st8 button:disabled{pointer-events:none;opacity:.45}
 #st8 nav{display:grid;gap:.32em;width:min(33vw,24em);margin:5vh 0 0}
 #st8 nav button{font-size:1.14em;display:flex;justify-content:space-between;align-items:center}
 #st8 p{font-size:1em;line-height:1.5;margin:.6em 0;color:#d7e1d9}
 #st8 .board{display:grid;grid-template-columns:1fr 1.2fr;gap:2em;height:66vh}
 #st8 .scroll{overflow:auto;display:flex;gap:.45em;flex-direction:column;padding-right:.35em}
 #st8 .scroll button{display:flex;align-items:center;gap:1em;flex:none}
 #st8 .panel{padding:1.6em;background:#0e1d20f7;border:1px solid #accfc930;overflow:auto}
 #st8 .fields{display:grid;grid-template-columns:1fr 1fr;gap:1em;margin:1.3em 0}
 #st8 label{display:block;margin-bottom:.4em}
 #st8 input,#st8 select{width:100%;background:#091619}
 #st8 input{cursor:text;user-select:text;-webkit-user-select:text}
 #st8 input:focus{outline:2px solid #ffb45b}
 #st8 .help230{grid-column:1/-1}
 #st8 .levels230{display:flex;gap:.43em}
 #st8 .levels230 button{flex:1;min-width:0;display:block;font-size:.91em;padding:.62em .7em}
 #st8 .levels230 button[aria-pressed=true]{border-color:#ffbb71;background:#452f1d;color:#ffce93;box-shadow:inset 0 -3px #ffb45b}
 #st8 .levels230 span{display:block;font-size:.82em;margin-top:.25em;color:#cedbda}
 #st8 .thumb{width:6.4em;height:3.65em;border-radius:.12em;object-fit:cover}
 #st8 .err{color:#ffcc83;background:#621e12;padding:.4em}
#st8.phone,#st8.wheel{background:linear-gradient(90deg,transparent 35%,#050c1261)}
 #st8 .case{display:flex;flex-direction:column;position:absolute;bottom:4vh;right:5vw;height:81vh;width:39vh;color:white;font-size:1.77vh;border-radius:4.5vh;padding:1vh 1.6vh;background:radial-gradient(ellipse at 95% 10%,#c06a3eaa,transparent 55%),linear-gradient(155deg,#466774,#122335 49%,#071728);border:.85vh solid #10171a;box-shadow:0 0 0 2px #616b70,0 1.5em 4em #0009}
 #st8 .case button{border:0;background:transparent;padding:.62em;text-align:center;color:white}
 #st8 .screen{flex:1;overflow:auto;display:flex;flex-direction:column;gap:.55em;padding:.5em 0}
 #st8 .screen button{background:#294451;text-align:left;flex-shrink:0}
 #st8 .case button:hover{background:#386b82}
 #st8 .apps{display:grid;grid-template-columns:repeat(3,1fr);gap:2.4vh 0}
 #st8 .apps button{padding:.25em 0;text-align:center;background:transparent;font-size:.89em}
 #st8 .apps i{display:grid;place-items:center;margin:0 auto .5em;font:600 3.5vh Segoe UI;border-radius:1.65vh;height:7.1vh;width:7.1vh;box-shadow:inset 0 1px 0 #fff5,0 .35em .7em #0003}
 #st8 .msg{padding:1em;border-radius:.85em;background:#0b1928d6;white-space:pre-line}
 #st8 .msg p{font-size:.97em;overflow-wrap:anywhere}
 #st8 .list180{display:grid;gap:.3em;margin:.5em 0}
 #st8 .screen .list180 button{display:grid;grid-template-columns:1.3em 1fr auto;gap:.7em;align-items:center;padding:.36em .65em;min-height:2.6em;border-radius:.5em;border:1px solid transparent}
 #st8 .list180 i{width:1.25em;height:1.25em;border:2px solid #9fb8c1;border-radius:.25em;display:grid;place-items:center;font:900 1em/1 Segoe UI}
 #st8 .list180 [aria-checked=true]{background:#254946;border-color:#72ccb2}
 #st8 .list180 [aria-checked=true] i{background:#72ccb2;border-color:#72ccb2;color:#0b1928}
 #st8 .list180 [aria-checked=true] i:before{content:"✓"}
 #st8 .list180 em{display:block;font-style:normal;font-weight:500;font-size:.88em;color:#b7cbd1;margin-top:.12em}
 #st8 .list180 button:disabled{opacity:.85;background:#1a2b36}
 #st8 .list180 button:disabled i{visibility:hidden}
 #st8 .case .shane180 button:focus-visible{background:#386b82;outline:2px solid #ffb458;color:#fff}
 #st8 .case .shane180 .no180{color:#ffc58c}
 #st8 .shane180 p{margin:.35em 0;line-height:1.35}
 #st8 .foot180{position:sticky;bottom:-.5em;background:#0b1928;margin:0 -1em -1em;padding:.1em 1em .85em;border-radius:0 0 .85em .85em}
 #st8 .sum180{display:flex;justify-content:space-between;border-top:1px solid #ffffff2e;padding:.6em .2em;font-size:1.08em}
 #st8 .screen .shane180>button,#st8 .screen .foot180 button{width:100%;text-align:center;background:#ffb458;color:#101d21;border-radius:.5em}
 #st8.board100{background:#05101899;display:grid;place-items:center}
 #st8 .clip100{position:relative;height:94vh;width:72vh;box-sizing:border-box;padding:7.6vh 3.2vh 2.6vh;border-radius:1vh;background:linear-gradient(100deg,#6d4630,#5b3825 60%,#4d2f1f);box-shadow:0 2vh 6vh #000b,inset 0 0 0 .2vh #8a5f45}
 #st8 .clip100:before{content:"";position:absolute;z-index:2;left:50%;top:1.6vh;width:28vh;height:6.6vh;margin-left:-14vh;border-radius:.6vh;background:linear-gradient(#e4e7ea,#969ca4 45%,#c6cbd0 52%,#7f858d);box-shadow:0 .5vh 1vh #0007}
 #st8 .paper100{height:100%;box-sizing:border-box;overflow:auto;padding:2.2vh 2.6vh 1vh;color:#1c2c68;font:2vh/2.95vh "Segoe Print","Comic Sans MS",cursive;background:#f6f3e8 repeating-linear-gradient(transparent 0 2.8vh,#c4d0d8 2.8vh 2.95vh) 0 2.2vh local;box-shadow:.4vh .4vh 0 #dedacb,0 .6vh 1.4vh #0006}
 #st8 .paper100 .row,#st8 .paper100 .row *,#st8 .paper100 textarea{font-family:"Segoe Print","Comic Sans MS",cursive}
 #st8 .paper100 .row{display:flex;gap:1vh;height:2.95vh;white-space:nowrap}
 #st8 .paper100 .row span:first-child{overflow:hidden;text-overflow:ellipsis}
 #st8 .paper100 .row em{margin-left:auto;font-style:normal;font-size:.82em;color:#7a7a80}
 #st8 .paper100 .read span:first-child{flex:0 0 19vh}
 #st8 .paper100 .read span:nth-child(2){overflow:hidden;text-overflow:ellipsis}
 #st8 .paper100 .head{height:2.95vh;background:#deddd2;color:#46464a;font:700 1.55vh/2.95vh Consolas,monospace;padding:0 .8vh}
 #st8 .paper100 .two{columns:2;column-gap:2.4vh}
 #st8 .paper100 .two .row{break-inside:avoid;font-size:.8em}
 #st8 .paper100 .faint{color:#8b8b90}
 #st8 .paper100 textarea{display:block;width:100%;height:14.75vh;box-sizing:border-box;margin:0;padding:0 .4vh;border:0;outline:0;resize:none;overflow:auto;background:transparent;color:#28282c;font:inherit;line-height:2.95vh;caret-color:#28282c}
 #st8 .paper100 textarea:focus{background:#fff9}
 #st8.wheel{z-index:11000;background:#05132070;display:grid;place-items:center}
 #st8 .kit112{width:min(58em,93vw);max-height:92vh;overflow:auto;background:#122126fa;color:#f3eee3;box-shadow:0 1em 4em #0008;border:1px solid #465357;border-radius:.85em;font-size:clamp(12px,min(1.38vw,2.02vh),26px)}
 #st8 .kit112 header,#st8 .kit112 footer,#st8 .kitChoices{display:flex;align-items:center;gap:.5em;flex-wrap:wrap}
 #st8 .kit112 header,#st8 .kit112 footer{background:#0c181d;padding:1em 1.45em}
 #st8 .kit112 header b{font:italic 900 1.32em Arial;letter-spacing:-.035em;margin-right:auto}
 #st8 .kit112 footer{font-size:.9em;gap:1.5em;color:#bad0d1}
 #st8 .kit112 footer b{color:#ffbc70}
 #st8 .kit112 button{background:#23353b;color:#f1f3ed;padding:.72em .9em;border:1px solid #384a4f;border-radius:.42em;line-height:1.16;text-align:left;cursor:pointer;letter-spacing:0;font-size:1em}
 #st8 .kit112 button:hover,#st8 .kit112 button:focus-visible{border-color:#ffbd79;background:#35484b}
 #st8 .kit112 button.chosen{background:#254946;border-color:#72ccb2;color:#b9ffe1}
 #st8 .kit112 button.confirm{background:#ffb45b;color:#162226;border-color:transparent;text-align:center;font-weight:800}
 #st8 .kit112 button.confirm:hover{background:#ffd18f}
 #st8 .view140{display:grid;grid-template-columns:repeat(4,1fr);gap:.55em;padding:.85em 1.35em;background:#0e1c22;border-top:1px solid #304046;border-bottom:1px solid #304046}
 #st8 .view140 button{display:grid;grid-template-columns:1.55em 1fr;gap:.2em .48em;align-items:center;padding:.56em .63em;background:#16292f}
 #st8 .view140 button svg{grid-row:span 2;width:1.46em;height:1.46em;color:#92a9b1}
 #st8 .view140 button b{font-size:.96em;font-weight:700;white-space:nowrap}
 #st8 .view140 button span{color:#a1bac1;font:700 .79em/1.12 Consolas,monospace;text-transform:uppercase;letter-spacing:.045em}
 #st8 .view140 button.chosen span,#st8 .view140 button.chosen svg{color:#80e4cd}
 #st8 .kitGrid{display:grid;grid-template-columns:1fr 1.45fr;gap:1.5em;padding:1.35em}
 #st8 .kitList{display:flex;flex-direction:column;gap:.32em}
 #st8 .kitGrid small{display:block;margin:.3em 0 .55em}
 #st8 .kit112 .kitPane{display:flex;flex-direction:column;gap:.85em;min-width:0}
 #st8 .kit112 .kitPane strong{font-size:1.4em;color:#fff}
 #st8 .kitPane p{margin:0;line-height:1.4;color:#a6bdc1}
 #st8 .kit112 .kitChoices button{min-width:3.2em;padding:.59em .68em;text-align:center}
 #st8 .kitActions{display:grid;grid-template-columns:repeat(3,1fr);gap:.52em;padding:1em 1.4em 0}
 #st8 .kitActions button{padding:.52em .83em}
 #st8 .kit112 .kitList button span{float:right;color:#92cfc0;font-size:.82em}

 #st8 .ring{width:63vh;height:63vh;border-radius:50%;border:1.3vh solid #b3bcb974;background:radial-gradient(#09181ced 38%,#142327b3);display:grid;place-items:center}
 #st8.wheel>button{position:absolute;width:23vh;min-height:7vh;transform:translate(-50%,-50%);background:#101d22f7;font-size:1.92vh;text-align:center;border-radius:1vh}
 #st8.wheel>button:hover{background:#b93f24;color:white}
 #st8 header,#st8 footer{background:none;padding:0;border:0;min-height:2.5em}
 #st8 nav{display:flex;align-items:stretch;flex-direction:column;overflow:visible;padding:0;border:0;background:none;grid-auto-flow:row}
 #st8 nav button{width:100%;min-height:2.28em;padding:.46em .95em}
 #st8 .board .scroll{min-height:0}
 #st8 .board.options111{grid-template-columns:minmax(0, .85fr) minmax(0,1.8fr);gap:1.4em}
 #st8 .options111 button{display:flex;align-items:center;justify-content:space-between;gap:.3em;font-weight:600}
 #st8 .options111 button b{font:700 .78em monospace;text-transform:uppercase;color:#b7c1c3}
 #st8 .options111 button .isOn{color:#8beaca}
 #st8 .keys111{display:grid;grid-template-columns:1fr 1fr;column-gap:2.15em;padding:1.5em 1.8em;align-content:space-between}
 #st8 .keyGroup+.keyGroup{margin-top:1.4em}
 #st8 .keyGroup small{display:block;margin-bottom:.5em;color:#ffbb71}
 #st8 .keyGroup div{display:flex;align-items:center;justify-content:space-between;gap:.64em;min-height:2.4em;border-bottom:1px solid #bedbda22;font-size:.94em}
 #st8 .keyGroup kbd{display:inline-block;white-space:nowrap;color:#fff3db;font:700 .9em Consolas,monospace;background:#26383e;border:1px solid #516267;border-bottom-width:2px;border-radius:.22em;padding:.12em .46em}
 #st8 .keys111 .default111{grid-column:1/-1;color:#b4c6c9;margin-top:1.25em}
 #st8 .options111 .tip111{border-left:3px solid #ffaf56;background:#0e1d20e8;padding:.85em 1em;margin-top:.45em}
 #st8 .tip111 p,#st8 .options111 .remap111{margin:.45em 0;font-size:.86em;line-height:1.36}
 @media(max-aspect-ratio: 3/2){#st8 .board.options111{font-size:1.65vh;gap:1em}#st8 .keys111{column-gap:1em;padding:1em}}
 @media(max-aspect-ratio: 6/5){#st8 .board.options111{grid-template-columns:1fr 1.4fr}#st8 .keys111{display:block}#st8 .keys111>div+div{margin-top:1em}}
 #st8 .recent{position:absolute;display:flex;gap:1.1em;align-items:center;right:0;bottom:1vh;border-right:3px solid #ffae4c;padding:.78em 1.45em .78em .78em;background:#091416e0;max-width:42vw}
 #st8 .recent strong,#st8 .recent span{display:block;margin:.16em 0;white-space:nowrap;max-width:21vw;overflow:hidden;text-overflow:ellipsis}
 #st8 .recent strong{font-size:1.2em}
 #st8 .recent span{color:#cbd6d5}
 @media(max-aspect-ratio:4/3){#st8 .recent img{display:none}#st8 .board{gap:1em;grid-template-columns:1fr 1.55fr}#st8 h2{font-size:2.45em}}
 @media(max-height:625px){#st8 nav{margin-top:2.6vh}#st8 nav button{min-height:2.1em;padding:.3em .8em}#st8 h1{font-size:10.8vh}}
 
 `
 let typing230=false
 let p={},page='',form={},busy=false,crew={},crewTab='join'
 const cmd=(a,t={})=>window.bngApi.engineLua("if shadetree_mode800 then shadetree_mode800.action('"+a+"',jsonDecode("+JSON.stringify(JSON.stringify(t))+")) end")
 const launch=()=>{music(true);window.bngApi.engineLua("if shadetree_mode800 then shadetree_mode800.menu() end")}
 scope.$on('MainMenuButtons',(_,add)=>add({title:"Shadetree",iconId:"garage",action:launch}))
 const btn=(a,s,on=false,extra="")=>'<button data-s8="'+a+'" class="'+(on?'go':'')+'" '+extra+'>'+s+'</button>'
 // Starts offered under New game, in order. The rest still load from saves; add an id to bring one back.
 const STARTS113=[10,5]
 // Sandbox is From Scratch with a fortune. It saves as a normal From Scratch garage.
 const SANDBOX114={name:'Sandbox',kind:'Play with everything',defaultCash:500000,description:'Start from scratch with $500,000. Buy whatever parts and tools you like, and build whatever you want.'}
 const starts114=()=>{const rows=STARTS113.map(id=>list(p.stories).find(t=>t.id===id)).filter(Boolean),base=rows.find(t=>t.id===10);return base?[...rows,{...base,...SANDBOX114,key:'sand'}]:rows}
 const DISCORD112='https://discord.gg/3tEN8eZKkC'
 // BeamNG only opens its own site, Steam and YouTube, so hand over the link.
 let copied117=false
 const list=x=>Array.isArray(x)?x:[]
 const pics=[0,1,3,4,2,9,5,6,9,0,10]
 const story=()=>form.sand?starts114().find(s=>s.key):list(p.stories).find(s=>s.id===form.story)||{}
let musicCtx,track,beat=0
 function music(on){
  if(!on||!pref('music')){clearInterval(track);track=null;musicCtx?.suspend().catch(()=>{});return}
  try{
   if(navigator.userActivation&&!navigator.userActivation.hasBeenActive)return
   if(!musicCtx)musicCtx=new AudioContext()
   musicCtx.resume().catch(()=>{})
   if(track)return
   track=setInterval(()=>{
    if(musicCtx.state!=="running")return
    const c=musicCtx,t=c.currentTime
    const n=beat++%64,base=[38,34,29,36][Math.floor(n/16)],off=[0,12,19,24,7,15,22,19,0,12,19,27,7,19,24,19][n%16]
    const sem=base+off+((base!==38&&[15,27].includes(off))?1:0)
    const osc=c.createOscillator(),gain=c.createGain()
    osc.type='triangle';osc.frequency.value=440*Math.pow(2,(sem-69)/12)
    gain.gain.setValueAtTime(.0001,t);gain.gain.exponentialRampToValueAtTime(n%4?.019:.038,t+.018);gain.gain.exponentialRampToValueAtTime(.0001,t+1.5)
    osc.connect(gain);gain.connect(c.destination);osc.start(t);osc.stop(t+1.6)
   },248)
  }catch{}
 }
 let hudState='off'
 const hud=document.createElement('style')
 document.head.appendChild(hud)
 function updateHUD(){hud.textContent=hudState==='foot'&&pref('clean')?'.ui-apps-overlay,.ui-app-host,.minimap-container-wrapper{visibility:hidden!important}':'';window.bngApi.engineLua('if shadetree_workshop then shadetree_workshop.cleanMap119('+(hudState==='foot'&&pref('clean'))+') end')}
 // The map app sends its place on screen again after a resize.
 scope.$on('ShadetreeMap119',()=>window.dispatchEvent(new Event('resize')))
 scope.$on('ShadetreeHUD800',(_,v)=>{hudState=v;updateHUD()})
 const levels210=['Guided','Standard','Experienced'],names210=['Apprentice','Shadetree','Experienced']
 const defaults210=()=>{try{const i=Number(localStorage.getItem('shadetree.default210'));return [1,2,3].includes(i)?i:0}catch{return 0}}
 const initialHelp=()=>defaults210()||2
 const guidance=()=>p.save?names210[levels210.indexOf(assist())]:names210[defaults210()-1]||'Shadetree'
 const assist=()=>{try{
  const a=localStorage.getItem('shadetree.assist155')
  if(a==='Expert')return 'Experienced'
  if(['Guided','Standard','Experienced'].includes(a))return a
  return localStorage.getItem('shadetree.hints')==='on'?'Guided':'Standard'
 }catch{return 'Standard'}}
 const pref=k=>k==='hints'?assist()==='Guided':basePref(k)
 const basePref=k=>{try{return localStorage.getItem('shadetree.'+k)!=='off'}catch{return true}}
 function jobMarkers(on) {
  window.bngApi.engineLua('if shadetree_story800 and shadetree_story800.hints150 then shadetree_story800.hints150('+!!on+') end')
 }
 function level210(i){
  const next=levels210[i-1]
  if(!next)return
  try{localStorage.setItem('shadetree.assist155',next);localStorage.setItem('shadetree.hints',next==='Guided'?'on':'off')}catch{}
  jobMarkers(false);task.style.display='none'
  window.dispatchEvent(new Event('shadetree-assist'))
 }
 scope.$on('ShadetreeLevel210',(_,i)=>{level210(+i);if(page==='settings')draw(page)})
 const toggle=k=>{
  if(k==='hints'){
   if(p.save){const i=(levels210.indexOf(assist())+1)%3+1;cmd('guidance',{i});level210(i)}
   else try{localStorage.setItem('shadetree.default210',initialHelp()%3+1)}catch{}
   return
  }
  try{localStorage.setItem('shadetree.'+k,pref(k)?'off':'on')}catch{}}
 // A small work order follows the physical build. Pause and Notebook
 // remain available when control reminders are off.
 const task=document.createElement('div')
 task.style.cssText='position:fixed;left:2.4vw;top:5.2vh;max-width:26em;width:26vw;z-index:420;pointer-events:none;text-align:left;color:#fffaf1;background:linear-gradient(102deg,#0b1b20f7,#10262fed);box-shadow:0 .3em 1em #0003;border-radius:.4em;border-left:3px solid #efaa52;padding:.85em 1em;font:500 clamp(13px,1.7vh,26px)/1.36 Segoe UI,sans-serif;display:none'
 root.append(task)
 scope.$on('ShadetreeJob130',(_,g)=>{
  jobMarkers(g&&pref('hints'))
  if(!g||(!g.notes142&&!pref('hints')&&!(assist()==='Standard'&&(g.transfer170||g.intro142)))){task.style.display='none';return}
  task.innerHTML='<div style="color:#ffc072;letter-spacing:.12em;text-transform:uppercase;font-size:.81em;font-weight:700">'+safe(g.title)+'</div>'+
   '<div style="font-size:1.1em;font-weight:650;margin:.27em 0">'+safe(g.objective)+'</div>'+
   '<div style="color:#bed0d3;font-size:.94em">'+safe(g.tip)+'</div>'+
   (g.progress?'<div style="color:#84ead0;font-size:.91em;margin-top:.6em;display:flex;align-items:center;gap:1em"><b>'+safe(g.progress)+'</b><span style="height:4px;flex:1;background:#415359"><i style="display:block;height:100%;background:#84ead0;width:'+Math.round(100*parseInt(g.progress)/parseInt(g.progress.split(' of ')[1]))+'%"></i></span></div>':'')+
   (g.bearing&&pref('hints')?'<div style="padding-top:.51em;border-top:1px solid #ffffff2e;margin-top:.52em;white-space:pre;color:#94eed5;font-weight:650;font-size:.91em">'+safe(g.bearing)+'</div>':'')
  task.style.display='block'
 })
 // 0.99: all keys on one screen. Click-through, so keys can be tried behind it.
 const sheet=document.createElement('div')
 root.append(sheet)
 scope.$on('ShadetreeKeys099',(_,k)=>{
  if(!k){sheet.innerHTML='';return}
  const block=g=>'<section class="'+(g.id===k.where||g.id==='any'?'':'dim')+'"><h3>'+safe(g.name)+'</h3>'+list(g.rows).map(([a,b])=>'<div><kbd>'+safe(a)+'</kbd><span>'+safe(b)+'</span></div>').join('')+'</section>'
  const gs=list(k.groups)
  sheet.innerHTML='<style>#keys099{position:fixed;inset:0;z-index:10900;pointer-events:none;display:flex;align-items:center;justify-content:center;font:500 clamp(12px,1.85vh,30px)/1.3 Segoe UI,sans-serif;color:#f4f2ea}'+
   '#keys099 .sheet099{background:#0b181df2;border:1px solid #4b5f65;border-top:.25em solid #ffae52;border-radius:.6em;padding:1.3em 1.7em 1.5em;box-sizing:border-box;width:min(92vw,84em);box-shadow:0 1em 3em #000a}'+
   '#keys099 header{display:flex;justify-content:space-between;align-items:baseline;margin-bottom:1em}#keys099 header b{font-size:1.55em}'+
   '#keys099 .cols{display:grid;grid-template-columns:repeat(3,1fr);gap:0 1.9em}#keys099 section{margin-bottom:1.1em}#keys099 section.dim{opacity:.62}'+
   '#keys099 h3{margin:0 0 .3em;font-size:1em;color:#ffbd74;font-weight:700}'+
   '#keys099 section div{display:grid;grid-template-columns:8.6em 1fr;gap:.75em;align-items:center;padding:.3em 0;border-bottom:1px solid #ffffff17}'+
   '#keys099 kbd{justify-self:start;font:700 .9em Consolas,monospace;color:#fff3db;background:#26383e;border:1px solid #5b6f75;border-bottom-width:2px;border-radius:.25em;padding:.14em .45em;white-space:nowrap}</style>'+
   '<div id="keys099"><div class="sheet099"><header><b>All keys</b><span><kbd>'+safe(k.close)+'</kbd> &nbsp; Close</span></header><div class="cols"><div>'+gs.slice(0,1).map(block).join('')+gs.slice(4,5).map(block).join('')+'</div><div>'+gs.slice(1,2).map(block).join('')+gs.slice(3,4).map(block).join('')+'</div><div>'+gs.slice(2,3).map(block).join('')+'<p style="color:#b4c6c9;margin:.4em 0 0">Change any key in BeamNG Options, Controls. Search for Shadetree.</p></div></div></div></div>'
 })
 const places=['Home garage','Spearleaf U-Pull · inspect & pull','Bore & Stroke · machine work','Alder dragway','Harbour parking',"Jerry’s yard",'Jefferson Motors','Belasco Auto',"Rich’s lot",'Alder Auto Parts · same-day pickup']
 const route=()=>[0,9,1,2,3,4,5,6,7,8].map(i=>btn('gps-'+i,safe(places[i])+' &nbsp; ↗')).join('')
 let pending=''
 // The one message box. A newer message with the same key replaces the older
 // one, three lines at most, each with its own time.
 const toast=document.createElement('div'),lines193=[]
 toast.role='status'
 root.append(toast)
 function show193(){
   const small=lines193.length===1&&lines193[0].text==='Autosaved'
   toast.style.cssText=!lines193.length?'display:none':"position:fixed;top:7vh;left:50%;transform:translateX(-50%);z-index:11000;pointer-events:none;max-width:46vw;background:#101b20f5;color:#fff;border:1px solid #617780;border-top:.18em solid #ffaf58;border-radius:.5em;padding:.7em 1.1em;box-shadow:0 .55em 1.7em #0005;text-align:center;overflow-wrap:anywhere;font:600 2.1vh/1.45 Segoe UI"
   if(small)Object.assign(toast.style,{top:'2vh',right:'2vw',left:'auto',transform:'none',padding:'.38em .85em',fontSize:'1.7vh'})
   toast.innerHTML=lines193.map(l=>'<div style="white-space:pre-wrap">'+safe(l.text)+'</div>').join('')
 }
 function drop193(l){clearTimeout(l.timer);const i=lines193.indexOf(l);if(i>=0)lines193.splice(i,1)}
 function note(m){
   const text=String(m&&typeof m==='object'?m.text??'':m??'')
   if(!text)return
   const key=m&&typeof m==='object'&&m.key||'',auto=text==='Autosaved'
   const old=lines193.find(l=>l.text===text||key&&l.key===key)
   const line=old||{}
   if(old)clearTimeout(old.timer);else lines193.push(line)
   line.text=text;line.key=key
   while(lines193.length>3)drop193(lines193[0])
   const seconds=Number(m&&m.time)||0
   line.timer=setTimeout(()=>{drop193(line);show193()},auto?1250:Math.min(12000,Math.max(3650,seconds*1000)))
   show193()
 }
 scope.$on('ShadetreeNote800',(_,s)=>note(s))
 host.addEventListener('error',e=>{if(e.target.dataset?.fallback){e.target.src=e.target.dataset.fallback;delete e.target.dataset.fallback}},true)
 function more(v){
  if(v==='settings'){
   const group=(title,items)=>'<div class="keyGroup"><small>'+title+'</small>'+items.map(([key,text])=>'<div><span>'+text+'</span><kbd>'+key+'</kbd></div>').join('')+'</div>'
   const switches=['music','motion','hints','clean','captions'].map((k,i)=>btn('opt-'+k,['Title music','Background motion',p.save?'Workshop help':'Default help for new saves','Clean HUD on foot','Sound captions'][i]+'<b class="'+(pref(k)?'isOn':'')+'">'+(k==='hints'?guidance():pref(k)?'On':'Off')+'</b>')).join('')
   return '<div class="board options111"><div class="scroll"><small>Preferences</small>'+switches+
    '<div class="tip111"><small>'+guidance()+' assistance</small><p>'+({'By story':'From Scratch starts with step-by-step guidance. Other starts offer occasional tips.',Apprentice:'Next job, tool sizes and markers. Click Workshop help for fewer hints.',Shadetree:'Show controls as you aim and the next step when lifting an engine.',Experienced:'No job card or hover text. Use Inspect for a closer look.'})[guidance()]+'</p><p>Q leans over the engine. Tab opens tools, lighting, camera height and zoom.</p><p>Choose Mouse look to turn without holding a button. With default bindings, left click handles parts and right click puts them down. Esc frees the cursor.</p></div>'+
    '<p class="remap111">To rebind, search for Shadetree in BeamNG Options → Controls.</p></div><div class="panel keys111"><div>'+
    group('01 &nbsp; / &nbsp; Start here',[['Tab','Tools, size & view'],['F1','All keys'],['E','Use, fit or place'],['Scroll ↓ ↑','Loosen / tighten'],['Esc','Back or pause']])+
    group('02 &nbsp; / &nbsp; Around the garage',[['F','Enter or exit car'],['Scroll','Turn held part'],['G','Set down or put back'],['Shift P','Phone']])+'</div><div>'+
    group('Optional &nbsp; / &nbsp; Tools',[['Alt C','Spanner'],['Alt Scroll','Change size'],['Alt H','Empty hands'],['Alt V','Torque wrench'],['Alt N  M','Set torque']])+
    group('Optional &nbsp; / &nbsp; View',[['Q / Alt J','Lean in or out'],['Alt G','Toggle mouse look'],['Alt I','Hold to inspect']])+'</div><small class="default111">On foot &nbsp; / &nbsp; Default controls</small></div></div>'
  }
  if(v==='route')return '<div class="panel scroll">'+route()+'</div>'
  if(v==='recover')return '<div class="panel" style="width:38em"><h2>Stuck?</h2><p>Use the phone for roadside transport. Emergency recovery returns a stopped project to the garage and keeps existing damage. Use this only if the vehicle is trapped.</p>'+btn("confirm-recover","Recover project",true)+'</div>'
  if(v==='confirm')return '<div class="panel" style="width:35em"><h2>Restore backup?</h2><p>The older checkpoint will become your active save. Your current progress will remain in the rotation until later saves replace it.</p>'+btn("do-restore","Restore checkpoint",true)+'</div>'
  return ''
 }
 function extra(k){
  if(k.startsWith('letter-'))return cmd('letter184',{i:+k.slice(7)})
  if(k.startsWith('gps-'))return cmd('route',{i:+k.slice(4)})
  if(k.startsWith('import-')){let id=+k.slice(7);return cmd("create",{story:id,import:true,name:"Imported "+p.stories[id-1].name})}
  if(k.startsWith('restore-')){pending=k.slice(8);return draw("confirm")}
  if(k==="do-restore"){if(!pending)return;const id=pending;pending=null;return cmd("restore",{id})}
  if(k.startsWith('opt-')){toggle(k.slice(4));if(k==='opt-captions')window.bngApi.engineLua('if shadetree_radio900 then shadetree_radio900.setCaptions('+pref('captions')+') end');updateHUD();music(page==='settings'&&!p.save);return draw('settings')}
  if(k==='confirm-recover')return cmd('recover')
  if(k.startsWith('fix180-'))return tick180(k.slice(7))
  if(k==='frame410'){const pick=[...ticks180];ticks180=new Set();return cmd(k,{list:pick})}
  if(k==='enter'||k==='resume'||k==='dismiss')return cmd('resume')
  if(['save','quit','tow','ride410','return410','wreck410','photo','scrap184'].includes(k))return cmd(k)
  draw(k)
 }
 // Shane's price list. Ticks stay while the phone is open. The game prices
 // the same lines again before it takes any money.
 let ticks180=new Set()
 const money180=n=>'$'+Number(n||0).toLocaleString('en-US')
 function shane180(w){
  const head=t=>'<div class="msg shane180"><b>Shane’s Frames</b><p>'+safe(t)+'</p>'
  if(w.action)return head(w.text)+btn('frame410',safe(w.action),true)+'</div>'
  const rows=list(w.rows)
  if(!rows.length)return head(w.text)+'</div>'
  ticks180=new Set([...ticks180].filter(id=>rows.some(r=>r.id===id&&r.price!=null&&!r.no&&!w.why)))
  const total=rows.reduce((n,r)=>n+(ticks180.has(r.id)?Number(r.price):0),0),short=!w.free&&total>Number(w.cash),n=ticks180.size
  return head(w.text)+(w.note?'<p>'+safe(w.note)+'</p>':'')+(w.why?'<p class="no180">'+safe(w.why)+'</p>':'')+'<div class="list180" role="group" aria-label="Straighten">'+rows.map(r=>{
   const on=ticks180.has(r.id),off=!!(r.no||w.why||r.price==null)
   return btn('fix180-'+safe(r.id),'<i aria-hidden="true"></i><span>'+safe(r.name)+'<em>'+safe(r.word)+(r.loose?' · off the car':'')+'</em>'+(r.no?'<em class="no180">'+safe(r.no)+'</em>':'')+'</span><b>'+(r.price==null?'':w.free?'Free':money180(r.price))+'</b>',false,'role="checkbox" aria-checked="'+on+'"'+(off?' disabled':''))
  }).join('')+'</div><div class="foot180"><div class="sum180"><span>Total</span><b>'+(w.free?'Free':money180(total))+'</b></div>'+(short?'<p class="no180">You have '+money180(w.cash)+'.</p>':'')+
  btn('frame410',n?'Straighten '+n+(n>1?' items':' item'):'Tick something first',true,n&&!short?'':'disabled')+'</div></div>'
 }
 function tick180(id){
  if(!ticks180.delete(id))ticks180.add(id)
  const y=host.querySelector('.screen')?.scrollTop||0
  phone('tow')
  const s=host.querySelector('.screen');if(s)s.scrollTop=y
  host.querySelector('[data-s8="fix180-'+id+'"]')?.focus({preventScroll:true})
 }
 host.addEventListener('keydown',e=>{
  if(!['ArrowDown','ArrowUp'].includes(e.key)||!e.target.closest?.('.shane180'))return
  const all=[...host.querySelectorAll('.shane180 button:not([disabled])')],i=all.indexOf(e.target.closest('button'))
  if(i<0)return
  e.preventDefault();e.stopPropagation()
  all[(i+(e.key==='ArrowDown'?1:-1)+all.length)%all.length].focus()
 })
 // Everything on the pile goes for good, so the list is on the same card.
 function scrap184(x){
  if(!x)return''
  const names=list(x.names),n=names.length
  const stay=x.stay?'<p style="opacity:.75">'+Number(x.stay)+(x.stay===1?' part stays':' parts stay')+' behind. The set is not complete or it is still needed.</p>':''
  if(!n)return'<div class="msg"><b>Scrap man</b><p>Nothing for him on the pile outside.</p>'+stay+'</div>'
  const count={};names.forEach(t=>count[t]=(count[t]||0)+1)
  const rows=Object.entries(count).map(([t,c])=>safe(c>1?t+' ×'+c:t))
  return '<div class="msg scrap184"><b>Scrap man</b><p>About '+safe(x.lb)+' on the pile outside. He weighs it, pays you and hauls all of it off for good.</p><p style="opacity:.75">'+rows.slice(0,9).join(', ')+(rows.length>9?' and '+(rows.length-9)+' more':'')+'</p>'+stay+btn('scrap184','Call him over',true)+'</div>'
 }
 function phone(v){
 const apps=[['messages','Messages','✉','#32ad77'],['map','Maps','↗','#4085ab'],['cars','MotorMart','◆','#da6c36'],['bank','Bank','＄','#507d70'],['events','Calendar','▦','#b84848'],['guide','Notebook','✎','#d79836'],['contacts','Contacts','☏','#846baa'],['tow','Roadside','⚑','#536580'],['camera','Camera','◉','#35404b']]
 const d=p.phone||{},app=apps.find(x=>x[0]===v),card=(a,b,c='')=>'<div class="msg"><b>'+safe(a)+'</b><p>'+safe(b)+'</p>'+c+'</div>'
 let s='',head=app?app[1]:''
 if(!app)s='<div style="text-align:center;margin:2.8vh 0 6vh"><div style="font:300 6.9vh Segoe UI">'+safe(d.time)+'</div>'+safe(d.day)+' &nbsp; · &nbsp; Alder</div><div class="apps">'+apps.map(([k,l,i,c])=>btn('ph-'+k,'<i style="background:'+c+'">'+i+'</i>'+l)).join('')+'</div>'
 else if(v==='messages')s=list(d.messages).map(m=>card(m.from,m.text,safe(m.time)+(m.verb184?btn('letter-'+m.id184,m.verb184,true):''))).join('')||card('Inbox','No new messages.')
 else if(v==='bank')s=card('Balance',d.cash)+list(d.bank).map(m=>card(m.label,m.amount)).join('')
 else if(v==='events'||v==='contacts')s=(v==='contacts'?scrap184(d.scrap):'')+list(d[v]).map(m=>card(m.title||m.name,m.detail)).join('')
 else if(v==='map')s=route()
 else if(v==='tow'){
   const r=d.road||{},w=d.damage||{}
   s=r.home410?'':card('Alder Roadside',r.why||'Bring you and the car back to the shop. Damage stays on the car.',
     !r.why&&r.price?btn('tow',r.sandbox?'Call flatbed · Free':'Call flatbed · $'+r.price,true):'')
   if(r.ride)s+=card('Ride to the shop',r.deck?'Leave the car here. Your stored truck and trailer will be brought out.':'Leave the car here. A tilt deck is needed to tow it yourself. You can ride back for free.',btn('ride410','Ride back · Free'))
   if(r.gps)s+=card('Find the car','Route back to the project for pickup.',btn('wreck410','Set GPS')+(r.back?btn('return410','Ride to car · Free'):''))
   if(w.text)s+=shane180(w)
   if(w.repairs)s+=card('Garage work',w.repairs)
 }
 else if(v==='guide')s=card(p.guide.title,p.guide.objective)+card('Shop tip',p.guide.tip)
 else if(v==='camera')s=card('Camera','Use your current view. The phone will lower before the shutter fires.',btn('photo','Take photo',true))
 else if(v==='cars')s=list(d.listings).slice(0,5).map((m,i)=>card(m.title+'   /   \x24'+m.price,m.detail,btn('seller-'+(i+1),'Visit seller  ↗'))).join('')||card("MotorMart","Check the garage laptop for listings.")
 host.innerHTML='<div id="st8" class="phone"><div class="case"><div class="spread" style="padding:1vh .75em"><b>'+safe(d.time)+'</b><span style="height:1.8vh;width:6.7vh;background:#060c10;border-radius:2em"></span>▴▴▴ ▰</div><div class="spread">'+btn('ph-home',app?'‹ Home':'Alder')+'<strong>'+head+'</strong>'+btn('dismiss','✕')+'</div><div class="screen">'+s+'</div><center style="font-size:2vh">━━━━━</center></div></div>'
 }
 const wheel=document.createElement('div')
 root.append(wheel)
 let tools=[],sector=0
 let kit=null
 function toolbox112(){
  const {p,sel}=kit,items=list(p.items),t=items.find(x=>x.id===sel)
  const key=(id,fallback)=>safe(p.keys?.[id]||fallback)
  const button=(attr,label,cls='')=>'<button '+attr+' class="'+cls+'">'+label+'</button>'
  const choice=(key,i,label,on)=>button('data-'+key+'="'+i+'"',label,on?'chosen':'')
  const pick=(num,label,cls)=>button('data-pick="'+num+'"',label,cls)
  const v=p.view140||{}
  const toggles='<div class="view140">'+[
   [3,'look','Mouse look',key('look','Alt G'),'M5 10V8a7 7 0 0 1 14 0v8a7 7 0 0 1-14 0v-6h14M12 2v8M12 5v2'],
   [4,'lean',v.lean?'Stand back':'Lean in',key('leanQuick','Q'),'M14 3h7v7M21 3l-9 9M3 10v11h11M8 21v-5l-5-5'],
   [7,'light','Headlamp',v.light?'Switch off':'Switch on','M12 5v14C2 19 2 5 12 5ZM16 8l5-2M16 12h6M16 16l5 2'],
   [5,'inspect','Inspect',key('inspect','Alt I'),'M16 10a6 6 0 1 1-12 0 6 6 0 1 1 12 0M15 15l6 6M7 10h6M10 7v6']
  ].map(([id,k,name,hot,path])=>button('data-pick="'+id+'" aria-pressed="'+!!v[k]+'"','<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="'+path+'"/></svg><b>'+name+'</b><span>'+(v[k]?'On · ':'')+hot+'</span>',v[k]?'chosen':'')).join('')+'</div>'
  const action=t=>button('data-s8="tool-'+Number(t.id)+'"',safe(t.id===28?(p.diagnosis?'Return probes':'Diagnostic cart'):t.id===29?'Laptop':t.id===12?'Orbit view':t.id===14?'Instrument readings':t.name))
  const tip=kit.tip?'<div style="margin:.4em 1.4em 1.1em;padding:.65em 1em;background:#0b1a20;border-left:3px solid #ffb45b;line-height:1.38;color:#c7d7d8">'+safe(kit.tip)+'</div>':''
  // One page. Lights, posture and test tools are worked where they are, not from here.
  const jobs=tools.filter(t=>t.id>3&&![901,11,29,1001].includes(t.id)&&!(p.diagnosis&&t.id===28))
  const actions=jobs.length?'<div class="kitActions">'+jobs.map(action).join('')+'</div>':''
   const rows=items.map(x=>choice('equip',x.id,(x.id===p.active?'<span>In hand</span>':'')+safe(x.id===1?'Combination wrench':x.name),x.id===sel)).join('')
   const sizes=list(t?.sizes)
   const fit=sizes.length>1?'<div><small>Size in inches</small><div class="kitChoices">'+sizes.map((v,i)=>choice('size',i+1,safe(v),i+1===kit.size)).join('')+'</div></div>':''
   const torque=t?.torque?'<div><small>Torque · ft-lb</small><div class="kitChoices">'+list(p.ftlb).map((v,i)=>choice('nm',i+1,safe(v),i+1===kit.nm)).join('')+'</div></div>':''
   const use=t?'<strong>'+safe(t.id===1?'Combination wrench':t.name)+'</strong><p>'+safe(t.id===1?'Scroll down to loosen, up to tighten. Hold Alt and scroll to change size.':t.tip)+'</p>'+fit+torque+pick(1,'Equip'+(sizes.length>1?' &nbsp; '+safe(sizes[kit.size-1])+(String(sizes[kit.size-1]).includes('spark')?'':' in'):'')+(t.torque?' &nbsp; · &nbsp; '+safe(list(p.ftlb)[kit.nm-1])+' ft-lb':''),'confirm'):''
   const main='<div class="kitGrid"><div class="kitList"><small>Tool roll</small>'+pick(2,'Empty hands')+rows+(tools.some(t=>t.id===1001)?button('data-s8="tool-1001"','Shop for tools ↗'):'')+'</div><div class="kitPane">'+use+(p.walk240?'':tip)+'</div></div>'+(p.walk240?tip:'')
  wheel.innerHTML='<div id="st8" class="wheel"><section class="kit112"><header><b>'+(p.walk240?'WORKSHOP':'TOOLBOX')+'</b>'+(p.diagnosis?pick(6,'Return diagnostic tools','confirm'):'')+(tools.some(t=>t.id===29)?button('data-s8="tool-29"','Laptop ↗'):'')+pick(11,'Unstuck')+button('data-s8="tool-0"','Close ×')+'</header>'+toggles+actions+main+'<footer><span><b>'+key('use','E')+'</b> &nbsp; Interact</span><span><b>Scroll</b> &nbsp; ↓ Loosen · ↑ Tighten</span><span><b>'+key('sizeWheel','Alt Wheel')+'</b> &nbsp; Size</span><span><b>'+key('keys','F1')+'</b> &nbsp; All keys</span><span><b>'+key('pause','Esc')+'</b> &nbsp; Back</span></footer></section></div>'
 }
 function chooseKitTool(id){
  const t=list(kit.p.items).find(x=>x.id===id)
  if(!t)return
  kit.sel=id
  kit.size=Math.max(1,list(t.sizes).indexOf(t.remember||kit.p.size)+1)
  kit.nm=Math.max(1,list(kit.p.settings).indexOf(kit.p.torque)+1)
  toolbox112()
 }
 function clickKit(b){
  const d=b.dataset
  if(d.pick){
   const args=[d.pick,kit.sel,kit.size,kit.nm].map(Number)
   window.bngApi.engineLua('if shadetree_controls800 then shadetree_controls800.pick('+args.join(',')+') end')
  }else if(d.equip)chooseKitTool(Number(d.equip))
  else if(d.s8)choose(Number(d.s8.slice(5)))
  else{
   for(const k of ['size','nm'])if(d[k]!=null)kit[k]=Number(d[k])
   toolbox112()
  }
 }

 function radial(w,n=0){
  kit=null
  if(!w){wheel.innerHTML='';tools=[];return}
  tools=list(w.rows);sector=n
  if(w.picker&&list(w.picker.items).length){
   kit={p:w.picker,tip:w.tip}
   chooseKitTool(w.picker.active||w.picker.items[0].id)
   return
  }
  const count=Math.ceil(tools.length/8),slice=tools.slice(n*8,n*8+8)
  wheel.innerHTML='<div id="st8" class="wheel"><div class="ring"><div style="text-align:center"><small>TOOLBOX &nbsp; '+(n+1)+' / '+count+'</small><p>'+safe(w.tip||'Scroll for more')+'</p>'+btn("tool-0","Close")+'</div></div>'+slice.map((t,i)=>{
   const a=-Math.PI/2+2*Math.PI*i/slice.length
   return '<button data-s8="tool-'+Number(t.id)+'" style="left:calc(50% + '+Math.cos(a)*34+'vh);top:calc(50% + '+Math.sin(a)*31+'vh)"><small>0'+(i+1)+'</small><br>'+safe(t.name)+'</button>'
  }).join('')+(count>1?'<button data-s8="next-wheel" style="top:94%;left:50%">Next tools →</button>':'')+'</div>'
 }
 function choose(id){window.bngApi.engineLua("shadetree_controls800.choose("+Number(id)+")")}
 function cycle(i){const k=Math.ceil(tools.length/8);if(k)radial({rows:tools},(sector+i+k)%k)}
 wheel.addEventListener('wheel',e=>{if(kit)return;e.preventDefault();cycle(e.deltaY>0?1:-1)},{passive:false})
 wheel.addEventListener('click',e=>{if(kit){const b=e.target.closest('button');if(b)clickKit(b);return}const k=e.target.closest('[data-s8]')?.dataset.s8;if(k==='next-wheel')cycle(1);else if(k)choose(k.slice(5))})
 scope.$on('ShadetreeWheel800',(_,d)=>radial(d))
 window.addEventListener('keydown',e=>{
  if(!kit&&tools.length&&/^[1-8]$/.test(e.key)){const t=tools[sector*8+Number(e.key)-1];if(t)choose(t.id);return}
  if(!page)return
  if(e.key==='Escape'&&!p.save&&page!=='loading'){e.preventDefault();e.stopImmediatePropagation();action("back")}
  if(page==='board'&&e.key==='Escape'&&root.activeElement?.tagName==='TEXTAREA'){e.preventDefault();flushNote();root.activeElement.blur()}
  if(e.target===root.host&&['INPUT','TEXTAREA'].includes(root.activeElement?.tagName))e.stopPropagation()
 },true)
 let noteTimer=0
 function flushNote(){
  clearTimeout(noteTimer);noteTimer=0
  const t=host.querySelector('#st8 textarea[data-note]')
  if(t&&t.value!==t.dataset.sent){t.dataset.sent=t.value;cmd('note100',{t:t.value})}
 }
 function board(){
  const b=p.board||{},off=list(b.off),read=list(b.readings)
  host.innerHTML='<div id="st8" class="board100"><div class="clip100"><div class="paper100"><div class="row"><span style="font-size:1.25em">'+safe(b.title||'')+'</span><em>'+safe(b.date||'')+'</em></div>'+
   '<div class="head">OFF THE CAR</div><div class="'+(off.length>9?'two':'')+'">'+(off.map(r=>'<div class="row"><span>-&nbsp; '+safe(r[0])+'</span><em>'+safe(r[1]||'')+'</em></div>').join('')||'<div class="row faint"><span>nothing</span></div>')+'</div>'+(b.more?'<div class="row faint"><span>and '+Number(b.more)+' more</span></div>':'')+
   '<div class="head">LAST READINGS</div>'+(read.map(r=>'<div class="row read"><span>'+safe(r[0])+'</span><span>'+safe(r[1])+'</span><em>'+safe(r[2]||'')+'</em></div>').join('')||'<div class="row faint"><span>none taken yet</span></div>')+
   '<div class="head">MY NOTES</div><textarea data-note spellcheck="false" placeholder="click here to write"></textarea></div>'+btn('board-shut','Hang it up',true,'style="position:absolute;right:-14vh;bottom:2vh;font-size:1.9vh"')+'</div></div>'
  const t=host.querySelector('textarea[data-note]')
  t.maxLength=Number(b.limit)||400;t.value=b.note||'';t.dataset.sent=t.value
 }
 // Friends in the garage. The page redraws when the session changes, but
 // never while somebody is typing in it.
 const crewTypes=[['garage','Shared garage','One garage, a car each. Work on your own or lend a hand.'],['crew','One car, one crew',"Everybody works on the host's car."],['strip','Meet at the strip','Separate garages. See each other on the road and race.']]
 const crewOpts=[['parts','Loose parts',[['shared','Shared'],['own','Your own']]],['money','Money',[['own','Your own'],['shared','One till']]],['cars','Work on cars',[['open','Anybody'],['own','Owner only']]],['drive','Drive cars',[['open','Anybody'],['own','Owner only']]],['crash','Cars hit each other',[['on','Yes'],['off','Pass through']]]]
 function crewRules(){return form.crewRules=form.crewRules||{type:'garage',money:'own',parts:'shared',cars:'open',drive:'open',crash:'on',...((crew.prefs||{}).rules||{})}}
 const crewField=(k,l,d,max)=>'<div><label>'+l+'</label><input maxlength="'+max+'" data-field="'+k+'" value="'+safe(form[k]??d??'')+'"></div>'
 function crewPick(edit){
  const u=crew.rules&&crew.role?crew.rules:crewRules()
  const row=(k,l,o)=>'<div><label>'+l+'</label><div class="levels230">'+o.map(([v,n])=>'<button type="button" '+(edit?'':'disabled ')+'data-crew="'+k+':'+v+'" aria-pressed="'+(u[k]===v)+'">'+n+'</button>').join('')+'</div></div>'
  // Two of these mean nothing with one car, and the garages are separate at the strip.
  const use=crewOpts.filter(o=>u.type==='garage'||u.type==='strip'&&(o[0]==='money'||o[0]==='crash')||o[0]==='drive')
  return '<div class="fields">'+use.map(o=>row(...o)).join('')+'</div>'
 }
 function friends(){
  const d=crew.prefs||{},on=!!crew.role&&!!crew.rules,saves=list(p.saves).filter(s=>s.ok&&!s.friend)
  if(on){
   const t=crewTypes.find(x=>x[0]===crew.rules.type)||crewTypes[0]
   return '<div class="board"><div class="panel"><small>In the garage</small>'+list(crew.players).map(x=>'<h3 style="margin:.35em 0">'+safe(x.name)+(x.id===1?' <small>host</small>':'')+(x.me?' <small>you</small>':'')+'</h3>'+(!x.me&&x.id!==1&&crew.rules.type==='garage'&&crew.role==='host'?btn('crewtrade-'+x.id,'Push cars to trade bays'):'')).join('')+
    (crew.role==='host'?'<p>Friends join at <strong>'+safe(crew.address||'this PC')+'</strong>'+(crew.port!==4460?' port <strong>'+Number(crew.port)+'</strong>':'')+(crew.pass?', password <strong>'+safe(crew.pass)+'</strong>':'')+'</p>':'')+'</div>'+
    '<div class="panel"><small>'+safe(t[1])+'</small><p>'+safe(t[2])+'</p>'+crewPick(crew.role==='host')+(crew.role==='guest'&&crew.rules.type==='garage'?btn('crewtrade-me','Push cars to trade bays'):'')+btn('crewstop',crew.role==='host'?'Close to friends':'Leave & exit to Shadetree')+'</div></div>'
  }
  const pick=(k,own)=>'<div class="scroll" style="max-height:24vh;margin:.6em 0">'+saves.map(s=>btn('crewsave-'+s.id,safe(s.name)+'<small style="margin-left:auto;color:inherit;font-size:.66em">'+safe(s.project||'')+'</small>',form.crewSave===s.id)).join('')+(own?btn('crewsave-new','Start fresh: Rough Runner<small style="margin-left:auto;color:inherit;font-size:.66em">$900 and a rough Barstow</small>',form.crewSave==='new'):saves.length?'':'<p>Start a career first.</p>')+'</div>'
  const joining=!p.save&&crewTab!=='host'
  if(!joining&&form.crewSave==='new')form.crewSave=null
  if(!form.crewSave&&!saves.length&&joining)form.crewSave='new'
  if(!form.crewSave&&saves.length)form.crewSave=(saves.find(s=>s.id===p.last)||saves[0]).id
  const tabs=p.save?'':'<div class="levels230" style="margin-bottom:1em">'+[['join','Join a friend'],['host','Host']].map(([k,n])=>'<button type="button" data-crewtab="'+k+'" aria-pressed="'+(crewTab===k)+'">'+n+'</button>').join('')+'</div>'
  if(p.save||crewTab==='host'){
   const u=crewRules()
   return '<div class="board"><div class="scroll">'+tabs+crewTypes.map(([k,n,t])=>'<button type="button" class="'+(u.type===k?'go':'')+'" data-crew="type:'+k+'" style="display:block;text-align:left"><strong>'+n+'</strong><br><small style="color:inherit">'+t+'</small></button>').join('')+'</div>'+
    '<div class="panel">'+(p.save?'':'<small>Your garage</small>'+pick())+'<div class="fields">'+crewField('crewName','Your name',d.name||(p.save||{}).player||'Host',24)+crewField('crewPass','Password, if you want one',d.pass,24)+crewField('crewPort','Port',d.port||4460,5)+
    '<div><label>Players</label><div class="levels230">'+[2,3].map(n=>'<button type="button" data-crewseats="'+n+'" aria-pressed="'+(+(form.crewSeats||d.seats||2)===n)+'">'+n+'</button>').join('')+'</div></div></div>'+crewPick(true)+btn('crewhost',p.save?'Open the garage →':'Load & open the garage →',true)+(crew.why?'<p>'+safe(crew.why)+'</p>':'')+'</div></div>'
  }
  return '<div class="board"><div class="scroll">'+tabs+'<small>Garages on this network</small>'+(list(crew.found).map((g,i)=>btn('crewfound-'+i,safe(g.name)+"'s garage"+'<small style="margin-left:auto;color:inherit;font-size:.66em">'+Number(g.here)+' of '+Number(g.seats)+(g.locked?' / password':'')+(g.garage&&list(p.saves).some(s=>s.friend&&s.friend.garage===g.garage)?' / your car is here':'')+'</small>')).join('')||'<p>Looking. Your friend has to have their garage open.</p>')+'</div>'+
   '<div class="panel"><small>First visit: bring a copy of</small>'+pick(0,true)+'<p>Your car stays in your friend\'s garage and comes out when they open it. Your own save is not touched.</p>'+'<div class="fields">'+crewField('crewAddress',"Friend's address",d.address,80)+crewField('crewPort2','Port',d.joinPort||4460,5)+crewField('crewName','Your name',d.name||'Friend',24)+crewField('crewPass2','Password',d.joinPass,24)+'</div>'+
   (crew.connecting?'<p>Knocking on the door…</p>':btn('crewjoin','Join →',true))+(crew.why?'<p>'+safe(crew.why)+'</p>':'')+'</div></div>'
 }
 function crewAction(k){
  const get=()=>host.querySelectorAll('[data-field]').forEach(e=>form[e.dataset.field]=e.value)
  if(k.startsWith('crewsave-')){get();form.crewSave=k.slice(9);return draw('crew')}
  if(k.startsWith('crewfound-')){const g=list(crew.found)[+k.slice(10)];if(g){get();form.crewAddress=g.address;form.crewPort2=g.port;draw('crew')}return}
  if(k.startsWith('crewtrade-')){const n=k.slice(10);return cmd('crew-trade',{k:n==='me'?(list(crew.players).find(x=>x.me)||{}).id:+n})}
  if(k==='crewstop')return cmd('crew-stop')
  get();endTyping230()
  if(k==='crewhost')return cmd('crew-host',{id:form.crewSave,name:form.crewName,pass:form.crewPass,port:form.crewPort,seats:+(form.crewSeats||(crew.prefs||{}).seats||2),rules:crewRules()})
  if(k==='crewjoin')return cmd('crew-join',{id:form.crewSave,name:form.crewName,pass:form.crewPass2,port:form.crewPort2,address:form.crewAddress})
 }
 scope.$on('ShadetreeCrew100',(_,d)=>{
  crew=d||{}
  if(page==='crew'&&!typing230){const y=[...host.querySelectorAll('.scroll,.panel')].map(e=>e.scrollTop);draw('crew');host.querySelectorAll('.scroll,.panel').forEach((e,i)=>e.scrollTop=y[i]||0)}
 })
 host.addEventListener('click',e=>{
  const b=e.target.closest('[data-crew],[data-crewtab],[data-crewseats]');if(!b||b.disabled)return
  host.querySelectorAll('[data-field]').forEach(x=>form[x.dataset.field]=x.value)
  if(b.dataset.crewtab)crewTab=b.dataset.crewtab
  else if(b.dataset.crewseats)form.crewSeats=+b.dataset.crewseats
  else{const [k,v]=b.dataset.crew.split(':');if(crew.role==='host'){return cmd('crew-rules',{...crew.rules,[k]:v})}crewRules()[k]=v}
  draw('crew')
 })
 function draw(v){
  if((v==='crew')!==(page==='crew'))cmd('crew-browse',{on:v==='crew'})
  if(v==="board"){endTyping230();page=v;music(false);return board()}
  endTyping230();page=v;music(!!v&&!p.save&&v!=="loading");if(v==="phone")return phone(p.section||"home")
  if(!v){ticks180=new Set();host.innerHTML='';return}
  let title='WEST COAST USA',bg=8,body='',foot='Esc &nbsp; / &nbsp; Back'
  if(v==='title'){
   const last=list(p.saves).find(s=>s.id===p.last&&s.ok)||list(p.saves).find(s=>s.ok&&!s.friend)
   body='<div><h1>SHADETREE</h1><div class="sub"><i class="stripe"></i>WELCOME HOME</div><nav>'+
    (last?btn('load-'+last.id,'Continue <span>›</span>',true):'')+btn('new','New game <span>›</span>',!last)+btn('load','Load game')+btn('crew','Multiplayer')+btn('settings','Settings')+btn('discord112',(copied117?'Link copied':'Get help on Discord')+' <small style="margin-left:auto;color:inherit;font-size:.66em;text-transform:none;letter-spacing:0">'+(copied117?'Paste in your browser':DISCORD112.slice(8))+'</small>')+btn('back','Return to BeamNG')+'</nav></div>'
   if(last){
    const shot=last.thumbnail?last.thumbnail+'?v='+last.updated:img(pics[last.story])
    body+='<div class="recent"><img class="thumb" style="height:5em;width:8.9em" src="'+safe(shot)+'" data-fallback="'+img(pics[last.story])+'"><div><small>Day '+Number(last.day)+' &nbsp; / &nbsp; '+safe(last.player)+'</small><strong>'+safe(last.name)+'</strong><span>'+safe(last.project)+'</span></div></div>'
   }
   foot=last?safe(last.name)+' &nbsp; / &nbsp; '+safe(last.time):'ALDER MOTOR WORKS'
  }else if(v==='new'||v==='sandbox'){
   const s=story();bg=pics[s.id];title=v==='new'?'NEW CAREER':'SANDBOX'
   body='<div class="board"><div class="scroll">'+starts114().map(t=>btn('story-'+(t.key||t.id),'<img class="thumb" src="'+img(pics[t.id])+'">'+safe(t.name)+(t.id===10&&!t.key?'<small style="margin-left:auto;color:inherit;font-size:.66em">Recommended</small>':''),t.id===s.id&&t.key===s.key)).join('')+'</div>'+
    '<div class="panel"><small>'+(s.id===10&&!s.key?'First engine &nbsp; / &nbsp; All stock parts included':safe(s.kind))+'</small><h2>'+safe(s.name)+'</h2><p>'+safe(s.description)+'</p><div class="fields">'+
    [['player','Player','Driver'],['name','Garage',s.key?'Sandbox':'Alder Motor Works'],['cash','Starting cash',s.defaultCash??s.cash]].filter(x=>x[0]!=='cash'||v!=='sandbox').map(([k,l,d])=>'<div><label>'+l+'</label><input maxlength="30" data-field="'+k+'" value="'+safe(form[k]??d)+'"></div>').join('')+'<div class="help230"><label>Workshop help</label><div class="levels230" role="group" aria-label="Workshop help">'+['Apprentice','Shadetree','Experienced'].map((n,i)=>'<button type="button" data-level="'+(i+1)+'" aria-pressed="'+(Number(form.help||initialHelp())===i+1)+'">'+n+'<span>'+['Step by step','Recommended','Minimal help'][i]+'</span></button>').join('')+'</div></div></div>'+btn("begin",v==="sandbox"?"Open sandbox →":"Begin career →",true)+'</div></div>'
  }
else if(v==='loading'){
   title='WEST COAST USA';bg=1
   body='<div style="align-self:flex-start;margin-top:auto;margin-bottom:4vh;width:44vw"><small>ALDER MOTOR WORKS</small><h1 style="font-size:5.8vw">SHADETREE</h1><p>'+safe(p.text)+'</p><div style="height:4px;background:#ffffff29"><div style="height:4px;background:#ffae52;width:'+Number(p.progress)+'%"></div></div></div>'
   foot=p.save?.story===10?'SHOP TIP &nbsp; / &nbsp; The illustrated manual sits beside the laptop.':'SHOP TIP &nbsp; / &nbsp; Shift P opens your phone. Find the salvage yard in Maps.'
  }else if(v==='intro'){
   title=safe(p.save.name);bg=pics[p.save.story];const c=p.card
   body='<div style="width:42%;max-width:40em"><small>'+safe(c.subtitle)+'</small><h2 style="margin:.25em 0">'+safe(c.title)+'</h2><p>'+safe(c.intro)+'</p><br><small>First job</small><p>'+safe(c.objective)+'</p>'+(c.tip?'<p style="font-size:.88em;color:#bdcdcd">'+safe(c.tip)+'</p>':'')+'<br>'+btn('enter','Step into the garage →',true)+'</div>'
   foot='F1 shows every key &nbsp; / &nbsp; '+safe(p.save.time)
  }else if(v==='pause'){
   bg=9;title='PAUSED &nbsp; / &nbsp; '+safe(p.save.name)
   body='<div class="spread"><div><h2>SHADETREE</h2><nav>'+[['resume','Resume'],['save','Save game'],['load','Load game'],['route','Map'],['crew',crew.role?'Friends here':'Open to friends'],['settings','Settings & controls'],['recover','Vehicle recovery'],['quit','Save & exit to Shadetree']].map(([k,t],i)=>btn(k,t,i===0)).join('')+'</nav></div><div class="panel" style="width:31%"><small>Shop notebook</small><h3>'+safe(p.guide.title)+'</h3><p>'+safe(p.guide.objective)+'</p><p>'+safe(p.guide.tip)+'</p></div></div>'
   foot=safe(p.save.project)
  }else if(v==='load'||v==='imports'){
   const imp=v==='imports',items=imp?list(p.stories).filter(s=>s.state==='resume'):list(p.saves)
   title=imp?'IMPORT 0.7 &nbsp; / &nbsp; ORIGINAL FILES STAY IN PLACE':'LOAD GAME'
   body='<div class="scroll" style="height:66vh">'+items.map(s=>{
    const t=imp?s.id:s.story,src=!imp&&s.thumbnail?s.thumbnail+'?v='+s.updated:img(pics[t])
    return '<div class="spread" style="background:#0b1519cf;padding:.7em;gap:1em"><img class="thumb" style="width:11em;height:6.2em" src="'+safe(src)+'" data-fallback="'+img(pics[t])+'"><div style="flex:1"><strong>'+safe(s.name)+(imp?'':' &nbsp; · &nbsp; '+safe(s.player||"Driver"))+'</strong><p>'+safe(imp?s.description:(s.project==="Sandbox"?"Barstow 353":s.project||"Save needs attention")+"  /  "+(s.sandbox?"Sandbox":"$"+s.cash)+"  /  "+s.vehicles+(s.vehicles===1?" vehicle":" vehicles"))+'</p><small>'+safe(imp?'FILE 0'+s.id:'DAY '+s.day+'  /  '+s.time+'  /  '+(s.seconds<60?"< 1 MIN":Math.floor(s.seconds/3600)+"h "+Math.floor(s.seconds%3600/60)+"m"))+'</small></div>'+(imp?btn('import-'+s.id,'Copy & play'):(!p.save&&s.serial>1?btn('restore-'+s.id,'Roll back'):'')+(s.ok?s.friend?btn('crew','Join '+safe(s.friend.name)+' to play'):btn('load-'+s.id,'Play →',true):''))+'</div>'
   }).join('')+(!items.length?'<p>'+(imp?'No legacy garages found.':'No named garages yet.')+'</p>':'')+'</div>'
   if(!imp&&!p.save)foot=btn('imports','Import legacy garage')
  }else if(v==='crew'){
   title='MULTIPLAYER';bg=9;body=friends();foot='Everyone needs the same version of Shadetree &nbsp; / &nbsp; Up to 3 players'
  }else{body=more(v);title=v.toUpperCase()}
  host.innerHTML='<div id="st8" style="isolation:isolate;background:#071213"><div class="image" style="animation-play-state:'+(pref('motion')?'running':'paused')+';background-image:url('+img(bg)+')"></div><div class="fog"></div><div class="wrap"><header><small>ST &nbsp; / &nbsp; 08 &nbsp; &nbsp; '+title+'</small>'+ (v==='title'?'<small>ALPHA &nbsp; 1.9.6</small>':v==='loading'||v==='intro'?'':btn("back","← Back"))+'</header>'+body+'<footer>'+(p.msg?'<div class="err">'+safe(p.msg)+'</div>':'<small>'+foot+'</small>')+'</footer></div></div>'
 }
 function action(k){
  if(k==='launch')return launch()
  if(k==='discord112'){window.bngApi.engineLua('setClipboard('+JSON.stringify(DISCORD112)+')');copied117=true;return draw('title')}
  copied117=false
  if(k==='board-shut'||page==='board'&&k==='back'){flushNote();return cmd('resume')}
  if(page==='loading')return
  if(k==='back')return page==="title"?cmd('back'):page==='pause'||page==='intro'?cmd('resume'):draw(page==='imports'||page==='confirm'?'load':p.save?'pause':'title')
  if(k.startsWith('ph-'))return phone(k.slice(3))
  if(k.startsWith('seller-'))return cmd("seller",{i:+k.slice(7)})
  if(k==='new'||k==='sandbox'){form={story:k==='new'&&list(p.stories).some(t=>t.id===10)?10:k==='new'?8:6};return draw(k)}
  if(k.startsWith('story-')){form.sand=k==='story-sand';form.story=form.sand?10:+k.slice(6);delete form.cash;return draw(page)}
  if(k==='begin'){
   host.querySelectorAll('[data-field]').forEach(e=>form[e.dataset.field]=e.value)
   form.help=+host.querySelector('[data-level][aria-pressed=true]').dataset.level;endTyping230()
   return cmd('create',{...form,cash:form.cash===undefined?undefined:+form.cash})
  }
  if(k.startsWith('load-'))return cmd('load',{id:k.slice(5)})
  if(k.startsWith('crew')&&k!=='crew')return crewAction(k)
  extra(k)
 }
 function endTyping230(){
  if(typing230){typing230=false;window.bngApi.engineLua('setCEFTyping(false)')}
 }
 host.addEventListener('focusin',e=>{
  if(e.target.matches('textarea[data-note]')){typing230=true;window.bngApi.engineLua('setCEFTyping(true)');return}
  if(!e.target.matches('input[data-field]'))return
  typing230=true
  window.bngApi.engineLua('setCEFTyping(true)')
  e.target.select()
 })
 host.addEventListener('focusout',()=>{flushNote();endTyping230()})
 host.addEventListener('click',e=>{
  const b=e.target.closest('[data-level]')
  if(!b)return
  form.help=+b.dataset.level
  host.querySelectorAll('[data-level]').forEach(x=>x.setAttribute('aria-pressed',String(x===b)))
 })
 host.addEventListener('input',e=>{if(e.target.matches('[data-note]')){clearTimeout(noteTimer);noteTimer=setTimeout(flushNote,700);return}if(e.target.dataset.field)form[e.target.dataset.field]=e.target.value})
 host.addEventListener('click',e=>{const b=e.target.closest('[data-s8]');if(b){if(['begin','do-restore','quit'].includes(b.dataset.s8))b.disabled=true;action(b.dataset.s8);if(b.disabled)setTimeout(()=>b.disabled=false,1500)}})
 scope.$on('Shadetree800',(_,d)=>{if(page==='board')flushNote();const prev=page,keys=p?.keys||{};p=d||{};if(p.view)task.style.display='none';p.guide=p.guide||{title:"Welcome home",objective:"Check the garage laptop.",tip:""};draw(p.view);if(prev==='intro'&&!page&&pref('hints'))note((keys.use||'E')+'   Use or fit     /     '+(keys.wheel||'Tab')+'   Tools')})
 setInterval(()=>{
  if(!page&&hudState==="off"&&document.querySelector('.mainmenu-container .mainmenu-title:not(.logo-hidden)')){
   if(!host.firstChild)host.innerHTML='<div role="button" tabindex="0" class="st8cta" data-s8="launch">SHADETREE &nbsp; <small>PLAY ↗</small></div>'
  }else if(!page&&host.firstChild)host.innerHTML=''
 },350)
}
