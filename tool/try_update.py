"""Only for the trial: a small update address on this computer, signed with a key made for the trial."""
import base64, hashlib, json, os, shutil, sys
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey as K

b = lambda x: base64.urlsafe_b64encode(x).rstrip(b'=').decode()
if sys.argv[1] == 'key':
    k = K.generate(); open('try.key', 'wb').write(k.private_bytes_raw()); print(b(k.public_key().public_bytes_raw())); sys.exit()
new, good = sys.argv[1:3]
k = K.from_private_bytes(open('try.key', 'rb').read()) if good == 'yes' else K.generate()
os.makedirs('site/releases', exist_ok=True); shutil.copy(new, 'site/releases/new.exe')
v = new.rsplit('-', 1)[1].removesuffix('.exe'); h = hashlib.sha256(open(new, 'rb').read()).hexdigest()
json.dump({'windows': {'version': v, 'url': 'http://127.0.0.1:8123/releases/new.exe', 'sha256': h, 'mb': 1, 'sig': b(k.sign(f'KJTFA-WINDOWS\n{v}\n{h}'.encode()))}}, open('site/releases/latest.json', 'w'))
print('offered', v, 'signature right:', good)
