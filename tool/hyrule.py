"""Build factual compendium entries, map points and original guide notes."""
import json
from data import HYRULE, Path, fetch

BOTW = 'https://objmap.zeldamods.org/game_files/'
TOTK = ('https://raw.githubusercontent.com/zeldamods/objmap-totk/'
        '271ecbd3a95fdf4c75a20df26b8562b6027e0bb7/public/game_files/')
TITLES = {'botw':(BOTW,380,136),'totk':(TOTK,500,152)}


def read(url,valid):
    return json.loads(fetch(url, lambda raw: valid(json.loads(raw))))


def collection(game):
    maps, minimum, shrines = TITLES[game]
    entries = read(HYRULE+'compendium/all?game='+game,
                   lambda x:len(x.get('data',[]))>=minimum)['data']
    result = json.loads(Path('tool/'+game+'.json').read_bytes())
    def add(key,name,group,lines,**extra):
        if key in result:
            raise ValueError('Duplicate ID '+key)
        result[key]=dict(n=name, group=group, text='\n'.join(lines), **extra)
    for r in entries:
        lines=[]
        if r.get('common_locations'):
            lines.append('Usually found in '+' · '.join(r['common_locations']))
        if r.get('drops'):
            lines.append('Drops · '+', '.join(r['drops']))
        for k,v in {**(r.get('properties') or {}), **{k:r.get(k) for k in
                    ('hearts_recovered','cooking_effect','fuse_attack_power')}}.items():
            if v is not None and v!='':
                lines.append(k.replace('_',' ').capitalize()+' · '+str(v))
        add('entry'+str(r['id']),r['name'].title(),r['category'].title(),lines,
            number=r['id'],fuse=r.get('fuse_attack_power'),attack=(r.get('properties') or {}).get('attack'))
    markers=read(maps+'map_summary/MainField/static.json',lambda x:
                 len(x['markers']['Dungeon'])==shrines and len(x['markers']['Korok'])==900)['markers']
    names=read(maps+'text/StaticMsg/Dungeon.json',lambda x:'Dungeon000' in x)
    places=read(maps+'text/StaticMsg/LocationMarker.json',lambda x:len(x)>100)
    hints=json.loads(Path('tool/'+game+'_hints.json').read_bytes())
    groups={'Dungeon':'Shrines','Korok':'Koroks','Tower':'Towers','Place':'Settlements'}
    if game=='totk':
        groups.update(CheckPoint='Lightroots',Dispenser='Devices',Chasm='Chasms',
                      DragonTears='Dragon tears')
        markers['Dispenser']=markers['Dispensers']
    regions={}
    if game=='botw':
        for r in read(HYRULE+'regions/all',lambda x:len(x['data'])>=8)['data']:
            for s in r['shrines']+r['dlc_shrines']:
                regions[s['name'].lower()]=r['name'].title()
    for kind,group in groups.items():
        for x in markers[kind]:
            key=x['id'] if kind=='Dispenser' else x.get('MessageID') or x['id']
            if kind=='Place' and key in result:
                continue  # Near/far labels for the same statue
            pos=x['Translate']
            coords=[round(pos['X']),-round(pos['Z']),round(pos['Y'])]
            label=places.get(key,key)
            lines=[]
            if kind=='Dispenser':
                label='Zonai dispenser · '+x['map_name'].replace('_',' ')
                lines.append(' · '.join(x['ui_equip']))
            if kind=='CheckPoint':
                lines.append('Surface partner · '+names[key.replace('CheckPoint','Dungeon')])
            if game=='totk' and kind=='Dungeon':
                root=places.get(key.replace('Dungeon','CheckPoint'))
                lines.append('Depths partner · '+root if root else 'Sky shrine')
                if x.get('ShrineInCave'):
                    lines.append('Look for a cave entrance.')
            if kind=='Korok':
                label='Korok '+key
                key='Korok'+key
                lines.append('Search the marked area for a puzzle or an unusual object.')
            if kind=='Dungeon':
                label=names[key]
                short=names.get(key+'_master',label).lower()
                if short in regions:
                    lines.append(regions[short])
                if game=='botw' and int(key[-3:])>=120:
                    lines.append('The Champions’ Ballad · DLC')
                if names.get(key+'_sub'):
                    lines.append(names[key+'_sub'])
                if short in hints:
                    lines.append(hints[short])
            add(key,label,group,lines,xyz=coords)
    return result
