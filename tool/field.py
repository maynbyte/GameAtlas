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


def build():
    data = {}
    effects = english('move_effect_prose', 'short_effect')
    names = english('move_names')
    for r in rows('moves'):
        i = r['id']
        if i not in names or int(i) >= 10000:
            continue
        effect = effects.get(r['effect_id'], '').replace('$effect_chance', r['effect_chance'] or '?')
        kind = {'1': 'Status', '2': 'Physical', '3': 'Special'}[r['damage_class_id']]
        stats = ' · '.join([kind, 'Power ' + (r['power'] or '—'),
                           'Accuracy ' + (r['accuracy'] or '—'), 'PP ' + (r['pp'] or '—')])
        data['move'+i] = dict(n=names[i], group='Moves', text=stats, detail=effect, type=r['type_id'])
    for key, group in [('ability', 'Abilities'), ('item', 'Items')]:
        prose = english(key+'_prose', 'short_effect')
        for i, name in english(key+'_names').items():
            if name and name != '???':
                data[key+i] = dict(n=name, group=group, text=prose.get(i) or 'Effect unavailable')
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
