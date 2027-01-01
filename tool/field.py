"""National reference tables. Edition-specific learnsets stay in dex.json."""
import csv
import io
import re
from collections import defaultdict
from data import fetch, POKE, PIN, snapshot


def rows(name):
    raw = fetch(POKE + name + '.csv', lambda b: b.count(b'\n') > 10 and b',' in b[:100])
    return csv.DictReader(io.StringIO(raw.decode('utf8')))


def english(table, column='name'):
    return {next(iter(r.values())): re.sub(r'\{[^}]*\}|\[|\]', '', r[column])
            for r in rows(table) if r['local_language_id'] == '9'}


def descriptions(kind):
    # Newer entries often lack the community's short effect. Fall back to
    # English reference text from a version that actually supports the move.
    texts = {}
    order = {r['id']: int(r['order']) for r in rows('version_groups')}
    for r in rows(kind+'_flavor_text'):
        if r['language_id'] != '9':
            continue
        i = r[kind+'_id']
        text = ' '.join(r['flavor_text'].split())
        if not text or (kind=='move' and 'cannot be used' in text.lower()) or text in ('???', '—'):
            continue
        rank = order.get(r['version_group_id'], 0)
        if i not in texts or texts[i][0] < rank:
            texts[i] = (rank, text)
    return {i:v[1] for i,v in texts.items()}


def build():
    data = {}
    effects = english('move_effect_prose', 'short_effect')
    names = english('move_names')
    fallback = descriptions('move')
    # The pinned flavor row for Tera Blast describes a different move.
    # See https://pokemondb.net/move/tera-blast
    fallback['851'] = 'While Terastallized, matches the user’s Tera Type and uses the stronger attacking stat.'
    for r in rows('moves'):
        i = r['id']
        if i not in names or int(i) >= 10000:
            continue
        effect = effects.get(r['effect_id'], '').replace('$effect_chance', r['effect_chance'] or '?')
        kind = {'1': 'Status', '2': 'Physical', '3': 'Special'}[r['damage_class_id']]
        stats = ' · '.join([kind, 'Power ' + (r['power'] or '—'),
                           'Accuracy ' + (r['accuracy'] or '—'), 'PP ' + (r['pp'] or '—')])
        data['move'+i] = dict(n=names[i], group='Moves', text=stats, detail=effect or fallback.get(i, 'Effect unavailable'), type=r['type_id'])
    for key, group in [('ability', 'Abilities'), ('item', 'Items')]:
        prose = descriptions(key)
        prose.update(english(key+'_prose', 'short_effect'))
        for i, name in english(key+'_names').items():
            if key=='ability' and int(i)>=10000:
                continue  # non-main-series spin-off abilities
            if name and name != '???':
                data[key+i] = dict(n=name, group=group, text=prose.get(i) or 'Effect unavailable')
    # Seven entries have no English effect at PIN. See Bulbapedia's Move
    # variations, Honey Tree and Strange Ball references.
    for i, effect in enumerate(('30% burn', '10% sleep', '30% poison',
                                '30% paralysis', '30% confusion'), 896):
        data[f'move{i}']['detail'] = f'Team Star exclusive · {effect} chance on hit.'
    data['item94']['text'] = 'In Sinnoh, spread Honey on a Honey Tree and return later to check for Pokémon.'
    data['item1663']['text'] = 'A substitute icon for a Poké Ball that the current game does not support.'
    stats = english('stat_names')
    for r in rows('natures'):
        a, b = stats[r['increased_stat_id']], stats[r['decreased_stat_id']]
        data['nature'+r['id']] = dict(n=r['identifier'].title(), group='Natures',
                                     text='Neutral' if a == b else f'+10% {a} · −10% {b}')
    groups = defaultdict(list)
    labels = {r['id']: r['identifier'] for r in rows('egg_groups')}
    for r in rows('pokemon_egg_groups'):
        groups[r['species_id']].append(labels[r['egg_group_id']])
    for r in rows('pokemon_species'):
        if int(r['id']) <= 1025:
            data['egg'+r['id']] = dict(groups=groups[r['id']], cycles=r['hatch_counter'], gender=r['gender_rate'])
    snapshot('field', 'PokéAPI '+PIN, data, 4000)


if __name__ == '__main__':
    build()
