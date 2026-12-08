"""Tworzy web/.well-known/assetlinks.json – dowód dla Androida, że aplikacja i strona należą do tego samego właściciela.
Bez tego aplikacja działa, ale pokazuje pasek adresu. Odciski SHA-256:
  - z klucza w sekretach (KEYSTORE_BASE64 / KEYSTORE_PASSWORD / KEY_ALIAS),
  - opcjonalnie PLAY_SHA256 (Konsola Play → Integralność aplikacji → Podpisywanie aplikacji), kilka po przecinku."""
import base64, json, os, re, subprocess, sys, tempfile

app_id = os.environ.get('APP_ID') or 'pl.elektroplan.app'
prints = []
ks = os.environ.get('KEYSTORE_BASE64', '').strip()
if ks:
    with tempfile.NamedTemporaryFile(suffix='.jks', delete=False) as f:
        f.write(base64.b64decode(ks))
    try:
        out = subprocess.run(['keytool', '-list', '-v', '-keystore', f.name, '-alias', os.environ.get('KEY_ALIAS') or 'elektroplan',
                              '-storepass', os.environ.get('KEYSTORE_PASSWORD', '')], capture_output=True, text=True).stdout
        m = re.search(r'SHA256:\s*([0-9A-F:]{95})', out)
        if m: prints.append(m.group(1))
        else: print('Nie odczytano odcisku z klucza (sprawdź hasło i alias)', file=sys.stderr)
    finally:
        os.unlink(f.name)
prints += [p.strip().upper() for p in os.environ.get('PLAY_SHA256', '').split(',') if p.strip()]
data = [] if not prints else [{
    'relation': ['delegate_permission/common.handle_all_urls'],
    'target': {'namespace': 'android_app', 'package_name': app_id, 'sha256_cert_fingerprints': sorted(set(prints))},
}]
print(json.dumps(data, indent=2))
