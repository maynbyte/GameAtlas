"""Build verified offline snapshots. Only the build machine contacts upstream."""
import hashlib
import json
import os
import subprocess
import tempfile
from pathlib import Path

CACHE = Path(os.getenv('ATLAS_CACHE', '.atlas'))
PIN = 'acf7a9d3a061c6865648e8dc6ce970ae664962fc'
POKE = f'https://raw.githubusercontent.com/PokeAPI/pokeapi/{PIN}/data/v2/csv/'
RISE = 'https://mhrise.mhrice.info/mhrice.json'
HYRULE = 'https://api.hyrule-compendium.com/v3/'


def digest(data):
    return hashlib.sha256(data).hexdigest()


def compact(value):
    return json.dumps(value, ensure_ascii=False, separators=(',', ':'), allow_nan=False).encode()


def atomic(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as f:
        f.write(data)
    Path(f.name).replace(path)


def fetch(url, check):
    """Never overwrite a good cache entry with a partial or malformed response."""
    CACHE.mkdir(parents=True, exist_ok=True)
    path = CACHE / digest(url.encode())
    try:
        if not path.exists() or os.getenv('ATLAS_REFRESH'):
            with tempfile.TemporaryDirectory() as tmp:
                out = Path(tmp) / 'download'
                subprocess.run(['curl', '-fsSL', '--proto', '=https', '--retry', '2',
                                '--max-time', '180', '-o', out, url], check=True)
                data = out.read_bytes()
                if not check(data):
                    raise ValueError(url)
                atomic(path, data)
                return data
    except (OSError, subprocess.CalledProcessError, ValueError):
        if not path.exists():
            raise
        print('Using previous snapshot for', url)
    data = path.read_bytes()
    if not check(data):
        raise ValueError(f'Invalid snapshot for {url}')
    return data


def snapshot(name, source, data, minimum):
    if len(data) < minimum or not all(isinstance(v, dict) for v in data.values()):
        raise ValueError(f'Incomplete {name}')
    payload = compact(data)
    version = digest(payload)[:16]
    atomic(Path(f'assets/{name}.json'), compact(dict(source=source, version=version, data=data)))
    print(name, len(data), version, len(payload), 'bytes')


def verify():
    manifest = {}
    for name, minimum in [('dex', 1025), ('games', 28), ('rise', 2700), ('places', 1)]:
        data = json.loads(Path(f'assets/{name}.json').read_bytes())
        if len(data['p'] if name == 'dex' else data) < minimum:
            raise ValueError(name)
        manifest[name] = digest(compact(data))[:16]
    atomic(Path('assets/versions.json'), compact(manifest))
    print(manifest)


if __name__ == '__main__':
    verify()
    # Check that the pinned tables are reachable or available in the build cache.
    fetch(POKE + 'moves.csv', lambda b: b.startswith(b'id,identifier,') and b.count(b'\n') > 800)
