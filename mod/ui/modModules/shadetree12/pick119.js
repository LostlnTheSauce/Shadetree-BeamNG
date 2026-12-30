// The native list of a <select> does not show inside BeamNG (1.1.6 play test), so a
// click appeared to do nothing. Draw the list here. The select keeps its value
// and its own change handler.
const css=`.pick119{position:fixed;left:0;top:0;z-index:2147483000;box-sizing:border-box;overflow-y:auto;overscroll-behavior:contain;pointer-events:auto;background:#0e181c;border:1px solid #6f9396;border-radius:.4em;box-shadow:0 .7em 2em #000b;padding:.25em;color:#eef4ed}
.pick119 div{padding:.42em .7em;border-radius:.3em;cursor:pointer;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.pick119 div.on{background:#35545b}.pick119 div.now{color:#ffb565;font-weight:600}.pick119 div.off{opacity:.42;cursor:default}`
export function pick119(root){
 let menu=null,owner=null,at=-1
 const style=document.createElement('style')
 style.textContent=css
 root.appendChild(style)
 // The desk rebuilds itself when the game sends news. Follow the same select.
 const same=(a,b)=>b&&a.options.length===b.options.length&&[...a.options].every((o,i)=>o.text===b.options[i].text)
 function alive(){
  if(!owner.isConnected){
   const k=owner.id?'#'+owner.id:owner.dataset.wfilter?'select[data-wfilter="'+owner.dataset.wfilter+'"]':owner.dataset.f?'select[data-f="'+owner.dataset.f+'"]':null
   const next=k&&root.querySelector(k)
   if(!same(owner,next))return false
   owner=next
  }
  return owner.getClientRects().length>0
 }
 const rows=()=>menu?[...menu.children]:[]
 function close(){menu?.remove();menu=owner=null;at=-1}
 function mark(i,scroll){
  at=i
  rows().forEach((x,n)=>x.classList.toggle('on',n===i))
  if(scroll)rows()[i]?.scrollIntoView({block:'nearest'})
 }
 function choose(i){
  const sel=owner,o=sel?.options[i]
  if(!o||o.disabled)return
  const changed=sel.selectedIndex!==i
  close()
  if(!changed||!sel.isConnected)return
  sel.selectedIndex=i
  sel.dispatchEvent(new Event('input',{bubbles:true}))
  sel.dispatchEvent(new Event('change',{bubbles:true}))
 }
 function place(){
  const r=owner.getBoundingClientRect(),gap=4,edge=8
  const below=innerHeight-r.bottom-gap-edge,above=r.top-gap-edge
  menu.style.minWidth=r.width+'px'
  menu.style.maxWidth=innerWidth-2*edge+'px'
  menu.style.maxHeight='none'
  const want=Math.min(menu.offsetHeight,innerHeight*.55)
  const up=want>below&&above>below
  const height=Math.min(want,Math.max(60,up?above:below))
  menu.style.maxHeight=height+'px'
  const x=Math.max(edge,Math.min(r.left,innerWidth-menu.offsetWidth-edge)),y=up?r.top-gap-height:r.bottom+gap
  // A transformed host moves the origin of fixed boxes. Measure and correct.
  const o=menu.getBoundingClientRect()
  menu.style.left=x-o.left+'px';menu.style.top=y-o.top+'px'
 }
 function open(sel){
  close()
  if(sel.disabled||!sel.options.length)return
  owner=sel
  menu=document.createElement('div')
  menu.className='pick119'
  menu.setAttribute('role','listbox')
  const s=getComputedStyle(sel)
  menu.style.fontFamily=s.fontFamily;menu.style.fontSize=s.fontSize
  for(const o of sel.options){
   const x=document.createElement('div')
   x.setAttribute('role','option')
   x.textContent=o.text
   if(o.disabled)x.className='off'
   if(o.selected)x.classList.add('now')
   menu.appendChild(x)
  }
  root.appendChild(menu)
  place();mark(sel.selectedIndex,true)
 }
 root.addEventListener('mousedown',e=>{
  if(menu&&menu.contains(e.target)){
   // Keep focus where it was. The scrollbar still needs the default action.
   if(e.target!==menu)e.preventDefault()
   e.stopPropagation();return
  }
  const sel=e.target.closest?.('select')
  if(!sel){close();return}
  if(e.button)return
  e.preventDefault();e.stopPropagation()
  if(sel===owner)close();else open(sel)
 },true)
 root.addEventListener('click',e=>{
  if(!menu||!menu.contains(e.target))return
  e.stopPropagation()
  const i=rows().indexOf(e.target)
  if(i>=0)choose(i)
 },true)
 root.addEventListener('mouseover',e=>{const i=rows().indexOf(e.target);if(i>=0)mark(i)})
 root.addEventListener('wheel',e=>{if(menu&&menu.contains(e.target))e.stopPropagation();else close()},{capture:true,passive:true})
 // Registered before the desk's own keys, so Escape closes the list first.
 addEventListener('keydown',e=>{
  if(menu&&!alive())close()
  if(!menu){
   const sel=root.activeElement
   if(sel?.tagName==='SELECT'&&(e.key===' '||e.key==='Enter'||e.altKey&&e.key==='ArrowDown')){
    e.preventDefault();e.stopImmediatePropagation();open(sel)
   }
   return
  }
  const step={ArrowDown:1,ArrowUp:-1}[e.key]
  if(step){
   let i=at+step
   while(owner.options[i]?.disabled)i+=step
   if(owner.options[i])mark(i,true)
  }else if(e.key==='Enter'||e.key===' ')choose(at)
  else if(e.key==='Escape'||e.key==='Tab')close()
  else return
  e.preventDefault();e.stopImmediatePropagation()
 },true)
 addEventListener('resize',close)
 // The desk redraws or closes whenever the game sends news. Never leave an orphan.
 new MutationObserver(()=>{if(menu&&!alive())close()}).observe(root,{childList:true,subtree:true,attributes:true,attributeFilter:['style','class','hidden']})
 return close
}
