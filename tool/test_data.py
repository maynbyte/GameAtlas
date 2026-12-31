import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
import data


class SnapshotTests(unittest.TestCase):
    def test_failed_refresh_keeps_last_good_snapshot(self):
        with tempfile.TemporaryDirectory() as tmp, patch.object(data, 'CACHE', Path(tmp)):
            url = 'https://example.invalid/test'
            key = Path(tmp) / data.digest(url.encode())
            key.write_bytes(b'good')
            def download(args, **kwargs):
                Path(args[-2]).write_bytes(b'bad')
            with patch.dict('os.environ', ATLAS_REFRESH='1'), patch('subprocess.run', download):
                self.assertEqual(data.fetch(url, lambda b: b == b'good'), b'good')
            self.assertEqual(key.read_bytes(), b'good')

    def test_incomplete_data(self):
        with self.assertRaises(ValueError):
            data.snapshot('empty', 'test', {}, 1)
