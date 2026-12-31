"""Package optional offline content as immutable, checksummed release assets."""
import os
import base64
from hyrule import TITLES, collection
import json
from data import Path, atomic, compact, digest

OUT = Path('packs')


def pack(key, data):
    raw = compact(dict(schema=1, key=key, data=data))
    sha = digest(raw)
    name = f'{key}-{sha[:16]}.pack'
    atomic(OUT/name, raw)
    return dict(size=len(raw), sha=sha)


def build():
    for old in OUT.glob('*.pack'):
        old.unlink()
    shiny = {p.stem:base64.b64encode(p.read_bytes()).decode()
             for p in sorted(Path('assets/shiny').glob('*.webp'))}
    if len(shiny)<1000:
        raise ValueError('Run prepare_artwork.sh first')
    catalog = dict(shiny=pack('shiny', shiny))
    for key in ['field','gear']:
        catalog[key]=pack(key,json.loads(Path(f'assets/{key}.json').read_bytes())['data'])
    previews = {}
    for key in TITLES:
        data = collection(key)
        catalog[key] = pack(key, data)
        if os.getenv('GITHUB_REF_TYPE') != 'tag':
            previews[key] = data
    atomic(Path('assets/preview.json'), compact(previews))
    atomic(OUT/'atlas-v1.json',compact(catalog))
    print(catalog)


if __name__=='__main__':
    build()
