// Career selection is read-only until a specific file is confirmed.
export function careerPanel(root) {
 const frame=document.createElement('div')
 frame.style.cssText='position:absolute;inset:0;pointer-events:none;z-index:60'
 root.appendChild(frame)
 const ui=frame.attachShadow({mode:'open'})
 const css=`<style>
 *{box-sizing:border-box} button{cursor:pointer;color:inherit;background:none;border:0;text-align:left;font:inherit}
 .scrim{background:#060d11da;pointer-events:auto;position:absolute;inset:0;display:grid;place-items:center}
 .case{overflow:auto;width:min(93vw,65em);max-height:94vh;border:1px solid #475860;background:#101e24;border-radius:1em;box-shadow:0 1.6em 6em #000b}
 header,footer{display:flex;align-items:center;gap:1em;padding:1.25em 1.7em}header{border-bottom:1px solid #334348}
 small{font-size:.76em;text-transform:uppercase;letter-spacing:.16em;color:#9ab2b8;font-weight:700}
 b{color:#ffb66c}header b{letter-spacing:.12em}header button{margin-left:auto;font-size:1.4em}
 main{display:grid;grid-template-columns:38% 62%}
 nav{display:grid;padding:.85em;gap:.25em}
 nav button{display:grid;grid-template-columns:2.7em 1fr;align-items:center;padding:.67em .8em;border-radius:.45em;font-weight:600;border:1px solid transparent}
 nav small{display:block;font-size:.67em;margin-top:.22em}
 nav button:hover{background:#24383d}
 nav [aria-current=true]{background:#314747;border-color:#6bac99}
 nav [aria-current=true] small{color:#b2edce}
 article{background:linear-gradient(130deg,#1a3036,#122229);padding:2em 2.4em;display:flex;flex-direction:column}
 h1{margin:.22em 0 .16em;font-size:2.65em;letter-spacing:-.04em;line-height:1.1}p{margin:.5em 0;color:#c3d3d7;line-height:1.53}
 svg{width:100%;height:9em;color:#94ddb7}
 .line{display:flex;gap:1em;justify-content:space-between;margin-top:auto;padding-top:1em;align-items:center}
 .line button{padding:.83em 1em;background:#ffb66c;color:#13242a;border-radius:.4em;font-weight:700}
 .line button:hover{background:#ffc78c}button:disabled{opacity:.5;cursor:default}
 footer{border-top:1px solid #334348;color:#bdd0d2;font-size:.88em}footer button{color:#ffbd76;font-weight:bold;white-space:nowrap}
 @media(max-width:850px){main{grid-template-columns:42% 58%}article{padding:1.2em}nav button{padding:.52em}.line{flex-wrap:wrap}}
 </style>`
 const illustration=`<svg viewBox="0 0 380 125" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
 <defs><pattern id="lines" width="14" height="14" patternUnits="userSpaceOnUse"><path stroke-width=".5" opacity=".21" d="M14 0H0V14"/></pattern></defs>
 <rect width="380" height="125" fill="url(#lines)" stroke="none"/>
 <path opacity=".45" stroke-dasharray="5 5" d="M4 106H376M78 12V119M295 12V119M9 30H371"/>
 <path stroke-linejoin="round" d="M13 83l7-21 83-11 54-20q8-3 22-3l57 1 65 25 56 5 6 20-5 12-35 3q-4-37-30-35-24 1-27 36H107Q103 58 78 59 53 59 50 93l-34-5zM116 52l48-18h39l-2 18zm94-18h23l45 19h-70zM115 57l-1 31h102l8-30M192 62h14M23 67l33-4m48 0h7m209 5 38 2M14 80h25m300 3h24"/>
 <g stroke="#ffb66c"><circle cx="78" cy="85" r="21"/><circle cx="295" cy="85" r="21"/><circle cx="78" cy="85" r="11"/><circle cx="295" cy="85" r="11"/></g>
 </svg>`
 const shell=`<svg viewBox="0 0 380 125" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round" aria-hidden="true">
 <defs><pattern id="grid" width="14" height="14" patternUnits="userSpaceOnUse"><path stroke-width=".5" opacity=".21" d="M14 0H0V14"/></pattern></defs>
 <rect width="380" height="125" fill="url(#grid)" stroke="none"/>
 <path opacity=".45" stroke-dasharray="5 5" d="M5 114H375M78 7V119M295 7V119M8 20H372"/>
 <path d="M16 66l8-13 79-5 56-26q5-2 20-2l57 1 65 25 52 3 3 24-34 5q-4-34-29-33-24 1-27 34H106Q100 43 78 44 54 44 49 76l-33-3zM116 48l48-22h38l-3 44h-82zm93-22h24l42 19-67 2zM210 53h35M232 57l10 11M226 57l10 11M18 62l29-2m279-3h28"/>
 <g stroke-dasharray="3 4" opacity=".65"><circle cx="78" cy="69" r="20"/><circle cx="295" cy="69" r="20"/><path d="M21 45l87-7M311 40l46 3M116 16h66"/></g>
 <g stroke="#ffb66c"><path d="M110 86h39m-21 0v10m-11 17 9-17h6l9 17zm1-4h22M224 86h39m-20 0v10m-11 17 9-17h6l9 17zm1-4h22M19 37l85-8M311 33l46 3"/>
 <path d="M157 93h49l-4 18h-41zM166 98h9M178 98h9M190 98h9m-33 6h33" stroke-width="1.4"/></g>
 </svg>`
 let state,selected,confirm=false
 const call=id=>window.bngApi.engineLua('if shadetree_workshop then shadetree_workshop.switchScenario('+id+') end')
 const safe=x=>String(x).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;')
 function render(){
  const row=state.rows.find(x=>x.id===selected)
  const disabled=row.state==='locked'||row.id===state.active
  const label=x=>x.id===state.active?'Current':x.state==='locked'?'Unavailable':x.state==='new'?'New file':'Resume'
  ui.innerHTML=css+`<div class="scrim"><div class="case" role="dialog" aria-label="Starting scenarios">
  <header><b>/// SHADETREE</b><small>Garage files &nbsp; / &nbsp; Barstow 353</small><button data-back aria-label="Close">×</button></header>
  <main><nav>${state.rows.map(x=>`<button data-pick="${x.id}" aria-current="${x.id===selected}"><b>0${x.id}</b><span>${safe(x.name)}<small>${label(x)}</small></span></button>`).join('')}</nav>
  <article><small>${safe(row.kind)} &nbsp; / &nbsp; File 0${selected}</small>
  <h1>${safe(row.name)}</h1>${row.id===7?shell:row.id===9?`<svg viewBox="0 0 380 120" fill="none" stroke="currentColor" stroke-width="2"><path stroke-dasharray="4 5" d="M3 109H377M75 4V117M303 4V117"/><path d="M9 87V50H175V16H242L275 49L360 57L370 85H332A29 29 0 0 0 274 85H104A29 29 0 0 0 46 85ZM183 23H239L263 49H183ZM175 51V84M12 58H169M183 58H200M270 50V76M353 63H368"/><g stroke="#ffb66c"><circle cx="75" cy="85" r="22"/><circle cx="303" cy="85" r="22"/><circle cx="75" cy="85" r="10"/><circle cx="303" cy="85" r="10"/></g></svg>`:illustration}
  <p>${confirm?'This saves your current workshop and switches the engine off. Each file keeps its own car. The garage stays here.':row.state==='locked'?'This file could not be read. Its contents have been preserved.':safe(row.description)}</p>
  <div class="line"><small>${row.state==='locked'?'Check save':row.id===7&&!row.cash?'Free build':row.cash?'$'+row.cash.toLocaleString('en-US')+' available':'Sandbox'}</small>
  <button data-go ${disabled?'disabled':''}>${confirm?'Save & switch':row.state==='new'?'Start here':label(row)} &nbsp; →</button></div></article></main>
  <footer><button data-back>← &nbsp; ${confirm?'Cancel':'Tools'}</button>Each file keeps its own car, cash and parts. Your original workshop is file 01.</footer>
  </div></div>`
 }
 ui.onclick=e=>{
  const btn=e.target.closest('button')
  if(!btn||btn.disabled)return
  if(btn.hasAttribute('data-back')){
   if(!confirm)return call(0)
   confirm=false
  }else if(btn.hasAttribute('data-go')){
   if(confirm){btn.disabled=true;return call(selected)}
   confirm=true
  }else{selected=Number(btn.dataset.pick);confirm=false}
  render()
 }
 return data=>{
  state=data
  if(!data){ui.replaceChildren();return}
  selected=state.active===1?2:state.active
  confirm=false
  render()
 }
}
