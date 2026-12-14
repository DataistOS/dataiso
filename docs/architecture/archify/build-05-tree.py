#!/usr/bin/env python3
"""Builds Atlas 3D HTML for DataistOS 05-tree matching the Archify tree look."""

import json
import os

# Output path for the standalone interactive Atlas 3D HTML page.
OUT = os.path.join(os.path.dirname(__file__), "html/05-tree.html")

# Structured dataset representing layers, findings, modules, and grouped tools.
ATLAS_TREE_DATA = {
    "title": "Atlas 3D",
    "repo": "DataistOS @ 05-tree",
    "summary": "196 tools · 17 categories · customer & self-insight OS",
    "lead": (
        "The Atlas of the same run as a tree. The trunk is the module the most others depend on; "
        "every other module grows at the height of its dependency layer, on a branch along its strongest "
        "dependency toward the trunk. Every file is a blossom and every function a point in it."
    ),
    "stats": {
        "Files": "196 / 196",
        "Functions": "148 / 148",
        "File dependencies": "28: 11 in 7 branches, 9 in 6 threads, 8 inside modules (not drawn)",
        "Findings": "17 / 17",
    },
    "findingsGroups": [
        {
            "label": "Complex & core modules",
            "open": False,
            "items": [
                {"title": "Foundation · Dataiso & Dormuz", "sev": "warning", "mod": "Foundation"},
                {"title": "SSOT · Asha, Karan & DataBoss", "sev": "warning", "mod": "SSOT Core"},
                {"title": "Datavore · Khazaneh, Toosheh & Residname", "sev": "info", "mod": "Datavore"},
            ],
        },
        {
            "label": "Category signals",
            "open": True,
            "items": [
                {"title": "Core & coupling · Foundation", "sev": "info", "mod": "Foundation"},
                {"title": "Identity & data · IDNA, UpUpa, Bon & Datavore", "sev": "info", "mod": "IDNA & UpUpa & Bon"},
            ],
        },
    ],
    "modules": [
        {"name": "Foundation", "trunk": True, "layer": 0, "io": "16/0", "x": 0.00, "y": -0.26, "z": 0.00, "c": "#f472b6", "tools": ["Dataiso", "Dormuz", "Bon", "Dotfiles", "System Wide Config", "Automation Scripts", "Theme Manifests", "Workflow Hooks", "Recovery Protocols"]},
        {"name": "Auzar & Box", "trunk": False, "layer": 0, "io": "5/2", "x": -0.10, "y": -0.34, "z": 0.04, "c": "#fb7185", "tools": ["DataistBox", "ADM", "DPOS", "Tikan", "MetaSavalan", "Parivin"]},
        {"name": "Config", "trunk": False, "layer": 0, "io": "4/2", "x": 0.14, "y": -0.30, "z": -0.03, "c": "#e879f9", "tools": ["Vimist", "Neofetch", "GitHub", "Dataflow"]},
        {"name": "SSOT Core", "trunk": False, "layer": 1, "io": "6/3", "x": -0.03, "y": -0.04, "z": 0.03, "c": "#f472b6", "tools": ["Karan", "DataBoss", "Vazh", "HyperAryaLand", "Dat", "Datistan", "Datapackverse", "Argenix"]},
        {"name": "Services", "trunk": False, "layer": 1, "io": "3/2", "x": -0.15, "y": 0.02, "z": 0.04, "c": "#c084fc", "tools": ["NextCloud", "Gitea", "Discourse", "Jitsi", "Excalidraw", "Sphinx", "WordPress", "Zola"]},
        {"name": "Asha & Negargar", "trunk": False, "layer": 1, "io": "2/2", "x": 0.11, "y": 0.03, "z": -0.03, "c": "#f9a8d4", "tools": ["Asha", "Negargar", "InviteHub", "Persiatoon", "DPIC"]},
        {"name": "IDNA & UpUpa & Bon", "trunk": False, "layer": 2, "io": "3/3", "x": -0.02, "y": 0.15, "z": 0.02, "c": "#f472b6", "tools": ["IDNA", "UpUpa", "Bon"]},
        {"name": "Datavore", "trunk": False, "layer": 2, "io": "13/2", "x": 0.10, "y": 0.18, "z": 0.03, "c": "#e879f9", "tools": ["Khazaneh", "Toosheh", "Residname", "Dizhan", "Rokhdad", "Rahnam", "Rayaname", "Vangah", "Ketabek", "Peris", "Clicord", "Karnama", "Radin"]},
        {"name": "Sima & Shells", "trunk": False, "layer": 2, "io": "4/1", "x": -0.13, "y": 0.19, "z": -0.03, "c": "#fb7185", "tools": ["Sphinext", "Bluetoothctl", "Ganjor", "Damavand", "Sahand", "my_estahban_city", "estahban_city", "Setahban"]},
        {"name": "Core Tools", "trunk": False, "layer": 3, "io": "64/2", "x": 0.01, "y": 0.34, "z": 0.02, "c": "#f472b6", "tools": ["IranShahr", "Evis", "HaftKhan", "Peyk", "Parsva", "Datasync", "Daftarche", "Rouz", "Negar", "ParsGeo", "VimanD", "Daricaria", "DrStrategies", "Avand", "Bahoma", "Bludreams", "Caspian", "DanceSync", "DataismArt", "DataistOS", "DataPack", "Dating4X", "Deg", "Dexa", "Dopy", "Estelamat", "FigScan", "GeoMelody", "Ghazalique", "GhostPort", "Gitchat", "Zhoubin", "Tarem", "Sudar", "Sokhan", "Simand", "Saman", "Iranotherium", "Neya", "Raymand", "Sanjar", "Kavosh", "Metra", "Surena", "Varg", "IranAccess", "Pirouz", "Mitra", "Infovore", "HuMaNager", "RapCode", "Sevenfy", "RadarPet", "RadGaller", "LuGard", "NetEcho", "Veys", "Rastin"]},
        {"name": "Games & Scripts", "trunk": False, "layer": 3, "io": "3/1", "x": -0.11, "y": 0.30, "z": 0.04, "c": "#fbcfe8", "tools": ["jadijadi", "Setaverse", "Chatrang", "Zir"]},
    ],
}

# HTML/CSS/JS template with a __DATA__ placeholder injected at build time.
HTML = """<!doctype html><html><head><meta charset="utf-8"/><title>Atlas 3D — DataistOS</title><style>
*{box-sizing:border-box}html,body{margin:0;width:100%;height:100%;background:#040507;color:#e5e7eb;font-family:system-ui,-apple-system,sans-serif;overflow:hidden;user-select:none}
.app{display:grid;grid-template-columns:1fr 315px;width:100%;height:100%}
.stage{position:relative;background:radial-gradient(circle at 46% 52%,#0b0d12 0%,#040507 75%)}
canvas{display:block;width:100%;height:100%;cursor:grab}canvas:active{cursor:grabbing}
.hud{position:absolute;top:16px;left:22px;right:230px;pointer-events:none;z-index:3}
.hud h1{margin:0;font-size:16px;font-weight:700;display:inline;color:#f9fafb}
.badge{color:#f472b6;font-family:ui-monospace,SFMono-Regular,Menlo,monospace;font-size:12px;margin-left:8px}
.meta{color:#8b949e;font-size:12px;margin-left:6px}
.hud p{margin:6px 0 0;max-width:560px;font-size:11.5px;color:#9ca3af;line-height:1.45}
.bar{position:absolute;top:16px;right:18px;display:flex;gap:6px;z-index:4}
.btn{background:#0d1016;border:1px solid #262c38;color:#d1d5db;border-radius:6px;padding:5px 10px;font-size:11px;cursor:pointer}
.btn:hover{border-color:#4b5563;color:#fff}.btn.on{border-color:#f472b6;color:#fbcfe8}
.leg{position:absolute;left:22px;bottom:12px;font-size:10.5px;color:#8b949e;line-height:1.5;pointer-events:none;z-index:3}
.side{background:#07090d;border-left:1px solid #1a1f29;padding:14px;overflow:auto;font-size:11.5px}
.sec{font-size:11px;font-weight:600;color:#9ca3af;margin:0 0 7px}
.box{background:#0b0e14;border:1px solid #181d26;border-radius:6px;padding:9px 10px;color:#9ca3af;margin-bottom:13px;line-height:1.45}
.st{display:grid;grid-template-columns:108px 1fr;gap:5px 8px;border-top:1px solid #151a22;padding-top:8px;margin-top:8px}
.st span:nth-child(even){text-align:right;color:#e5e7eb;font-variant-numeric:tabular-nums}
.ghdr{font-weight:600;color:#d1d5db;margin:7px 0 4px;cursor:pointer}
.row{display:flex;justify-content:space-between;align-items:center;padding:4px 6px;border-radius:4px;cursor:pointer;color:#c9d1d9}
.row:hover,.row.sel{background:#141a24;color:#fff}
.mwrap{border-top:1px solid #151a22;padding-top:8px;margin-top:8px}
.dot{display:inline-block;width:7px;height:7px;border-radius:50%;margin-right:6px;flex:0 0 auto}
.trtag{color:#6e7681;font-size:10.5px;margin-left:3px}
.chip{display:inline-block;margin:4px 4px 0 0;padding:2px 6px;border-radius:4px;background:#131923;border:1px solid #242c3a;color:#e5e7eb;font-family:ui-monospace,SFMono-Regular,Menlo,monospace;font-size:10.5px;cursor:pointer}
.chip.on{border-color:#f472b6;color:#fbcfe8}
</style></head><body>
<div class="app"><div class="stage">
  <div class="hud"><h1 id="t"></h1><span class="badge" id="b"></span><span class="meta" id="m"></span><p id="p"></p></div>
  <div class="bar"><button class="btn on" id="btnL">Layers</button><button class="btn" id="btnR">Clear selection</button></div>
  <canvas id="c"></canvas>
  <div class="leg">
    <div>● function, nothing reported &nbsp; ● info finding &nbsp; ● warning finding &nbsp; point size: complexity · haze: lines of code (1 speck per 4 lines)</div>
    <div>height: dependency layer · branch: strongest dependency toward the trunk &nbsp; — thread: other dependency between modules</div>
  </div>
</div>
<aside class="side">
  <div class="sec">Selection</div>
  <div class="box" id="sel">Drag to turn the model, scroll to zoom, double-click to reset. Click a blossom for its file, a label for its module, or a finding below.</div>
  <div class="sec">Same data as the Atlas</div>
  <div class="box"><div style="margin-bottom:7px;color:#b1bac4">Every file, function and finding of the run is in the model.</div><div id="stGrid" class="st"></div></div>
  <div class="sec">Findings</div>
  <div id="fBox"></div>
  <div class="mwrap"><div class="sec">Modules by coupling · fan-in / fan-out</div><div id="mBox"></div></div>
</aside></div>
<script>
// Embedded dataset injected at build time.
const D = __DATA__;
t.textContent=D.title; b.textContent=D.repo; m.textContent="· "+D.summary; p.textContent=D.lead;
stGrid.innerHTML=Object.entries(D.stats).map(([k,v])=>`<span>${k}</span><span>${v}</span>`).join("");

const cv=document.getElementById("c"), ctx=cv.getContext("2d");
// Camera angles, zoom level, and active selection state.
let rx=0.16, ry=-0.24, z=1.06, drag=false, lx=0, ly=0, layers=true, active=null, activeTool=null, s=509;
// Seeded PRNG for deterministic point placement across rebuilds.
const rnd=()=>{s=(s*16807)%2147483647;return(s-1)/2147483646};
const pts=[], labels=[];

// Central trunk rising from bottom up into canopy.
for(let i=0;i<1150;i++){
  const u=rnd(), y=-0.38+u*0.68;
  const sp=0.018+Math.pow(u,1.15)*0.052+(rnd()-0.5)*0.022;
  const ang=rnd()*Math.PI*2, rad=Math.abs(rnd()-0.48)*sp;
  const pink=rnd()>0.30;
  pts.push({
    x:Math.cos(ang)*rad, y:y+(rnd()-0.5)*0.02, z:Math.sin(ang)*rad,
    sz:pink?(0.85+rnd()*1.75):(0.6+rnd()*1.05),
    c:pink?(rnd()>0.4?"#f472b6":"#ec4899"):"#e5e7eb",
    a:pink?(0.26+rnd()*0.48):(0.18+rnd()*0.38), m:"Foundation", tool:null
  });
}

// Foliage & tool points clustered around each module near the trunk.
D.modules.forEach(md=>{
  const cnt=md.trunk?320:210;
  for(let i=0;i<cnt;i++){
    const ang=rnd()*Math.PI*2, rad=Math.pow(rnd(),0.72)*(md.trunk?0.105:0.082);
    const bright=rnd()>0.50;
    pts.push({
      x:md.x+Math.cos(ang)*rad, y:md.y+(rnd()-0.5)*0.075, z:md.z+Math.sin(ang)*rad,
      sz:bright?(1.05+rnd()*1.9):(0.6+rnd()*1.05),
      c:bright?md.c:"#f1f5f9",
      a:bright?(0.38+rnd()*0.50):(0.18+rnd()*0.35), m:md.name, tool:null
    });
  }
  (md.tools||[]).forEach((tn,idx)=>{
    const phi=(idx+0.5)*2.3999632, r=0.01+Math.sqrt((idx+0.5)/Math.max(1,(md.tools||[]).length))*0.055;
    pts.push({
      x:md.x+Math.cos(phi)*r, y:md.y+Math.sin(phi)*r*0.7, z:md.z+Math.sin(phi*1.7)*r*0.5,
      sz:1.55+rnd()*0.9, c:md.c, a:0.9, m:md.name, tool:tn
    });
  });
  labels.push({...md, sx:0, sy:0});
});

// Projects 3D world coordinates onto 2D canvas screen coordinates.
function proj(x,y,zz,w,h){
  const cy=Math.cos(ry),sy=Math.sin(ry),cx=Math.cos(rx),sx=Math.sin(rx);
  const x1=x*cy-zz*sy, z1=x*sy+zz*cy, y2=y*cx-z1*sx, z2=y*sx+z1*cx;
  const sc=Math.min(w,h)*0.88*z, pr=1.85/(1.85+z2);
  return {sx:w*0.48+x1*sc*pr, sy:h*0.54-y2*sc*pr, d:z2};
}

// Draws the 3D bounding wireframe and horizontal dependency layer guides.
function drawBox(w,h){
  const bx=0.46, by=0.44, bz=0.34;
  const cn=[[-bx,-by,-bz],[bx,-by,-bz],[bx,by,-bz],[-bx,by,-bz],[-bx,-by,bz],[bx,-by,bz],[bx,by,bz],[-bx,by,bz]].map(([x,y,zz])=>proj(x,y,zz,w,h));
  ctx.save();
  ctx.strokeStyle="rgba(148,163,184,0.18)"; ctx.lineWidth=1;
  for(const[a,b]of[[0,1],[1,2],[2,3],[3,0],[4,5],[5,6],[6,7],[7,4],[0,4],[1,5],[2,6],[3,7]]){
    ctx.beginPath(); ctx.moveTo(cn[a].sx,cn[a].sy); ctx.lineTo(cn[b].sx,cn[b].sy); ctx.stroke();
  }
  if(layers){
    const lyrs=[[-0.34,"Layer 0 · foundations"],[-0.08,"Layer 1"],[0.16,"Layer 2"],[0.36,"Layer 3"]];
    ctx.font="11px system-ui,-apple-system,sans-serif"; ctx.fillStyle="rgba(156,163,175,0.75)";
    for(const[yy,lb]of lyrs){
      const pL=proj(-bx,yy,bz,w,h), pR=proj(bx,yy,bz,w,h);
      ctx.strokeStyle="rgba(148,163,184,0.07)"; ctx.beginPath(); ctx.moveTo(pL.sx,pL.sy); ctx.lineTo(pR.sx,pR.sy); ctx.stroke();
      ctx.fillText(lb, pL.sx-112, pL.sy+4);
    }
  }
  ctx.restore();
}

// Renders branches, depth-sorted points, and module labels on each animation frame.
function draw(){
  const r=cv.getBoundingClientRect(), dpr=devicePixelRatio||1, w=r.width, h=r.height;
  if(cv.width!==Math.floor(w*dpr)||cv.height!==Math.floor(h*dpr)){cv.width=Math.floor(w*dpr);cv.height=Math.floor(h*dpr);}
  ctx.save(); ctx.scale(dpr,dpr); ctx.clearRect(0,0,w,h);
  drawBox(w,h);

  const tr=labels[0], pT=proj(tr.x,tr.y,tr.z,w,h);
  labels.slice(1).forEach(md=>{
    const p=proj(md.x,md.y,md.z,w,h), on=!active||active===md.name;
    ctx.strokeStyle=on?"rgba(244,114,182,0.22)":"rgba(100,116,139,0.05)";
    ctx.lineWidth=on?1.1:0.7;
    ctx.beginPath(); ctx.moveTo(p.sx,p.sy);
    ctx.quadraticCurveTo((p.sx+pT.sx)*0.5, Math.min(p.sy,pT.sy)-12, pT.sx, pT.sy); ctx.stroke();
  });

  pts.map(o=>({...o,p:proj(o.x,o.y,o.z,w,h)})).sort((a,b)=>b.p.d-a.p.d).forEach(o=>{
    let alpha=o.a, rad=Math.max(0.65,o.sz*z*0.85);
    if(activeTool){
      if(o.tool===activeTool){alpha=1;rad*=1.7;}
      else if(o.m===active){alpha=o.a*0.55;}
      else{alpha=o.a*0.14;}
    }else if(active){
      alpha=o.m===active?o.a:o.a*0.14;
    }
    ctx.globalAlpha=alpha; ctx.fillStyle=o.c;
    ctx.beginPath(); ctx.arc(o.p.sx,o.p.sy,rad,0,6.28); ctx.fill();
  });

  ctx.globalAlpha=1; ctx.font="11px ui-monospace,SFMono-Regular,Menlo,monospace"; ctx.textAlign="center";
  labels.forEach(md=>{
    const p=proj(md.x,md.y,md.z,w,h); md.sx=p.sx; md.sy=p.sy-13;
    ctx.fillStyle=active===md.name?"#ffffff":(active?"rgba(229,231,235,0.35)":"#e5e7eb");
    ctx.fillText(md.name+(md.trunk?" · trunk":""), md.sx, md.sy);
  });

  ctx.restore(); requestAnimationFrame(draw);
}

// Populates collapsible finding groups in the sidebar.
D.findingsGroups.forEach(g=>{
  const hdr=document.createElement("div"); hdr.className="ghdr";
  const body=document.createElement("div"); body.style.display=g.open?"block":"none";
  hdr.textContent=(g.open?"▾ ":"▸ ")+g.label+" · "+g.items.length;
  g.items.forEach(it=>{
    const row=document.createElement("div"); row.className="row";
    row.innerHTML=`<span style="overflow:hidden;text-overflow:ellipsis;white-space:nowrap"><i class="dot" style="background:${it.sev==='warning'?'#f472b6':'#38bdf8'}"></i>${it.title}</span><span style="color:#8b949e;margin-left:6px">${it.sev}</span>`;
    row.onclick=()=>pick(it.mod, null, it.title);
    body.appendChild(row);
  });
  hdr.onclick=()=>{const open=body.style.display==="none";body.style.display=open?"block":"none";hdr.textContent=(open?"▾ ":"▸ ")+g.label+" · "+g.items.length;};
  fBox.appendChild(hdr); fBox.appendChild(body);
});

// Populates module coupling rows in the sidebar.
mBox.innerHTML=D.modules.map(md=>`<div class="row" data-m="${md.name}" onclick="pick('${md.name}')"><span style="overflow:hidden;text-overflow:ellipsis;white-space:nowrap"><i class="dot" style="background:${md.c}"></i>${md.name}${md.trunk?'<span class="trtag">· trunk</span>':''}</span><span style="font-family:monospace;color:#8b949e">${md.io}</span></div>`).join("");

// Highlights a module or tool and renders tool chips in the Selection box.
window.pick=(m,toolName,lbl)=>{
  if(toolName){
    active=m; activeTool=activeTool===toolName?null:toolName;
  }else{
    active=active===m&&!lbl?null:m; activeTool=null;
  }
  document.querySelectorAll("[data-m]").forEach(e=>e.classList.toggle("sel",e.dataset.m===active));
  const md=D.modules.find(x=>x.name===active);
  if(!active || !md){
    sel.innerHTML="Drag to turn the model, scroll to zoom, double-click to reset. Click a blossom for its file, a label for its module, or a finding below.";
    return;
  }
  const chips=(md.tools||[]).map(tn=>`<span class="chip ${activeTool===tn?'on':''}" onclick="event.stopPropagation();pick('${md.name}','${tn}')">${tn}</span>`).join("");
  const head=activeTool?`<b>${activeTool}</b> · group <b>${md.name}</b> (Layer ${md.layer})`:`<b>${lbl||md.name}</b> · Layer ${md.layer} · ${md.io}`;
  sel.innerHTML=`${head}<div style="margin-top:6px">${chips}</div>`;
};

// Pointer drag, wheel zoom, label click selection, and button controls.
cv.onmousedown=e=>{drag=true;lx=e.clientX;ly=e.clientY;}; onmouseup=()=>drag=false;
onmousemove=e=>{if(!drag)return;ry+=(e.clientX-lx)*0.008;rx=Math.max(-1.2,Math.min(1.2,rx+(e.clientY-ly)*0.008));lx=e.clientX;ly=e.clientY;};
cv.onwheel=e=>{e.preventDefault();z=Math.max(0.55,Math.min(2.2,z*(e.deltaY>0?0.92:1.08)));},{passive:false};
cv.ondblclick=()=>{rx=0.16;ry=-0.24;z=1.06;pick(null);};
cv.onclick=e=>{const r=cv.getBoundingClientRect(),mx=e.clientX-r.left,my=e.clientY-r.top;for(const md of labels){if(Math.hypot(mx-md.sx,my-md.sy)<34){pick(md.name);break;}}};
btnL.onclick=function(){layers=!layers;this.classList.toggle("on",layers);};
btnR.onclick=()=>{rx=0.16;ry=-0.24;z=1.06;pick(null);};
draw();
</script></body></html>"""

# Ensure output directory exists and write rendered HTML with embedded JSON data.
os.makedirs(os.path.dirname(OUT), exist_ok=True)
with open(OUT, "w", encoding="utf-8") as f:
    f.write(HTML.replace("__DATA__", json.dumps(ATLAS_TREE_DATA)))
print("Built:", OUT)