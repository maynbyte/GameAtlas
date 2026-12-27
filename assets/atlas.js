(function(){
'use strict';

const hub=$('#hub'),dock=$('#dock'),rise=$('#rise'),ids=Object.keys(GAMES);
paths.ball='M22 12a10 10 0 1 1-20 0 10 10 0 1 1 20 0ZM2 12h7m6 0h7m-7 0a3 3 0 1 1-6 0 3 3 0 1 1 6 0Z';
paths.library='M4 4h4v16H4zM11 4v16m3-15 4-1 4 15-4 1z';
paths.mapmark='M22 12a10 10 0 1 1-20 0 10 10 0 1 1 20 0ZM16 7l-2 7-7 3 3-7z';
paths.type='M12 2 4 6v6q0 7 8 10 8-3 8-10V6zM8 12l3 3 5-6';
const num=n=>('000'+n).slice(-4),norm=s=>String(s).normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase().replace(/[^a-z0-9]/g,'');
const dexNames={1:'National',2:'Kanto',5:'Sinnoh',26:'Kanto',27:'Galar',28:'Isle of Armor',29:'Crown Tundra',30:'Hisui',31:'Paldea',32:'Kitakami',33:'Blueberry',34:'Lumiose',35:'Hyperspace',36:'Champions'};
const abbr={sc:'SC',vi:'VI',lp:'P!',le:'E!',sh:'SH',sw:'SW',fr:'FR',lg:'LG',za:'ZA',la:'LA',bd:'BD',sp:'SP'};
const btn=(a,s,c='',label='')=>`<button data-p="${esc(a)}" class="${c}" ${label?`aria-label="${esc(label)}"`:''}>${s}</button>`;
const hint=s=>`<div class="hint">${esc(s)}</div>`,quiet=s=>`<small class="pad">${esc(s)}</small>`,meter=(n,total)=>`<div class="progress"><div style="width:${100*n/Math.max(1,total)}%"></div></div>`;
let state={tab:'library'},trail=[],inRise=false,mem={games:{},pins:[],last:''};
try{if(localStorage.atlas2)mem=JSON.parse(localStorage.atlas2)}catch(e){}
function save(){try{localStorage.atlas2=JSON.stringify(mem)}catch(e){say('Could not save to device')}}
function book(g){return BOOK[GAMES[g].b]}
function log(g){return mem.games[g]||(mem.games[g]={story:[],side:[],caught:[]})}
const mons=Object.keys(PK.p).map(Number),byname=Object.fromEntries(mons.map(i=>[norm(PK.p[i].n),i]));
const chapters=(g,i)=>{let x=book(g)[i];return {...x,n:fill(g,x.n),s:fill(g,x.s),b:fill(g,x.b)}};
const side=g=>PK.quests[g==='la'?'ar':'zs'],hasSide=g=>g==='la'||g==='za';
const pin=()=>[state.tab,state.g||'',state.k].join(':'),isPinned=a=>mem.pins.includes(a);
function head(t,mark=false){return `<div class="pnav">${btn('back',icon('back'),'icon','Back')}<strong>${esc(t)}</strong>${mark?btn('pin',icon('saved',isPinned(pin())),'icon tint','Bookmark'):btn('library',icon('library'),'icon','Game library')}</div>`}
function line(a,n,sub,ic='guides',stamp='',yes=false,color='var(--teal)',raw=false){
 return btn(a,`<span class="ico" style="color:${yes?'var(--teal)':color}">${yes?icon('check'):stamp?esc(stamp):icon(ic)}</span><span class="grow"><b>${esc(n)}</b>${raw?sub:`<small>${esc(sub)}</small>`}</span>${icon('next')}`,'row')
}
function pathRow(g,i){
 const c=chapters(g,i);
 return line('chapter:'+g+':'+i,c.n,c.group+' · '+GAMES[g].n,'',i+1,log(g).story.includes(i),GAMES[g].color)
}
function sideRow(g,i){let [no,n]=side(g)[i],m=SIDE[(g==='la'?'ar':'zs')+no]||{};return line('task:'+g+':'+i,n,m.Location||m.Items||m['Unlock Criteria']||'Optional objective','',no,log(g).side.includes(i))}
const empty=msg=>`<div class="empty"><p>${esc(msg)}</p></div>`;
const gameRow=g=>{
 let x=GAMES[g],l=log(g),desc=[x.r,x.part==='Adventure'?book(g).length+' chapters':x.part==='Classics'?'Classic guide':'Quick guide'].join(' · ');
 if(l.story.length)desc=x.r+' · '+l.story.length+' / '+book(g).length+' complete';
 return line('game:'+g,x.n,desc,'ball',abbr[g]||'',false,x.color)
}
function search(prompt){return `<label class="search">${icon('search')}<input id="query" type="search" autocomplete="off" aria-label="${esc(prompt)}" placeholder="${esc(prompt)}" value="${esc(state.q||'')}"></label>`}
function choose(arr,key,selected,label){
 return `<select data-choice="${key}" aria-label="${esc(label)}">${arr.map(([x,n])=>`<option value="${x}" ${String(x)===String(selected)?'selected':''}>${esc(n)}</option>`).join('')}</select>`
}
function filter(a,cur){return `<div class="bar">${a.map(t=>btn('filter:'+t,t,'chip '+(cur===t?'on':''))).join('')}</div>`}
const actionCard=(a,ic,t,color)=>btn(a,`<span style="color:${color}">${icon(ic)}</span><b>${t}</b>`,'card');
function library(){
 let g=mem.last,finished=done.filter(x=>x[0]==='q').length;
 return `<div class="brand"><span class="good">${icon('mapmark')}</span><b>Game Atlas</b><span class="off"><i class="dot"></i> Offline</span></div><h1 class="big">Game library</h1>`+
 search('Search games, Pokémon or quests…')+`<section id="output">`+libraryRows()+`</section><div id="front">`+
 (g&&GAMES[g]?heading('Jump back in')+list([gameRow(g)]):'')+
 `<div class="between"><h2>Collections</h2><small>2 series</small></div>`+
 btn('rise',`<div class="cover hunt"><em>Action RPG</em><strong>Monster Hunter<br>Rise</strong><small>Base game + Sunbreak</small></div><div class="between"><span>${finished} / 701 quests · ${saved.length} saved</span>${icon('next')}</div>`,'shelf')+
 btn('catalog',`<div class="cover pk"><em>Nintendo Switch</em><strong>Pokémon</strong><small>${ids.length} guides · 1,025 species</small></div><div class="between"><span>Walkthroughs & Pokédex</span>${icon('next')}</div>`,'shelf')+
 heading('Quick access')+list([line('dex','National Pokédex','Find a species by name or number','ball'),line('types','Type matchups','Check weaknesses and resistances','type'),line('saved','Saved entries','Your bookmarks across both collections','saved')])+'</div>'
}
function libraryRows(){
 let q=norm(state.q||'');if(!q)return '';
 let games=ids.filter(g=>norm('pokemon'+GAMES[g].n+GAMES[g].r).includes(q));
 let match=keys.filter(k=>norm(name(k)).includes(q)).sort((a,b)=>name(a).length-name(b).length);
 let species=mons.filter(i=>norm(PK.p[i].n).includes(q)||num(i)===q||String(i)===q);
 let a=norm('monsterhunterrisesunbreak').includes(q)?[line('rise','Monster Hunter Rise','Open field guide','monsters')]:[];
 if(norm('pokemon').includes(q))a.push(line('catalog','Pokémon','All Switch guides','ball'));
 if(games.length)a.push(...games.map(gameRow));
 if(species.length)a.push(...species.slice(0,15).map(i=>dexRow('',i)));
 if(q.length>=3){
 let entries=[];
 for(let g of ids){
  book(g).forEach((x,i)=>{if(entries.length<10&&norm(fill(g,x.n)).includes(q))entries.push(pathRow(g,i))});
  if(hasSide(g))side(g).forEach(([no,n],i)=>{if(entries.length<10&&norm(n).includes(q))entries.push(line('task:'+g+':'+i,n,GAMES[g].n+' · '+no,'quests'))})
 }
 a.push(...entries)
 }
 if(match.length)a.push(...match.slice(0,12).map(k=>line('rise:'+k,name(k),sub(k),cat(k))));
 return a.length?list(a):empty('No matches. Try the game, species or quest name.')
}
function catalog(){return head('Nintendo Switch')+`<div class="cover pk banner"><em>Game guides</em><strong>Pokémon</strong><small>${ids.length} titles & companions</small></div>`+
 search('Game title or region')+filter(['All','Adventure','Spin-offs','Classics'],state.cat||'All')+`<section id="output">${catalogRows()}</section>`}
function catalogRows(){
 let s='',q=norm(state.q||'');
 for(let part of ['Adventure','Spin-offs','Classics']){
 if(state.cat&&state.cat!=='All'&&state.cat!==part)continue;
 let a=ids.filter(id=>{let g=GAMES[id];return g.part===part&&norm('pokemon'+g.n+g.r).includes(q)});
 if(a.length)s+=heading((part==='Adventure'?'Main adventures':part==='Spin-offs'?'Spin-offs & HOME':'Nintendo Classics')+' · '+a.length)+list(a.map(gameRow))
 }
 return s||empty('No games in this filter.')
}
function gameview(g){
 let x=GAMES[g],l=log(g),len=book(g).length,unread=book(g).findIndex((a,i)=>!l.story.includes(i));
 return head('Pokémon')+`<em style="color:${x.color}">${esc(x.r)} · ${x.part}</em><h1>${esc(x.n)}</h1><p>${esc(x.blurb)}</p>`+
 box(`<div class="between"><strong>${x.part==='Adventure'?'Walkthrough':'Quick guide'}</strong><small>${l.story.length} / ${len}</small></div>${meter(l.story.length,len)}`+
 (unread<0?`<p class="good">All chapters complete</p>`:btn(`chapter:${g}:${unread}`,`${l.story.length?'Continue':'Start'} · ${esc(chapters(g,unread).n)} ${icon('next')}`,'btn')))+
 `<div class="cards">${x.decks.length?actionCard('dex:'+g,'ball','Pokédex',x.color):''}${actionCard('types:'+g,'type','Types','#9fbaff')}${actionCard('saved:'+g,'saved','Saved','var(--a)')}</div>`+
 (hasSide(g)?`<div class="pad">`+list([line('sides:'+g,g==='la'?'Requests':'Side missions',`${l.side.length} / ${side(g).length} completed`,'quests')])+`</div>`:'')+
 (x.part==='Adventure'?search('Find a chapter, town or boss'):'')+`<section id="output">${gameRows(g)}</section>`
}
function gameRows(g){
 let a=book(g).map((_,i)=>i).filter(i=>norm(chapters(g,i).n+chapters(g,i).s).includes(norm(state.q||'')));
 return uniq(a.map(i=>book(g)[i].group)).map(h=>heading(h==='Story'?'Chapters':h)+list(a.filter(i=>book(g)[i].group===h).map(i=>pathRow(g,i)))).join('')||empty('No chapters found.')
}
function doneButton(group,g,i){let yes=log(g)[group].includes(i);return btn('mark:'+group,icon('check')+(yes?(group==='caught'?'Caught · undo':'Completed · undo'):(group==='caught'?'Mark as caught':'Mark complete')),'btn'+(yes?' checked':''))}
function chapter(g,i){
 let x=chapters(g,i),seq=x.s.split(/(?<=[.!?]) (?=[A-ZÉ0-9])/),s=head(GAMES[g].n,true)+`<em>${x.group} · ${i+1} of ${book(g).length}</em><h1>${esc(x.n)}</h1>`+steps(seq);
 if(x.b)for(let ref of x.b.split(',')){
 let [_,set,no]=ref.match(/([a-z]+)(\d+)/),[trainer,a]=PK.b[set][no];
 s+=heading(trainer)+list(a.map(([n,lv])=>{
 let id=byname[norm(n)];return id?line(`species:${g}:${id}`,n,'Level '+lv,'ball'):line(`dex:${g}`,n,'Level '+lv,'ball')
 }))
 }
 if(/Champion Leon|Victory Road and Indigo/.test(x.n))s+=quiet('Champion lineups can vary with the starter. Multiple lineups for the same trainer are alternatives.');
 let found=mons.filter(i=>PK.p[i].n.length>3&&(' '+x.s+' '+x.n+' ').match(new RegExp('\\b'+PK.p[i].n+'\\b','i'))).slice(0,8);
 if(GAMES[g].decks.length&&found.length)s+=heading('Related Pokémon')+list(found.map(j=>dexRow(g,j)));
 return s+doneButton('story',g,i)+(book(g)[i+1]?list([line('next:'+g+':'+(i+1),'Next chapter',chapters(g,i+1).n,'next')]):'')+btn('game:'+g,'All chapters','btn alt')
}
const extraTips={ar4:'Find a Buizel at least 2′8″ tall. Inspect its height in the summary. Alpha Buizel are an easy way to exceed the threshold.',ar8:'Place Bidoof in your party. Check near the wood by the quarters, the southwest construction area and the pastures fence.',ar19:'Track the unusual Ponyta near Horseshoe Plains. Save before approaching and sneak up through the grass.',ar22:'Collect the 107 wisps. Search at night for better visibility. Return to Vessa and finish at the Shrouded Ruins.',ar66:'Put Buizel, Mantyke and Overqwil in the party. At evening sail between the two rock spires near Sand’s Reach, then visit Seaside Hollow.',zs1:'Find the large Bunnelby in the alley and defeat or capture it. Speak to the requester again.',zs2:'Bring a Pikachu you can spare for the exchange. Check its held item first.',zs3:'Look inside the cemetery. Defeat Sableye and return the lost ring.'};
function task(g,i){
 let [n,title]=side(g)[i],id=(g==='la'?'ar':'zs')+n,info=SIDE[id]||{},m=mons.filter(j=>title.includes(PK.p[j].n));
 return head(GAMES[g].n,true)+`<em>${g==='la'?'Request':'Side mission'} ${n}</em><h1>${esc(title)}</h1>`+Object.keys(info).map(a=>box(`<h3>${a}</h3><p>${esc(info[a])}</p>`)).join('')+(extraTips[id]?hint(extraTips[id]):quiet('Checklist entry. Track the objective from your in-game mission log.'))+list(m.map(j=>dexRow(g,j)))+doneButton('side',g,i)+(side(g)[i+1]?list([line('nextside:'+g+':'+(i+1),'Next objective',side(g)[i+1][1],'next')]):'')
}
function taskRows(g){
 let q=norm(state.q||''),a=side(g).map((_,i)=>i).filter(i=>{
 let [no,n]=side(g)[i],d=SIDE[(g==='la'?'ar':'zs')+no]||{};
 return (!q||norm(n+Object.values(d).join(' ')).includes(q)||norm(no)===q)&&(state.cat!=='Open'||!log(g).side.includes(i))&&(state.cat!=='Completed'||log(g).side.includes(i))
 });return a.length?list(a.map(i=>sideRow(g,i))):empty('No matching objectives.')
}


const palette=['','#d5d0be','#ffa27d','#a9c3ff','#e3a2fe','#eac188','#ddcb85','#c2d66b','#c3a3ef','#b8d1de','#ff9763','#81c2ff','#90da88','#ffda60','#ff93bb','#86e8e8','#b3a8ff','#c7ad9e','#fdaade'];
const typeTag=i=>`<span class="tag" style="--t:${palette[i]}">${PK.t[i]}</span>`;
function natural(g,i){
 let f=PK.p[i].f||{},target={sw:'Galar',sh:'Galar',la:'Hisui',sc:'Paldea',vi:'Paldea'}[g];
 if(g==='la'&&i===550)target='White Striped';
 if((g==='sc'||g==='vi')&&i===128)target='Paldea Combat Breed';
 return Object.keys(f).find(t=>f[t].n===target)||''
}
function shape(g,i,alt){
 let p=PK.p[i],a=alt&&p.f&&p.f[alt]?p.f[alt]:p;
 if(!['fr','lg'].includes(g))return a;
 const old={35:[1],36:[1],39:[1],40:[1],122:[14]};
 return {...a,t:old[i]||a.t}
}
function dexRow(g,i){
 let f=natural(g,i),m=shape(g,i,f);
 return line('species:'+g+':'+i,PK.p[i].n,`<div>${m.t.map(typeTag).join('')}${f?`<small>${esc(m.n)} form</small>`:''}</div>`,'',num(i),log(g).caught.includes(i),palette[m.t[0]],true)
}
function chooseGame(g){
 return choose([['','National • all games'],...ids.filter(i=>GAMES[i].decks.length).map(i=>[i,GAMES[i].n])],'edition',g,'Game')
}
function dexView(g){
 let ds=g?GAMES[g].decks:[1],code=state.dex||ds[0];
 return head(g?GAMES[g].n:'Game Atlas')+'<h1>Pokédex</h1><div class="picker">'+chooseGame(g)+'</div>'+
 `<div class="picker">${choose([...ds.map(i=>[i,dexNames[i]]),...(g?[[1,'National']]:[])],'dex',code,'Region')}${choose([[0,'All types'],...Object.entries(PK.t)],'type',state.type||0,'Type')}</div>`+
 search('Name, national number or area')+filter(['All','Caught','Missing'],state.cat||'All')+`<section id="output">${dexRows(g)}</section>`
}
function dexRows(g){
 let region=state.dex||(g?GAMES[g].decks[0]:1),a=PK.d[region],q=norm(state.q||''),caught=log(g).caught,amount=a.filter(i=>caught.includes(i)).length;
 let b=a.filter(i=>{
 let m=PK.p[i],alt=natural(g,i);
 if(state.cat==='Caught'&&!caught.includes(i)||state.cat==='Missing'&&caught.includes(i))return false;
 if(+state.type&&!shape(g,i,alt).t.includes(+state.type))return false;
 return !q||norm(m.n).includes(q)||num(i)===q||String(i)===q||g&&PLACES[g]&&norm((PLACES[g][i]||[]).join(' ')).includes(q)
 });
 if(q)b.sort((i,j)=>Number(norm(PK.p[j].n)===q||j===+q)-Number(norm(PK.p[i].n)===q||i===+q));
 let n=state.count||40;
 return `<div class="between"><small>${amount} / ${a.length} caught</small><small>${b.length} results · National #</small></div>${meter(amount,a.length)}<div class="pad">${b.length?list(b.slice(0,n).map(i=>dexRow(g,i))):empty('No results. Check the region and filters.')}</div>`+(b.length>n?btn('more','Show more','btn checked'):'')
}
function defense(t,g){
 let vintage=['fr','lg'].includes(g),groups={};
 for(let a=1;a<=(vintage?17:18);a++){
 let factor=t.reduce((v,b)=>v*(vintage&&b===9&&(a===8||a===17) ? 0.5 : PK.eff[a][b]),1);
 if(factor!==1)push(groups,factor,a)
 }
 return [4,2,0.5,0.25,0].map(v=>groups[v]?`<div class="line"><b class="match ${v>1?'tint':'good'}">${v}×</b><span>${groups[v].map(typeTag).join('')}</span></div>`:'').join('')||'All types deal neutral damage.'
}
const method=(g,i)=>{
 let e=PK.p[i].e;
 if(g==='la'&&e&&e.a)return e.a;
 if(['sw','sh'].includes(g)&&i===80)return 'Galarian Slowpoke • use Galarica Cuff';
 if(['sw','sh'].includes(g)&&i===199)return 'Galarian Slowpoke • use Galarica Wreath';
 if(i===866)return 'Galarian Mr. Mime • level 42';
 if(i===555&&['sw','sh'].includes(g))return 'Galarian Darumaka • Ice Stone';
 if(i===38&&g==='la')return 'Fire Stone for Vulpix or Ice Stone for Alolan Vulpix';
 if(i===59&&g==='la')return 'Use a Fire Stone on Hisuian Growlithe';
 if(i===903)return 'Hisuian Sneasel • Razor Claw during the day';
 if(i===808)return 'Obtain through Pokémon GO';
 return e?e.base:''
};
function evolution(g,i){
 let m=PK.p[i],j=i;while(PK.p[j].par)j=PK.p[j].par;
 let a=[];
 function visit(id){for(let k of mons.filter(b=>PK.p[b].par===id)){a.push(line(`species:${g}:${k}`,PK.p[id].n+' → '+PK.p[k].n,method(g,k),'next'));visit(k)}}
 visit(j);if(!a.length)return '';
 return heading('Evolution family')+list([line(`species:${g}:${j}`,PK.p[j].n,'First stage','ball'),...a])+quiet('Family reference across games. Check the location and form for your edition. Some branches require a different game.')
}
function speciesView(g,i){
 let m=PK.p[i],game=GAMES[g],f=state.form==null?natural(g,i):state.form,x=shape(g,i,f),gen=game&&game.vg;
 let s=head(game?game.n:'National Pokédex',true)+`<em>National #${num(i)}</em><h1>${esc(m.n)}</h1>`+
 (m.f?'<div class="picker">'+choose([['','Standard form'],...Object.entries(m.f).map(([a,b])=>[a,b.n])],'form',f,'Form')+'</div>'+`<small>Form catalog spans multiple games.</small>`:'')+
 `<div class="pad">${x.t.map(typeTag).join('')}</div>`+doneButton('caught',g,i);
 let locations=g&&PLACES[g]&&PLACES[g][i];
 if(g&&game.decks.length){
 s+=heading('Where to find it')+(locations?box(locations.map(a=>`<p>${esc(a)}</p>`).join('')):quiet('No encounter is indexed for this title. Check game compatibility and special distributions.'));
 if(['lp','le'].includes(g)&&[25,133].includes(i))s+=hint('Your starter partner cannot evolve. Use a separately caught Pokémon for evolution.')
 }else{
 let a=Object.keys(PLACES).filter(t=>PLACES[t][i]);if(a.length)s+=fold('Locations across games',list(a.map(t=>line('species:'+t+':'+i,GAMES[t].n,PLACES[t][i].join(' • '),'locations'))))
 }
 s+=heading('Defensive matchups')+box(defense(x.t,g))+quiet('Type chart only. Abilities, moves, special battle rules and transformations can change damage.');
 s+=heading('Base stats')+box(x.s.map((n,j)=>`<div class="statline"><span>${['HP','Attack','Defense','Sp. Atk','Sp. Def','Speed'][j]}</span><b>${n}</b><div class="meter"><i style="width:${n/2.55}%;background:${palette[x.t[0]]}"></i></div></div>`).join('')+`<div class="line"><b>Total</b><b>${x.s.reduce((a,b)=>a+b,0)}</b></div>`)+quiet('Modern reference stats. Older games and alternate battle systems can differ.');
 if(x.a.length&&!['la','lp','le','za'].includes(g))s+=heading('Abilities')+note(x.a.join(' · '));
 s+=evolution(g,i);
 let l=x.l||{},learn=l[gen];
 if(learn){
 s+=heading('Moves · '+game.n);
 for(let tm of [false,true]){
 let a=learn.filter(t=>(t[0]===999)===tm);
 if(a.length)s+=fold((tm?'Machine moves':'Level moves')+' · '+a.length,a.map(([lv,id])=>{
 let [n,t,power]=PK.m[id];return `<div class="line"><span><b>${esc(n)}</b><small>${tm?'Machine':lv?'Lv. '+lv:'Start / evolution'}</small></span>${typeTag(t)}</div>`}).join(''))
 }
 }else if(!g)s+=quiet('Choose a game in the Pokédex to see its move list where available.');
 return s
}
function types(g){
 let max=['fr','lg'].includes(g)?17:18,opts=Object.entries(PK.t).slice(0,max),a=+state.one||11,b=+state.two||0,ts=b&&b!==a?[a,b]:[a];
 let offense=opts.filter(([i])=>PK.eff[a][i]>1).map(([i])=>typeTag(i)).join('');
 return head('Battle reference')+'<h1>Type matchups</h1>'+note('Choose one or two defending types to check incoming damage.')+`<div class="picker">${choose(opts,'one',a,'Primary type')}${choose([[0,'No second type'],...opts],'two',b,'Secondary type')}</div>`+
 heading('Damage taken')+box(defense(ts,g))+heading(PK.t[a]+' attacks')+box('Super effective against'+`<div class="pad">${offense||'No single type'}</div>`)+quiet(max===17?'Generation III chart for this Kanto edition.':'Standard modern type effectiveness before abilities or special game rules.')
}


function sides(g){
 return head(GAMES[g].n)+`<h1>${g==='la'?'Requests':'Side missions'}</h1>`+search('Number, name, place or reward')+filter(['All','Open','Completed'],state.cat||'All')+`<section id="output">${taskRows(g)}</section>`
}
function favorites(g){
 let s='';
 if(!g&&saved.length)s+=heading('Monster Hunter Rise')+list(saved.map(k=>line('rise:'+k,name(k),sub(k),cat(k))));
 for(let id of g?[g]:['',...ids]){
 let entries=mem.pins.filter(p=>p.split(':')[1]===id);
 if(entries.length)s+=heading(id?GAMES[id].n:'National Pokédex')+list(entries.map(p=>{
 let [kind,x,j]=p.split(':');return kind==='chapter'?pathRow(x,+j):kind==='task'?sideRow(x,+j):dexRow(x,+j)
 }))
 }
 return head(g?GAMES[g].n:'Game Atlas')+'<h1>Saved</h1>'+(s||empty('Tap the bookmark in a guide or Pokédex entry to save it here.'))
}
function about(){
 return head('Game Atlas')+'<h1>About this library</h1>'+note('Version 2.0 · Unofficial offline companion. No account or internet access needed to read the guides.')+
 heading('Your progress')+box('<p>Bookmarks, caught lists and completed objectives stay on this device. Each edition and the National Pokédex have separate lists. Nothing syncs with the games. Clearing app data or uninstalling removes your progress.</p>')+
 heading('What’s included')+box('<p>Monster Hunter Rise includes Sunbreak. Open the field guide for detailed coverage and sources.</p><p>Pokémon adventures have story routes with selected battles and expansion chapters. Legends requests and side missions are checklists with extra details where available. Other titles have short guides. Some games or features require online access, DLC, a subscription or a transfer.</p><p>Pokédex numbers are national. Regional lists can include version exclusives. Locations are leads, including trades and evolutions. Forms, stats, abilities and families are shared references. Move tables cover available level and machine data. Check edition and event availability in your game.</p>')+
 heading('References & credits')+box('<p>PokéAPI (github.com/PokeAPI/pokeapi) for Pokémon data, moves and type charts. Serebii.net for encounters, regional lists, trainer teams and mission details. Pokémon Database (pokemondb.net) for locations. Nintendo Life for route references.</p><p>Monster Hunter data from MHRice and Capcom references. Original guide writing and fan-made artwork. Game names and marks belong to Capcom, Nintendo, Game Freak, Creatures and their respective owners. No affiliation or endorsement.</p>')
}
const views={library,catalog,game:gameview,chapter,task,sides,dex:dexView,species:speciesView,types,saved:favorites,about};
function paint(y=0){
 let {tab,g='',k}=state;
 inRise=tab==='rise';hub.hidden=dock.hidden=inRise;rise.hidden=!inRise;
 if(inRise){go('home',true);if(g)go(g);return}
 hub.innerHTML=views[tab](g,k);
 if(tab==='library')$('#front').hidden=!!norm(state.q||'');
 const active=tab==='species'?'dex':['saved','about','dex'].includes(tab)?tab:'library';
 dock.innerHTML=[['library','Library','library'],['dex','Pokédex','ball'],['saved','Saved','saved'],['about','About','info']].map(([a,n,ic])=>btn(a,icon(ic)+n,a===active?'on':'')).join('');
 scrollTo(0,y)
}
window.goBack=()=>{
 if(inRise&&riseBack())return true;
 if(state.tab==='library'&&!trail.length&&state.q){state.q='';paint();return true}
 if(!trail.length&&state.tab==='library')return false;
 state=trail.pop()||{tab:'library'};paint(state.y||0);return true
};
function toggle(a,k){
 let i=a.indexOf(k);if(i<0)a.unshift(k);else a.splice(i,1);
 save();return i<0
}
document.addEventListener('click',e=>{
 let el=e.target.closest('[data-p]');if(!el)return;
 let [a,g='',k]=el.dataset.p.split(':'),y=scrollY;
 if(a==='back')return window.goBack();
 if(a==='pin'){
 let yes=toggle(mem.pins,pin());el.innerHTML=icon('saved',yes);say(yes?'Bookmark saved':'Bookmark removed');return
 }
 if(a==='mark'){
 let yes=toggle(log(state.g||'')[g],state.k);
 el.outerHTML=doneButton(g,state.g||'',state.k);
 say(yes?(g==='caught'?'Added to caught list':'Completed'):'Progress undone');return
 }
 if(a==='more'){state.count=(state.count||40)+60;$('#output').innerHTML=dexRows(state.g||'');return}
 if(a==='filter'){
 state.cat=g;state.count=40;
 el.parentNode.querySelectorAll('button').forEach(b=>b.classList.toggle('on',b===el));resultsRefresh();return
 }
 if(a==='library')trail=[];
 else if(a==='game'&&state.g===g&&trail.length&&trail[trail.length-1].tab==='game'&&trail[trail.length-1].g===g)return window.goBack();
 else if(a==='next'||a==='nextside')a=a==='next'?'chapter':'task';
 else if(a!==state.tab||g!==state.g||k!=null&&+k!==state.k){state.y=y;trail.push(state)}
 state={tab:a,g,k:k==null?undefined:+k};
 if(a==='game'||a==='chapter'||a==='task'){mem.last=g;save()}
 paint()
});
function resultsRefresh(){
 let tab=state.tab;
 if(tab==='library')$('#front').hidden=!!norm(state.q||'');
 $('#output').innerHTML=({catalog:catalogRows,library:libraryRows,dex:dexRows,game:gameRows,sides:taskRows})[tab](state.g||'')
}
document.addEventListener('input',e=>{
 if(e.target.id!=='query')return;
 state.q=e.target.value;state.count=40;resultsRefresh()
});
document.addEventListener('change',e=>{
 let key=e.target.dataset.choice;if(!key)return;
 let val=e.target.value;
 if(key==='edition')state={tab:'dex',g:val};
 else state[key]=key==='form'?val:+val;
 state.count=40;paint(scrollY)
});
paint();

})();
