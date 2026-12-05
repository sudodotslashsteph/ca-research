"""Build a portable companion ZIP and SHA-256 manifest; excludes TeX scratch files."""
from pathlib import Path
import hashlib
import zipfile

root = Path(__file__).resolve().parent
excluded = {'.aux', '.log', '.out', '.toc', '.pyc'}
files = sorted(p for p in root.rglob('*') if p.is_file()
               and p.name not in {'companion.zip', 'SHA256SUMS.txt', '.gitignore'}
               and p.suffix not in excluded and '__pycache__' not in p.parts)
manifest = root / 'SHA256SUMS.txt'
manifest.write_text(''.join(hashlib.sha256(p.read_bytes()).hexdigest() + '  '
                          + p.relative_to(root).as_posix() + '\n' for p in files))
with zipfile.ZipFile(root / 'companion.zip', 'w', zipfile.ZIP_DEFLATED) as archive:
    for p in files + [manifest]:
        archive.write(p, 'ca-damage-propagation/' + p.relative_to(root).as_posix())
print(f'Packaged {len(files)+1} files.')
