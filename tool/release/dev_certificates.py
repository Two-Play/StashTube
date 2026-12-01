"""Revokes the Apple Development certificates the TestFlight workflow leaves.

Xcode's automatic signing archives with a development certificate. A CI
runner starts without one (and without its private key), so every run
creates a new one through the App Store Connect API key, until the team
reaches Apple's limit and archiving fails ("Your account has reached the
maximum number of certificates"). The upload itself is signed with the
cloud-managed distribution certificate, which this never touches.

    dev_certificates.py snapshot FILE   saves the development certificates' ids
    dev_certificates.py revoke-new FILE revokes development certificates not in FILE
    dev_certificates.py revoke-api      revokes development certificates created
                                        through the API (earlier runs' leftovers)

Environment: APPSTORE_KEY_ID, APPSTORE_ISSUER_ID and KEY_PATH (the .p8 file).
Revoking a development certificate only invalidates development profiles,
which automatic signing creates again; TestFlight and App Store builds stay.

Only the standard library and the openssl command: no packages to install.
"""
import base64
import json
import os
import subprocess
import sys
import time
import urllib.request

API = 'https://api.appstoreconnect.apple.com/v1'
DEVELOPMENT_TYPES = {'DEVELOPMENT', 'IOS_DEVELOPMENT'}
# Xcode names the certificates it creates with an API key like this.
API_CREATED = 'Created via API'


def _b64url(data):
    return base64.urlsafe_b64encode(data).rstrip(b'=').decode()


def der_to_raw(der, size=32):
    """An ECDSA signature in DER (openssl's output) as JWT's r || s."""
    if der[0] != 0x30:
        raise ValueError('not a DER sequence')
    pos = 2 if der[1] < 0x80 else 2 + (der[1] & 0x7F)
    parts = []
    for _ in range(2):
        if der[pos] != 0x02:
            raise ValueError('not a DER integer')
        length = der[pos + 1]
        value = der[pos + 2:pos + 2 + length].lstrip(b'\x00')
        if len(value) > size:
            raise ValueError('integer too long')
        parts.append(value.rjust(size, b'\x00'))
        pos += 2 + length
    return parts[0] + parts[1]


def token(key_id, issuer_id, key_path, now=None):
    now = int(now if now is not None else time.time())
    header = {'alg': 'ES256', 'kid': key_id, 'typ': 'JWT'}
    payload = {'iss': issuer_id, 'iat': now, 'exp': now + 600, 'aud': 'appstoreconnect-v1'}
    signing_input = f'{_b64url(json.dumps(header).encode())}.{_b64url(json.dumps(payload).encode())}'
    der = subprocess.run(['openssl', 'dgst', '-sha256', '-sign', key_path],
                         input=signing_input.encode(), capture_output=True, check=True).stdout
    return f'{signing_input}.{_b64url(der_to_raw(der))}'


def development(certificates):
    """The development certificates of an API answer's `data`."""
    return [c for c in certificates if c['attributes'].get('certificateType') in DEVELOPMENT_TYPES]


def to_revoke_new(certificates, known_ids):
    return [c for c in development(certificates) if c['id'] not in known_ids]


def to_revoke_api(certificates):
    return [c for c in development(certificates)
            if API_CREATED in (c['attributes'].get('name') or c['attributes'].get('displayName') or '')]


def _request(method, url, jwt):
    request = urllib.request.Request(url, method=method, headers={'Authorization': f'Bearer {jwt}'})
    with urllib.request.urlopen(request, timeout=30) as response:
        body = response.read()
    return json.loads(body) if body else None


def _certificates(jwt):
    url = f'{API}/certificates?limit=200&fields[certificates]=certificateType,name,displayName'
    found = []
    while url:
        page = _request('GET', url, jwt)
        found += page['data']
        url = page.get('links', {}).get('next')
    return found


def _revoke(certificates, jwt):
    for c in certificates:
        name = c['attributes'].get('name') or c['attributes'].get('displayName') or ''
        print(f'Revoking {c["id"]} ({name})')
        _request('DELETE', f'{API}/certificates/{c["id"]}', jwt)
    if not certificates:
        print('Nothing to revoke.')


def main(argv):
    if len(argv) < 2 or argv[1] not in ('snapshot', 'revoke-new', 'revoke-api'):
        print(__doc__)
        return 2
    jwt = token(os.environ['APPSTORE_KEY_ID'], os.environ['APPSTORE_ISSUER_ID'], os.environ['KEY_PATH'])
    certificates = _certificates(jwt)
    command = argv[1]
    if command == 'snapshot':
        ids = [c['id'] for c in development(certificates)]
        with open(argv[2], 'w') as f:
            json.dump(ids, f)
        print(f'{len(ids)} development certificates.')
    elif command == 'revoke-new':
        with open(argv[2]) as f:
            known = set(json.load(f))
        _revoke(to_revoke_new(certificates, known), jwt)
    else:
        _revoke(to_revoke_api(certificates), jwt)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
