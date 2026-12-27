
'use strict';
const $=s=>document.querySelector(s), page=$('#page'),nav=$('#nav');
const paths={
 home:'M3 10 12 3l9 7v11h-6v-7H9v7H3Z',
 quests:'M5 5h14v15H5ZM9 3h6v4H9ZM8 12l1 1 2-3m2 2h3m-8 4h8',
 monsters:'M3 3l7 4 2-4 2 4 7-4-2 8 2 4-5 2-4 5-4-5-5-2 2-4ZM7 11l3 2m7-2-3 2m-4 4h4',
 items:'M9 6V3h6v3M8 3h8m-7 3C9 10 4 10 4 16a6 6 0 0 0 6 5h4a6 6 0 0 0 6-5c0-6-5-6-5-10ZM5 14c4-3 8 3 14 0M9 7h6',
 locations:'M3 6l6-3 6 3 6-3v15l-6 3-6-3-6 3ZM9 3v15m6-12v15',
 buddies:'M4 11 3 3l6 4q3-1 6 0l6-4-1 8q4 9-8 10Q0 20 4 11ZM8 12v1m8-1v1m-5 3 1 1 1-1M2 15l4 1m16-1-4 1',
 guides:'M12 6Q6 2 2 4v15q5-2 10 1 5-3 10-1V4q-5-2-10 2v14M6 9l2 1m-2 3 2 1m8-4 2-1m-2 5 2-1',
 saved:'M6 3h12v18l-6-4-6 4Z',search:'M17 17l5 5M19 11a8 8 0 1 1-16 0 8 8 0 0 1 16 0',
 back:'M20 12H4m7-7-7 7 7 7',next:'m9 5 7 7-7 7',check:'m4 12 5 5L20 6',weapons:'m5 15 10-11 6-1-1 6-11 10m-6-6 8 8m-4-4-5 5',info:'M12 11v6m0-10v.2M22 12a10 10 0 1 1-20 0 10 10 0 0 1 20 0'
};
const colors={quests:'#ffb468',monsters:'#ff8977',items:'#65dbc4',locations:'#7ac7ef',buddies:'#d5acf5',guides:'#e5ce8c',weapons:'#c2ccea'};
const icon=(t,fill=false)=>`<svg viewBox="0 0 24 24" aria-hidden="true" ${fill?'style="fill:currentColor"':''}><path d="${paths[t]}"/></svg>`;
const esc=t=>String(t==null?'':t).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
const uniq=a=>Array.from(new Set(a)), keys=Object.keys(D), cat=k=>({q:'quests',r:'quests',i:'items',s:'monsters',m:'monsters',p:'locations',g:D[k]&&D[k].c==='Buddies'?'buddies':'guides',w:'weapons'})[k[0]];
const listOf=t=>keys.filter(k=>cat(k)===t), quests=listOf('quests').filter(k=>k[0]=='q'), requests=listOf('quests').filter(k=>k[0]=='r'),monsters=listOf('monsters'),items=listOf('items'),maps=listOf('locations'),name=k=>D[k]?D[k].n:'',place=n=>maps.find(k=>name(k)===n);
const index={}, farms={}, loot={}, rewards={}, crafted={}, targets={};
function push(o,k,x){(o[k]||(o[k]=[])).push(x)}
for(let k of maps)for(let pt of D[k].pts) for(let rank in pt[3])for(let i of pt[3][rank]){
 let a=farms[i]||(farms[i]={});let b=a[k]||(a[k]={}); push(b,rank,pt)
}
for(let k of monsters)for(let rank in D[k].d)for(let [i,method,ct,rate] of D[k].d[rank])push(loot,i,[k,rank,method,ct,rate]);
for(let k of quests){
 for(let [i,ct,rate,t] of D[k].d)push(rewards,i,[k,ct,rate,t]);
 for(let id of uniq(D[k].m.map(v=>v[0])))push(targets,id,k)
}
for(let k of items)for(let [,ing] of D[k].make||[])for(let i of ing)push(crafted,i,k);
const normalize=s=>s.toLowerCase().replace(/[^a-z0-9+]/g,'');
for(let k of keys){
 let d=D[k],s=[d.n,d.c,d.r,d.p,d.o,d.who,d.win,d.ramp?'rampage':'',k[0]=='q'?d.m.map(x=>name(x[0])).join(' '):'',d.sections?JSON.stringify(d.sections):'',cat(k)=='buddies'?'palico palamute':''];
 index[k]=[normalize(d.n),normalize(s.join(' '))];
}
let saved=[],done=[],recent=[],stack=[],v={id:'home'},toastId;
try{[saved,done,recent]=JSON.parse(localStorage.hunter||'[[],[],[]]').map(a=>a.filter(i=>D[i]))}catch(e){}
function store(){try{localStorage.hunter=JSON.stringify([saved,done,recent])}catch(e){say('Local storage is unavailable')}}
function say(t){$('#toast').textContent=t;$('#toast').style.opacity=1;clearTimeout(toastId);toastId=setTimeout(()=>$('#toast').style.opacity=0,1700)}
const title=t=>t[0].toUpperCase()+t.slice(1),heading=t=>`<h2>${esc(t)}</h2>`,box=s=>`<div class="box">${s}</div>`,note=s=>`<p class="pad">${esc(s)}</p>`,steps=lines=>lines.filter(Boolean).map((s,i)=>`<div class="step"><span class="num">${i+1}</span><p>${esc(s)}</p></div>`).join(''),action=(t,body,cls='',label='')=>`<button class="${cls}" data-a="${esc(t)}" ${label?`aria-label="${esc(label)}"`:''}>${body}</button>`,jump=(id,s,cls='')=>action('go:'+id,s,cls),stats=arr=>`<div class="metrics">${arr.map(([a,b])=>`<div class="stat"><b>${esc(a)}</b><small>${esc(b)}</small></div>`).join('')}</div>`;
function sub(k){
 let x=D[k];switch(k[0]){
 case 'q':return `${x.c==='Village'?'':x.c+' · '}${x.r}★ · ${x.p}`;
 case 'r':return `Request · ${x.who}`;
 case 'p':return x.pts.length?`${x.pts.length} gathering points`:'Special locale';
 case 'i':return x.c+' · Rarity '+x.ra;
 case 'm':case 's':return x.c+(x.th>0?' · Threat '+x.th:'');
 default:return x.c;
 }}
function row(k,desc,meta=''){
 if(!D[k])return '';
 let t=cat(k),fin=done.includes(k);
 return jump(k,`<span class="ico" style="color:${fin?'var(--teal)':colors[t]}">${icon(fin?'check':t)}</span><span class="grow"><b>${esc(name(k))}</b><small>${esc(desc==null?sub(k):desc)}</small></span>${meta?`<span class="pill">${esc(meta)}</span>`:saved.includes(k)?'<span class="tint">'+icon('saved',true)+'</span>':icon('next')}`,'row')
}
function list(a){return a.length?`<div class="list">${a.join('')}</div>`:''}
const links=(a,t='')=>a.length?(t?heading(t):'')+list(a.map(k=>row(k))):'';
function fold(t,body){return `<details><summary>${esc(t)}</summary>${body}</details>`}
function pageTop(t,k){return `<div class="top">${action('back',icon('back'),'icon','Go back')}<strong>${esc(t)}</strong>${k?action('save',icon('saved',saved.includes(k)),'icon',saved.includes(k)?'Remove bookmark':'Bookmark'):action('go:search',icon('search'),'icon','Search everything')}</div>`}
function home(){
 let cleared=quests.filter(k=>done.includes(k)).length;
 return `<div class="hero"><em>Monster Hunter Rise</em><h1>Hunter’s<br>Field Guide</h1><div class="flex"><span class="dot"></span>Available offline</div></div>`+jump('search',icon('search')+'Search quests, monsters, items…','search')+
 `<div class="between"><h2>Explore</h2>${jump('gabout',icon('info'),'icon')}</div><div class="cards">`+
 ['quests','monsters','items','locations','buddies','guides'].map((t,i)=>jump(t,`<span style="color:${colors[t]}">${icon(t)}</span><b>${title(t)}</b><small>${['701 quests','112 monsters','1,764 items','13 locales','Palico & more','14 weapons'][i]}</small>`,'card')).join('')+`</div>`+
 `<div class="between"><h2>Quest progress</h2>${action('go:cleared','View log '+ '›','text')}</div>`+
 `<div class="box" style="margin-top:0"><div class="between"><strong>${cleared} <span class="small" style="display:inline">of 701 cleared</span></strong><span class="good">${(cleared/701*100).toFixed(cleared&&cleared<7?1:0)}%</span></div><div class="progress"><div style="width:${100*cleared/701}%"></div></div></div>`+
 links(recent.slice(0,3),'Recently viewed')+links(['gstart','gpath','gcat','gcapture'],'Hunter essentials')+links(['gabout'],'Guide information')
}
const chips=(arr,key,cur)=>`<div class="bar">${arr.map(t=>action('pick:'+key+':'+t,esc(t),'chip '+(t===cur?'on':''))).join('')}</div>`;
function sel(arr,key,def){return `<select aria-label="${esc(def)}" data-filter="${key}"><option value="">${esc(def)}</option>`+arr.map(x=>`<option ${v[key]===x?'selected':''} value="${esc(x)}">${esc(x)}</option>`).join('')+'</select>'}
function listing(t){
 let titleText=({cleared:'Quest log',search:'Search all',saved:'Saved entries',buddies:'Palico & buddies'})[t]||title(t);
 let bar=t==='search'?`<div class="top">${action('back',icon('back'),'icon','Back')}<strong>Search the guide</strong><span class="icon"></span></div>`:pageTop(titleText);
 let input=`<label class="search">${icon('search')}<input id="find" aria-label="Search" type="search" autocomplete="off" placeholder="${t==='search'?'Try Rathian, Honey or HR 7':t==='quests'?'Quest, monster or location':'Search '+titleText.toLowerCase()}" value="${esc(v.text||'')}"></label>`;
 let filters='';
 if(t==='quests')filters=chips(['All','Village','Hub','Request','Event','Arena','Challenge','Training','Master','Story','Follower','Survey','Anomaly'], 'cat', v.cat||'All')+
 `<div class="filters">${sel(['Rise','Sunbreak'],'game','Game')}${sel(uniq(quests.map(k=>D[k].r+'★')),'rank','Tier')}${sel(['Uncleared','Cleared','Milestones','Rampage','Capture','Delivery'],'kind','Type')}</div>`;
 if(t==='monsters')filters=chips(['All','Large','Small','Rise','Sunbreak only','Elder Dragon','Apex'],'cat',v.cat||'All');
 if(t==='items')filters=chips(['All','Craftable',...uniq(items.map(k=>D[k].c))],'cat',v.cat||'All');
 if(t==='guides')filters=chips(['All','Essentials','Progression','Sunbreak','Weapons','Reference'],'cat',v.cat||'All');
 if(t==='search'||t==='saved')filters=chips(['All','Quests','Monsters','Items','Buddies','Guides','Locations','Weapons'],'cat',v.cat||'All');
 return bar+input+filters+'<section id="results">'+results()+'</section>'
}
function results(){
 let t=v.id,c=v.cat||'All',s=normalize(v.text||''),a;
 if(t==='search'&&!s&&c==='All')return links(recent.slice(0,5),'Recent')+links(['m089_00','i0007','gcat','q000102','gcapture'],'Quick lookups');
 if(t==='quests'){
 a=quests.concat(requests).filter(k=>{
 const x=D[k];if(c!=='All'&&x.c!==c||v.game&&x.base!==(v.game==='Rise')||v.rank&&x.r+'★'!==v.rank)return false;
 return !v.kind||({'Uncleared':!done.includes(k),Cleared:done.includes(k),Milestones:!!x.milestone,Rampage:!!x.ramp,Capture:x.o.startsWith('Capture'),Delivery:x.o.startsWith('Deliver')})[v.kind]})
 }else if(t==='saved'||t==='search')a=(t==='saved'?saved:keys).filter(k=>c==='All'||title(cat(k))===c)
 else if(t==='cleared')a=done;
 else if(t==='guides')a=listOf('guides').concat(listOf('weapons')).filter(k=>c==='All'||D[k].c===c)
 else a=listOf(t).filter(k=>c==='All'||D[k].c===c||c==='Large'&&k[0]==='m'||c==='Small'&&k[0]==='s'||c==='Rise'&&D[k].base||c==='Sunbreak only'&&!D[k].base||c==='Apex'&&name(k).startsWith('Apex')||c==='Craftable'&&D[k].make);
 if(t==='items'||t==='monsters')a.sort((a,b)=>name(a).localeCompare(name(b)));
 if(s){
 const score=k=>index[k][0]===s?0:index[k][0].startsWith(s)?1:index[k][0].includes(s)?2:3;
 a=a.filter(k=>index[k][1].includes(s)).sort((a,b)=>score(a)-score(b))
 }
 if(!a.length){
 let msg=t==='saved'&&!saved.length?'Tap the bookmark on an entry to save it here.':t==='cleared'&&!done.length?'Open a quest and mark it cleared to start your log.':'Try a shorter search or reset your filters.';
 return `<div class="empty"><b>${msg.startsWith('Try')?'No matches':'Nothing here yet'}</b><p>${msg}</p>${msg.startsWith('Try')?action('reset','Reset filters','text'):jump('quests','Browse quests','text')}</div>`
 }
 let n=v.limit||45;
 return `<div class="between"><small class="pad">${a.length.toLocaleString('en-US')} ${a.length===1?'entry':'entries'}</small>${(s||c!=='All'||v.rank||v.game||v.kind)?action('reset','Reset','text'):''}</div>`+list(a.slice(0,n).map(k=>row(k)))+(a.length>n?action('more','Load more','btn checked'):'')
}


const training={
 q030101:['Talk to Utsushi at camp and collect the supplies he points out.','Follow the on-screen markers and practice Wirebug movement where prompted. Stay close to the instructor between tasks.','Complete the combat exercise, carve the small monsters and speak to Utsushi again.'],
 q030102:['Meet Utsushi and collect the Puppet Spider when prompted.','Use the spider near the marked monster and attack or interact to ride. Try moving, attacking and evading when the prompts appear.','Launch the monster into a wall. Use the recovery prompt to keep riding, then finish the remaining practice prompts.'],
 q030103:['Follow Utsushi’s prompts and check your supply items for a trap and tranquilizers.','Weaken the Arzuros until the capture indicator appears. Stop attacking.','Lure it into the trap and use two Tranq Bombs against its body.'],
 q335101:['Follow Utsushi’s lesson. Check the red and blue scrolls for the assigned Switch Skills.','Use the Switch Skill Swap prompt. Try the swapped skill, then swap again and follow with a direction and evade for a Swap Evade.','Finish the instructor prompts before leaving.']
}
const gathering={q000102:'Pick red fruit at Shimmering Red Berry bushes. Wisplanterns come from the same bushes but do not count.',q000103:'Search the marked Unique Mushroom Colony spots near trees and rocky ledges. Check above the trail if you seem to be standing on a marker.',q000204:'Inspect Oyster Beds along the shallow water. Follow the coast from one green marker to the next.',q000209:'Look for herds of Popo in the snowy lowlands. Slay and carve each Popo for a chance at a tongue. Rotate between herds while they respawn.',q000310:'Visit the special ingredient markers in the ruins. Use a Wiredash to reach ledges and check both sides of the river.',q000312:'Search the round cactus gathering points in the open desert. Check the plateau above you before entering a tunnel.',q000314:'Mine the marked unique points in the forest. Follow the river, then climb to the points on upper ledges.',q000410:'Look for the quest-specific ingredient points in the caverns. Toggle the map layer to avoid searching directly above a marker.',q000412:'Ride into the northern dunes. Hit the swimming Delex when they surface or flush them out with a Sonic Bomb. Carve each body for Monster Guts.',q000413:'Mine Scorched Ore along the lava flows. Follow the green markers and use the lower map layer to check underground deposits.',q060004:'Ride a Palamute around the ruins and collect the scattered picture pickups. Start with the lowland cluster, then climb for isolated markers.',q060005:'Ride through the lines of gold rings. Stay on a continuous trail and use wirebugs for airborne groups. Aim for a fast clear for the time-based rewards.'}
const route={
 'Shrine Ruins':'Follow the river out of camp. Use the ruined walls to climb for Spiribirds and drop back to the river for a fast northbound route.',
 'Sandy Plains':'Check the layer of the target first. Ride across the dunes for surface areas or enter a ravine to reach the underground passages.',
 'Frost Islands':'Travel across shallow water for speed. Climb the rocky ridges for birds and check the caves if a marker sits under a cliff.',
 'Flooded Forest':'Use the waterways to travel between zones. Tall ruins and the pyramid have several levels, so check elevation before taking a long detour.',
 'Lava Caverns':'Switch map layers at the entrance. Use the slopes and tunnels for the lower caverns and ridge paths for surface targets.',
 Jungle:'Follow the beach around the perimeter or cut through the central caves. Climb the big tree for high gathering points.',
 Citadel:'Check whether the target is in the ruins, forest or snowy heights before leaving camp. Save a wirebug for climbing the broken walls.',
 Arena:'Check the gate switch before engaging. When two targets overlap, separate them with the fence if the switch is available.',
 'Red Stronghold':'Set up automatic defenses along the lane, then cover the gate with a manned installation.',
 'Infernal Springs':'Look for a rainbow Spiribird before entering. Keep the fight away from the walls to preserve escape space.',
 'Coral Palace':'Look for updrafts and rising platforms. Time your movement around the electric rings.',
 'Yawning Abyss':'Collect the available supplies before dropping in. Watch for falling rocks and listen for the siege weapon cue.',
 'Forlorn Arena':'Collect buffs at the entrance. Leave room behind you for a running dive across the open floor.'
}
const cap='Stop attacking at the blue capture icon. Place a suitable trap, lure the target onto it and use two Tranq Bombs right beside its body.';
const startTip={'q365201':'Any one of the three Jyuratodus completes the objective. Pick the closest and keep it away from the other two.','q010703':'Host unlock at HR 20.','q010704':'Host unlock at HR 30.','q010705':'Host unlock at HR 40.','q010706':'Host unlock at HR 50. Start with Ibushi above ground, then follow the transition to the lower arena for Narwa.','q010707':'Host unlock at HR 100.','q000603':'This is a Village 6★ challenge with High Rank monsters. Upgrade your armor before starting.','q315100':'After Serpent Goddess of Thunder, talk to Rondine at the Kamura entrance with Sunbreak installed.','q060117':'Either Rajang satisfies the single hunt. The one in area 5 is the more dangerous option.'}
function walk(k,x){
 if(training[k])return training[k];
 let a=[],ms=uniq(x.m.map(t=>t[0])),first=D[ms[0]],arena=['Arena','Challenge'].includes(x.c);
 if(startTip[k])a.push(startTip[k]);
 if(x.ramp)return ['Fill automatic slots before the first wave. Cover the gate with a ballista and prioritize blue gate crashers.',`Watch the wave leaders in sequence: ${x.m.map(t=>name(t[0])).join(' → ')}. Save strong allies for the last wave.`,'Switch to your weapon during the Counter Signal. Move to the final gate if the front line falls and fire heavy installations as the leader stops.',D[x.m[x.m.length-1][0]].tip];
 if(x.t==='0')return ['Choose a gathering target in the detailed map icon list. Empty spare pouch slots at camp before leaving.',route[x.p],'Return to the tent to deposit items if needed. Use Complete Quest from the menu when you are ready to leave.'];
 if(gathering[k])return ['Open the detailed map in '+x.p+' and trace a loop through the marked areas.',gathering[k],'Check the objective counter after each pickup. Continue until the required total registers. These objectives count as you collect them.'];
 if(ms[0]&&ms[0][0]==='s')return [route[x.p],`Look for ${ms.map(name).join(' or ')} in the marked areas. ${ms.length>1?'Both kinds contribute to the shared total. ':''}Use quick attacks to clear each group.`, 'Rotate to another marked pack as the first respawns. Check the slay counter before stopping to carve.'];
 let capture=x.o.startsWith('Capture');
 a.push(arena?'Pick a preset with a weapon you know. Check its items, skills and ammunition before entering. The clock matters for the arena grade.':capture?'Pack two kinds of trap, spare materials and at least two Tranq Bombs. Keep heavy attacks in reserve near the end.':x.c==='Anomaly'?'Bring strong healing and take time to gather health buffs. Plan for a slay. Capture will not clear this quest.':route[x.p])
 if(x.c==='Follower'||x.c==='Survey')a.push('Let a follower draw attention while you reposition. Use the opening to heal, sharpen or attack a hard-to-reach part.');
 if(x.m.length>1&&!x.alt)a.push(x.p==='Arena'?'Keep the second target on the far side of the divider when possible. Focus on one at a time.':'Follow the appearance notes below. Focus on one target at a time and sharpen between fights. Use Wyvern Riding when two monsters meet.');
 for(let id of ms){
 let m=D[id],z=best(m,1);a.push(`${m.n} • ${m.tip}${z&&!z.startsWith('Zone')?' Cutting target — '+z.toLowerCase()+'.':''}`)
 }
 if(capture)a.push(first.n==='Rajang'?'A calm Rajang avoids pitfalls. Use a Shock Trap while calm or a Pitfall Trap during its golden rage, then use two Tranq Bombs while it is held.':cap)
 else if(x.c==='Anomaly')a.push(x.o.toLowerCase().includes('risen')?'Attack during recovery to break the Risen state. Keep moving through the empowered follow-up attacks.':'Break red clusters to interrupt the buildup. Withdraw when the red burst starts. Under Bloodblight, controlled hits recover health.')
 else if(x.o.startsWith('Slay')||arena||ms.every(i=>!canCap(i)))a.push('Finish the listed targets by damage. Carve during the return countdown and check the reward screen.')
 else if(x.o.toLowerCase().includes('slay'))a.push('Read the objective for each target. Finish every slay target by damage. A normal hunt target can be captured if susceptible.')
 else a.push('Slay the required targets or capture eligible ones when the blue icon appears. Carve severed parts before leaving the area.')
 return a
}
function requestWalk(k,x){
 let s=x.o,tip=({
 r001:'Cook Raw Meat on the BBQ Spit. Stop just as the meat turns brown after the tune, or use Motley Mix at the canteen.',
 r003:'Enter Low Rank Sandy Plains. Go to the underground den in area 11 and pick up the Herbivore Egg. Carry it back to the main camp supply box. A High Rank egg will not count.',
 r005:'Enter High Rank Shrine Ruins and climb to the nest in area 11. Carry one egg at a time to the supply box at main camp. Use Wiredashes to soften long drops.',
 r008:'Pick Shimmering Red Berries in the Shrine Ruins for Wisplanterns and search Oyster Beds in the Frost Islands for Boatshells.',
 r009:'Inspect Shining Rhino points in the Flooded Forest, Desert Roses in the Sandy Plains and Iridescent Ore in the Lava Caverns. Revisit the points after they refresh.',
 r025:'Sneak up behind a Gargwa in the Shrine Ruins and strike it once. Carry a dropped regular egg to the main camp supply box, then repeat.',
 r030:'Weaken an Arzuros in a hunt and follow it to its nest. Let it sleep, keep Buddies back and use the in-game camera before attacking.',
 r130:'Use Eurekacorns at the Buddy Dojo to expand memory slots on three different Buddies. Check each one has reached eight.',
 r151:'Go to the Frost Islands at night. Climb onto the shipwreck near area 8 and look out to sea. Wait for the giant silhouette and frame it in the camera.'
 })[k];
 return ['Check the request with '+x.who+' before heading out.',tip||(/picture|photograph/i.test(s)?'Select Camera from the action bar. Frame the named subject during the required action and wait for the recognition marker before taking the photo.':s.startsWith('Capture')?cap:s.startsWith('Slay')?'Start an expedition at the specified locale and rank. Cycle between small monster packs and check the request count in the menu.':s.includes('Palico')?'Hire the named type at the Buddy Scout. Equip it as your first Buddy, then complete three Master Rank quests with it.':s.includes('Side Quests')?'Register optional subquests at a quest counter. Pick ones you can complete on the same outing and collect the rewards.':s.includes('Forge')?'Take monster scraps to the Buddy Smithy and forge new Palamute pieces. Check your total after each batch.':s.includes('Hire')?'Visit Iori in Buddy Plaza. Hire recruits, complete a hunt to refresh the list, then repeat.':s.includes('Raise')?'Enroll your Palamute at the Buddy Dojo. Train between quests and check its level at the Buddy Board.':s.includes('Discover')?'Visit several locales. Approach unfamiliar endemic life and register new species in your notes.': 'Open the material entries below for ranks and sources. Check the quantities in your item box before reporting back.'),'Check the request log and report to '+x.who+' for '+x.win+'.']
}
function quest(k,x){
 let r=k[0]==='r',fin=done.includes(k),m=x.m;
 let s=note(x.o)+(r?box(`<small>Requested by</small><b>${esc(x.who)}</b><small style="margin-top:9px">Reward</small><b>${esc(x.win)}</b>`):list([row(place(x.p),x.req||'View location')])+(!x.ramp&&x.t!=='0'?stats([[x.t+' min','Time limit'],[x.f,'Faint limit'],[x.z,'Reward']]):''));
 s+=action('done',icon('check')+(fin?'Cleared · tap to undo':'Mark as cleared'),'btn '+(fin?'checked':''));
 if(x.times&&x.times.length)s+=box('Arena times · '+x.times.map((t,i)=>['S','A','B'][i]+' '+t).join(' · '));
 if(!r&&m.length)s+=heading(x.ramp?'Wave leaders':x.alt?'Choose one target':'Targets')+list(m.map(([id,when,z])=>row(id,[when==='Initial'?'':when,route[x.p]&&['Jungle','Citadel','Shrine Ruins','Sandy Plains','Lava Caverns','Flooded Forest','Frost Islands'].includes(x.p)&&z.length?'Start · '+z.map(([a,p])=>`Area ${a} (${p})`).join(', '):D[id].c].filter(Boolean).join(' · '))));
 s+=heading('Walkthrough')+steps(r?requestWalk(k,x):walk(k,x));
 if(x.i.length)s+=heading('Required items')+list(x.i.map(a=>r?row(a[0],D[a[0]].c,'×'+a[1]):row(a)));
 if(r)s+=links(x.m.filter(id=>D[id]),'Related monsters');
 if(x.d&&x.d.length)s+=heading('Quest reward rolls')+`<small class="pad">Each row shows one possible roll. Target drops are on the monster cards.</small>`+list(x.d.map(([i,ct,rate,kind])=>row(i,kind+' · ×'+ct,rate)));
 s+=links(x.ramp?['gramp']:x.o.startsWith('Capture')?['gcapture','i0004','i0494']:x.c==='Anomaly'?['gmr']:x.c==='Training'?['gride']:r?(/Palico|Budd/.test(x.o)?['gcat']:[]):['gkit','gread'],'See also')
 return s
}


function best(x,j){return x.z.length?x.z.reduce((a,b)=>a[j]>=b[j]?a:b)[0]:''}
function canCap(k){return k[0]==='m'&&!!D[k].d&&Object.values(D[k].d).some(rows=>rows.some(a=>a[1]==='Capture'))}
function monster(k,x){
 let ranks=Object.keys(x.d),r=v.loot||ranks[0],large=k[0]==='m',s='',hits=['Part','Cut','Blunt','Shot','Fire','Water','Ice','Thunder','Dragon'];
 if(x.tip)s+=box('<p>'+esc(x.tip)+'</p>');
 if(large&&r)s+=`<small>${canCap(k)?'Capturable on ordinary hunts':'No capture rewards'} · ${x.base?'Rise':'Sunbreak'} · ${ranks.join(' / ')}</small>`;
 if(x.z.length){
 let max=hits.map((_,i)=>Math.max(...x.z.map(z=>z[i])));
 let el=max.slice(4),hi=Math.max(...el);
 s+=heading('Where to aim')+stats([1,2,3].map(j=>[best(x,j),hits[j]]))+
 `<p class="pad">Highest elemental value · <b class="good">${hi?hits.filter((h,i)=>i>=4&&max[i]===hi).join(' / ')+' '+hi:'None'}</b></p>`+
 box(`<div class="scroller"><table><thead><tr>${hits.map(h=>`<th>${h}</th>`).join('')}</tr></thead><tbody>${x.z.map(z=>`<tr>${z.map((a,i)=>`<td class="${max[i]===a&&a>0?'good':''}">${esc(a)}</td>`).join('')}</tr>`).join('')}</tbody></table></div><small class="pad">Swipe for elements. Higher numbers mean more damage. The first listed state is shown. Unnamed parts use zone numbers.</small>`)+links(['gread'])
 }
 if(r){
 let drops=x.d[r],groups=uniq(drops.map(a=>a[1]));
 s+=heading('Materials & drop rates')+chips(ranks,'loot',r)+`<small class="pad">LR · Low &nbsp; HR · High &nbsp; MR · Master &nbsp; AQ · Anomaly</small>`;
 for(let method of groups){
 let a=drops.filter(t=>t[1]===method);
 s+=fold(method.replace('Get one','')+' · '+a.length,list(a.map(([i,,ct,rate])=>row(i,'×'+ct,rate))))
 }}
 let qs=targets[k]||[];
 return s+links(qs,qs.length+' related quests')
}
const itemHelp={
 'Throwing Kunai':'Select it on the item bar and aim to throw. Use it to activate environmental objects or lure a monster.',
 'Whetstone':'Use it to restore sharpness. Move to safety or sharpen while riding a Palamute.',
 'BBQ Spit':'Cook Raw Meat in the field. Listen for the end of the tune and stop when the color turns brown.',
 'Mega Potion':'Restores health over the drinking animation. Keep moving as you drink. Rolling cancels the remaining heal.',
 'Potion':'Drink for a small heal or combine with Honey for a stronger recovery item.',
 'Max Potion':'Use during a safe opening for a fast full heal. Carry spare ingredients to craft more.',
 'Nulberry':'Cures elemental blights. Keep a few for ice, thunder, water and dragon matchups.',
 'Cleanser':'Removes effects such as bubbleblight and webbing. Keep one accessible before fighting Mizutsune.',
 'Energy Drink':'Use quickly when drowsy to avoid falling asleep. It also replenishes stamina.',
 'Herbal Medicine':'Quickly cures poison and restores a little health.',
 'Shock Trap':'Place on a flat patch in the monster’s path. A charged Zinogre resists shock traps. Use a pitfall instead.',
 'Pitfall Trap':'Lure a susceptible monster onto the trap for an opening. A calm Rajang can avoid it.',
 'Tranq Bomb':'Use two close to a weakened monster just before or during a trap.',
 'Flash Bomb':'Throw into a monster’s field of view while it is airborne. Repeated flashes become less effective.',
 'Lifepowder':'Use to heal nearby teammates. Watch ally health after group attacks.',
 'Sonic Bomb':'Use against certain burrowing or sound-sensitive targets, including Delex.',
 'Antidote':'Drink to clear poison or combine with a Blue Mushroom for faster Herbal Medicine.',
 'Powercharm':'Keep it in your item pouch for extra attack. It stacks with Powertalon.',
 'Armorcharm':'Carry it in your pouch for extra defense. It stacks with Armortalon.',
 'Gargwa Egg':'Surprise a Gargwa from behind with a single attack. Carry the dropped egg to the main supply box.',
 'Great Wirebug':'Place one at a Jewel Lily patch to open a lasting shortcut. Talk to Senior Hunter Hanenaga for more.',
 'Well-done Steak':'Cook Raw Meat until brown or use the canteen’s Motley Mix. Eat to restore maximum stamina.'
}
function plot(id,i,rank){
 let p=D[id],b=farms[i][id],r=b[rank]?rank:Object.keys(b)[0],a=b[r];
 let pin=(pt,c)=>`<i class="pin ${c}" style="left:${pt[0]}%;top:${pt[1]}%"></i>`;
 return `<div class="box"><h3>${esc(p.n)}</h3>${chips(Object.keys(b),'maprank',r)}<strong>${a.length} potential ${a.length===1?'point':'points'} · ${r}</strong><div class="plot" role="img" aria-label="Relative gathering points and camps">${p.pts.map(t=>pin(t,'')).join('')+p.camps.map(t=>pin(t,'camp')).join('')+a.map(t=>pin(t,'hit '+(t[2]==='indoor'?'under':''))).join('')}</div><small><span class="good">◆ Camp</span> · <span class="tint">● Surface / other</span> · <span style="color:#d69bf8">● Interior</span><br>North is up. Match the camp positions to your game map. Dots show possible nodes, not guaranteed drops.</small>${jump(id,'All materials in '+esc(p.n)+' ›','text')}</div>`
}
function item(k,x){
 let s=stats([[x.ra,'Rarity'],[x.max,'Carry limit'],[x.sell,'Sell value']]);
 if(itemHelp[x.n])s+=note(itemHelp[x.n]);
 if(x.make)for(let [n,a] of x.make)s+=heading('Craft ×'+n)+links(a);
 let all=loot[k]||[],ranks=uniq(all.map(t=>t[1])).sort((a,b)=>['LR','HR','MR','AQ'].indexOf(a)-['LR','HR','MR','AQ'].indexOf(b));
 if(all.length){
 let r=v.drop||ranks[0],a=all.filter(t=>t[1]===r).sort((a,b)=>parseFloat(b[4])-parseFloat(a[4]));
 s+=heading('Monster drops')+chips(ranks,'drop',r)+`<small class="pad">Chance per roll · select a monster for its hitzones</small>`+list(a.map(([id,,type,ct,rate])=>row(id,type.replace('Get one','')+' · ×'+ct,rate)))
 }
 let other=(x.src||[]).filter(id=>D[id]&&!all.some(t=>t[0]===id)&&!(x.inv||{})[id]);
 if(x.inv)s+=heading('Anomaly investigations')+note('Check the investigation level and reward preview for this material before starting.')+links(Object.keys(x.inv));
 if(other.length)s+=links(other,'Related monsters');
 if(farms[k]){
 let ids=Object.keys(farms[k]),id=v.loc||ids[0];
 s+=heading('Gathering locations')+`<div class="bar">`+ids.map(a=>action('pick:loc:'+a,esc(name(a)),'chip '+(id===a?'on':''))).join('')+'</div>'+plot(id,k,v.maprank)
 }
 let sources=[];
 if(x.buy)sources.push('Market · '+x.buy[0]+' · '+x.buy[1].replace('Village 0★ Hub 0★','Starting stock'));
 if(x.trade)sources.push('Argosy · Trade request');
 if(x.meow)sources.push('Meowcenaries · '+x.meow.join(', '));
 for(let a of x.other||[])if(!(a==='Market'&&x.buy||a==='Argosy'&&x.trade||a==='Meowcenaries'&&x.meow))sources.push(a);
 if(x.n.startsWith('Defender Ticket'))sources.push('Rampage rewards · grade varies with the horde and clear rating');
 if(x.n.startsWith('EZ ')||x.n==='First-aid Med')sources.push('Quest supply box · availability depends on the quest');
 if(x.n.endsWith(' Scroll')&&x.c==='Decor')sources.push('Check the Argosy’s special goods after hunting the matching monster repeatedly.');
 if(sources.length)s+=heading('Other sources')+box(sources.map(a=>`<p>${esc(a)}</p>`).join(''));
 if(x.scrap)s+=heading('Trade at the Buddy Smithy')+list(x.scrap.map(([id,ct])=>row(id,'Trade one material','×'+ct)));
 let a=rewards[k]||[];
 if(a.length)s+=fold('Quest rewards · '+a.length,list(a.map(([id,ct,p,t])=>row(id,sub(id)+' · '+t+' ×'+ct,p))));
 let use=quests.filter(id=>D[id].i.includes(k)).concat(requests.filter(id=>D[id].i.some(t=>t[0]===k)));
 if(use.length)s+=links(use,'Quest objectives');
 let outputs=uniq(crafted[k]||[]);
 if(outputs.length)s+=links(outputs,'Craft with this');
 for(let type in x.uses){
  let u=x.uses[type];s+=fold(type.replace('equipements','equipment')+' · '+u.length,u.map(a=>`<div class="line">${esc(a)}</div>`).join(''))
 }
 if(!sources.length&&!all.length&&!x.make&&!x.scrap&&!farms[k]&&!a.length&&!other.length&&!x.inv&&!itemHelp[x.n])s+=note(x.c==='Decor'?'Room decoration. Check the housekeeper’s customization menu. Individual unlock conditions are not indexed.':'No specific acquisition method is listed for this entry.');
 return s
}
function locationView(k,x){
 let r=uniq(x.pts.reduce((a,p)=>a.concat(Object.keys(p[3])),[])),rank=v.prank||r[0];
 let ids=items.filter(i=>farms[i]&&farms[i][k]&&farms[i][k][rank]).sort((a,b)=>name(a).localeCompare(name(b)));
 return note(route[x.n]||'')+(r.length?heading('Gathering points')+chips(r,'prank',rank)+`<small class="pad">Choose a material to see its position plot.</small>`+list(ids.map(i=>row(i,D[i].c,farms[i][k][rank].length+' pts'))):'')+links(quests.filter(i=>D[i].p===x.n),'Quests here')
}
function detail(k){
 let x=D[k],t=cat(k);
 return pageTop(title(t),k)+`<em class="pad">${esc(sub(k))}${x.base===false?' · Sunbreak':''}</em><h1>${esc(x.n)}</h1>`+
 (x.sections?x.sections.map(([a,b])=>heading(a)+`<p>${esc(b)}</p>`).join('')+links(x.links,'Related entries'):t==='quests'?quest(k,x):t==='monsters'?monster(k,x):t==='items'?item(k,x):locationView(k,x))
}
function render(y=0,focus=false){
 let t=v.id,active=D[t]?cat(t):t==='cleared'?'saved':t;
 page.innerHTML=t==='home'?home():D[t]?detail(t):listing(t);
 nav.innerHTML=['home','quests','monsters','items','saved'].map(a=>action('nav:'+a,icon(a)+title(a),active===a?'on':'')).join('');
 for(let a of document.querySelectorAll('.bar .on'))a.parentElement.scrollLeft=Math.max(0,a.offsetLeft-80);
 window.scrollTo(0,y);
 if(focus&&$('#find'))$('#find').focus();
}
function riseBack(){
 if(!stack.length&&v.id==='home')return false;
 v=stack.pop()||{id:'home'};render(v.y||0);return true
}
function go(id,root=false){
 let old=v;
 if(root){stack=id==='home'?[]:[{id:'home'}]}else{v.y=window.scrollY;stack.push(v)}
 v={id};
 
 if(D[id]){
 recent=uniq([id,...recent]).slice(0,12);store();
 if(id[0]==='i'&&old.id[0]==='p'&&farms[id]&&farms[id][old.id]){v.loc=old.id;v.maprank=old.prank}
 if(id[0]==='i'&&old.id[0]==='m')v.drop=old.loot&&loot[id]&&loot[id].some(x=>x[1]===old.loot)?old.loot:null;
 if(id[0]==='i'&&old.id[0]==='q'&&D[old.id]){let p=place(D[old.id].p);if(farms[id]&&farms[id][p])v.loc=p}
 if((id[0]==='m'||id[0]==='s')&&D[old.id]&&old.id[0]==='q'){let o=D[old.id],r=!o.base?'MR':o.r.startsWith('HR')||old.id==='q000603'?'HR':'LR';if(D[id].d[r])v.loot=r}
 }
 render(0,id==='search')
}
document.addEventListener('click',e=>{
 let b=e.target.closest('[data-a]');if(!b)return;
 let [cmd,a,z]=b.dataset.a.split(':'),y=scrollY;
 if(cmd==='go'||cmd==='nav')go(a,cmd==='nav');
 if(cmd==="back")riseBack();
 if(cmd==='pick'){v[a]=z;v.limit=45;if(a==='loc')v.maprank=null;if(a==='cat'&&v.id==='quests')v.rank=null;render(y)}
 if(cmd==='more'){v.limit=(v.limit||45)+60;render(y)}
 if(cmd==='reset'){v={id:v.id};render()}
 if(cmd==='save'||cmd==='done'){
 let arr=cmd==='save'?saved:done,i=arr.indexOf(v.id);
 if(i>=0)arr.splice(i,1);else arr.unshift(v.id);
 store();if(cmd==='save'){b.innerHTML=icon('saved',i<0);b.setAttribute('aria-label',i<0?'Remove bookmark':'Bookmark')}else render(y);
 say(cmd==='save'?(i<0?'Bookmark saved':'Bookmark removed'):(i<0?'Quest cleared':'Clear undone'))
 }
})
document.addEventListener('input',e=>{if(e.target.id==='find'){v.text=e.target.value;v.limit=45;$('#results').innerHTML=results()}})
document.addEventListener('change',e=>{if(e.target.dataset.filter){v[e.target.dataset.filter]=e.target.value;v.limit=45;$('#results').innerHTML=results()}})
// Render when the Rise shelf opens.

