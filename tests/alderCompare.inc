<style>
#compare{background:#202329;padding:20px;margin:22px 0}
select{font:inherit;background:#111315;color:#e2eef8;font-weight:bold;padding:.6em;border:1px solid #6d7885;max-width:100%}
#delta{display:grid;grid-template-columns:repeat(auto-fit,minmax(130px,1fr));gap:12px;margin-top:21px}
.cell{background:#2c3036;padding:12px;border-top:3px solid #f39753}
.cell.gain{border-color:#63d8c1}
#delta strong{display:block;font-size:1.5rem;font-variant-numeric:tabular-nums}
#delta span{color:#c6c7c8;font-size:.89rem}
</style>
<div id="compare">
<small>SPLIT COMPARISON</small>
<h2>Where did the time go?</h2>
<label>Compare the quickest powered pass with &nbsp; <select id="choose"></select></label>
<div id="delta"></div>
<p id="note"></p>
</div>
<script>
const rows=REPLACE_DATA;
const choose=document.getElementById("choose");
const best=rows[0];
const labels=["60 ft","330 ft","660 ft","1,000 ft","1,320 ft"];
const keys=["feet60","ft330","eighth","ft1000","quarter"];
for(const t of rows.slice(1)){
 const opt=document.createElement('option');
 opt.value=t.passNo;
 opt.textContent='#'+t.passNo+' / '+t.induction+' / '+t.gears+' / '+t.quarter.toFixed(3)+' s';
 choose.appendChild(opt);
}
function show(){
 const t=rows.find(t=>t.passNo===+choose.value);
 let prior=0;
 let html='';
 for (const [i,k] of keys.entries()){
  const difference=Math.round(1000*(t[k]-best[k]));
  const seg=difference-prior;
  prior=difference;
  html+='<div class="cell '+(seg<0?'gain':'')+'"><span>'+labels[i]+'</span><strong>'+(difference>0?'+':'')+(difference/1000).toFixed(3)+'</strong><span>'+Math.abs(seg)+' ms '+(seg<0?'gained':seg>0?'lost':'even')+' in segment</span></div>';
 }
 document.getElementById('delta').innerHTML=html;
 document.getElementById('note').textContent='Signed gap in seconds to pass #'+best.passNo+'. A negative gap means the selected car was ahead. Its trap speed was '+t.quarterSpeed.toFixed(2)+' mph at '+t.finishRPM.toLocaleString('en-US')+' rpm. '+(t.status==='Lost power'?'This car lost power and coasted across the line.':'');
}
choose.addEventListener('change',show);
show();
</script>
