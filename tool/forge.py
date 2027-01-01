"""Extract only the English player-facing subset of MHRice's game tables."""
import json
import re
from collections import defaultdict
from data import fetch, RISE, snapshot

WEAPONS = dict(great_sword='Great Sword', short_sword='Sword & Shield', hammer='Hammer',
               lance='Lance', long_sword='Long Sword', slash_axe='Switch Axe',
               gun_lance='Gunlance', dual_blades='Dual Blades', horn='Hunting Horn',
               insect_glaive='Insect Glaive', charge_axe='Charge Blade',
               light_bowgun='Light Bowgun', heavy_bowgun='Heavy Bowgun', bow='Bow')


def messages(d, key):
    for suffix in ('', '_mr'):
        for row in d[key+suffix]['entries']:
            text = row['content'][1].strip()
            ids = [int(v) for v in re.findall(r'\d+', row['name'])]
            if ids and text and 'Rejected' not in text and '_None_' not in row['name']:
                yield ids, ' '.join(re.sub('<[^>]*>', '', text).split())


def names(d, key):
    return {i[0]: text for i, text in messages(d, key)}


def pair(v):
    return next(iter(v.items())) if isinstance(v, dict) else ('', -1)


def uid(v):
    k, i = pair(v)
    return f'{k}{i}'


def skill_key(k):
    # Master Rank indices for skill and jewel localization start at 200.
    kind, i = pair(k)
    return f'Skill{i + 200}' if kind == 'MrSkill' else uid(k)


def skills(r):
    return {skill_key(k): v for k, v in zip(r.get('skill_list', r.get('skill_id_list', [])),
                                       r.get('skill_lv_list', [])) if v and isinstance(k, dict)}


def slots(counts):
    return [lv for lv, count in enumerate(counts, 1) for _ in range(count)]


def build():
    d = json.loads(fetch(RISE, lambda b: len(b)>100000000 and 'great_sword' in json.loads(b)))
    gear = {}
    # Zenny formulas follow MHRice src/extract/gen_{weapon,armor,skill,otomo}.rs.
    prices = {}
    category = names(d, 'material_category_msg')
    items = names(d, 'items_name_msg')
    def recipes(table, action):
        for r in table['param']:
            r = r.get('base', r)
            key = uid(r['id'])
            if key not in gear:
                continue
            mats = {}
            for item, count in zip(r.get('item', r.get('item_id_list', r.get('item_list', []))),
                                   r.get('item_num', r.get('item_num_list', []))):
                kind, i = pair(item)
                if count and kind=='Normal':
                    mats[f'i{i:04}'] = count
            rank, i = pair(r.get('material_category'))
            if rank and r['material_category_num']:
                mats[category.get(i+(200 if rank=='Mr' else 1), 'Category material')+' points'] = r['material_category_num']
            if mats:
                gear[key][action] = mats
                gear[key].setdefault('prices', {})[action] = prices[key][action]
    for k, group in WEAPONS.items():
        w = d[k]
        labels = names(w, 'name')
        for r in w['base_data']['param']:
            while 'base' in r:
                r = {**r['base'], **{k:v for k,v in r.items() if k!='base'}}
            i = pair(r['id'])[1]
            if i not in labels:
                continue
            prices[uid(r['id'])] = {'Forge': r['base_val']*3//2, 'Upgrade': r['base_val']}
            element = r.get('main_element_type','None')
            text = f"Attack {r['atk']} · Affinity {r['critical_rate']}% · Rarity {r['rare_type']}"
            if element!='None':
                text += f" · {element} {r['main_element_val']}"
            gear[uid(r['id'])] = dict(n=labels[i], group=group, text=text, slots=slots(r['slot_num_list']))
        tree = w['tree']['param']
        nodes = {(uid(x['tree_type']), x['index']):uid(x['weapon_id']) for x in tree}
        for x in tree:
            key = uid(x['weapon_id'])
            prev = nodes.get((uid(x['prev_weapon_type']),x['prev_weapon_index']))
            if key in gear and prev in gear and key!=prev:
                gear[key]['previous'] = prev
                gear[prev].setdefault('next', []).append(key)
        recipes(w['product'],'Forge')
        recipes(w['process'],'Upgrade')
    levels = defaultdict(dict)
    for ids, text in messages(d, 'player_skill_detail_msg'):
        if len(ids)==2:
            levels[ids[0]][ids[1]] = text
    explanations = names(d, 'player_skill_explain_msg')
    for i, label in names(d, 'player_skill_name_msg').items():
        entries = levels[i]
        gear[f'Skill{i}'] = dict(n=label,group='Skills', text=explanations.get(i, '')+'\n'+'\n'.join(
            f'Lv. {lv+1} · {entries[lv]}' for lv in sorted(entries)))
    labels = names(d,'decorations_name_msg')
    for r in d['decorations']['param']:
        kind, i = pair(r['id'])
        if kind == 'MrDeco':
            i += 200
        if i in labels:
            prices[uid(r['id'])] = {'Forge': r['base_price']*2}
            gear[uid(r['id'])] = dict(n=labels[i],group='Decorations',
                text=f"Slot level {r['decoration_lv']}",skills=skills(r))
    recipes(d['decorations_product'],'Forge')
    labels = {k:names(d,'armor_'+k.lower()+'_name_msg') for k in ['Head','Chest','Arm','Waist','Leg']}
    for r in d['armor']['param']:
        k, i = pair(r['pl_armor_id'])
        if r['is_valid'] and i in labels.get(k,{}):
            prices[uid(r['pl_armor_id'])] = {'Forge': r['value']}
            res = [r[x+'_reg_val'] for x in ['fire','water','thunder','ice','dragon']]
            gear[uid(r['pl_armor_id'])] = dict(n=labels[k][i],group='Armor',part=k,
                text=f"{k} · Defense {r['def_val']} · Rarity {r['rare']}", stats=[r['def_val'],*res],
                skills=skills(r), slots=slots(r['decorations_num_list']))
    recipes(d['armor_product'],'Forge')
    for buddy, group in [('airou','Palico'),('dog','Palamute')]:
        for kind in ('weapon','armor'):
            table = buddy+'_'+kind
            for part in ([''] if kind=='weapon' else ['head','chest']):
                labels = names(d,table+('_'+part if part else '')+'_name')
                for r in d[table]['param']:
                    key, i = pair(r['id'])
                    if not key.lower().endswith(part) or i not in labels:
                        continue
                    prices[uid(r['id'])] = {'Forge': r['sell_value']*3//2}
                    text = f"Defense {r['def']}" if part else 'Melee / ranged attack · '+' / '.join(map(str,r['atk_val_list']))
                    gear[uid(r['id'])] = dict(n=labels[i], group=group, text=text)
            recipes(d[table+'_product'],'Forge')
    groups = {x['group'] for x in gear.values()}
    if not set(WEAPONS.values()) <= groups:
        raise ValueError('Weapon category missing')
    for row in gear.values():
        for skill in row.get('skills', {}):
            if skill not in gear:
                raise ValueError(f'Broken skill link {skill}')
        for action in ['Forge','Upgrade']:
            for key in list(row.get(action,{})):
                if re.fullmatch(r'i\d+',key) and int(key[1:]) not in items:
                    raise ValueError(key)
    snapshot('gear', RISE, gear, 4000)


if __name__=='__main__':
    build()
