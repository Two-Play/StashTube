"""Tests for dev_certificates.py: python3 -m unittest discover -s tool/release"""
import base64
import json
import os
import shutil
import subprocess
import tempfile
import unittest

from dev_certificates import der_to_raw, to_revoke_api, to_revoke_new, token


def cert(id, type, name=''):
    return {'id': id, 'type': 'certificates', 'attributes': {'certificateType': type, 'name': name}}


CERTIFICATES = [
    cert('a', 'DEVELOPMENT', 'Apple Development: Created via API (TPULEB64W2)'),
    cert('b', 'DEVELOPMENT', 'Apple Development: Jane Doe (ABC123)'),
    cert('c', 'DISTRIBUTION', 'Apple Distribution: Created via API (TPULEB64W2)'),
    cert('d', 'IOS_DEVELOPMENT', 'iPhone Developer: Created via API (TPULEB64W2)'),
]


class SelectionTest(unittest.TestCase):
    def test_new_only_development(self):
        self.assertEqual([c['id'] for c in to_revoke_new(CERTIFICATES, {'b'})], ['a', 'd'])
        self.assertEqual(to_revoke_new(CERTIFICATES, {'a', 'b', 'd'}), [])

    def test_api_created_only_development(self):
        self.assertEqual([c['id'] for c in to_revoke_api(CERTIFICATES)], ['a', 'd'])


class SignatureTest(unittest.TestCase):
    def test_der_to_raw(self):
        # r with a leading zero byte (high bit set), s shorter than 32 bytes.
        r = b'\x80' + b'\x01' * 31
        s = b'\x02' * 30
        der = b'\x30' + bytes([4 + 33 + 30]) + b'\x02\x21\x00' + r + b'\x02\x1e' + s
        self.assertEqual(der_to_raw(der), r + b'\x00\x00' + s)

    @unittest.skipUnless(shutil.which('openssl'), 'needs openssl')
    def test_token_verifies(self):
        with tempfile.TemporaryDirectory() as tmp:
            key = os.path.join(tmp, 'AuthKey.p8')
            pub = os.path.join(tmp, 'pub.pem')
            subprocess.run(['openssl', 'genpkey', '-algorithm', 'EC', '-pkeyopt', 'ec_paramgen_curve:P-256',
                            '-out', key], check=True, capture_output=True)
            subprocess.run(['openssl', 'pkey', '-in', key, '-pubout', '-out', pub], check=True, capture_output=True)
            jwt = token('KEY', 'ISSUER', key, now=1000)
            header, payload, signature = jwt.split('.')
            pad = lambda s: s + '=' * (-len(s) % 4)
            self.assertEqual(json.loads(base64.urlsafe_b64decode(pad(header)))['kid'], 'KEY')
            claims = json.loads(base64.urlsafe_b64decode(pad(payload)))
            self.assertEqual((claims['iss'], claims['exp'], claims['aud']), ('ISSUER', 1600, 'appstoreconnect-v1'))
            raw = base64.urlsafe_b64decode(pad(signature))
            self.assertEqual(len(raw), 64)
            # Back to DER for openssl to verify.
            def integer(b):
                b = b.lstrip(b'\x00') or b'\x00'
                if b[0] & 0x80:
                    b = b'\x00' + b
                return b'\x02' + bytes([len(b)]) + b
            body = integer(raw[:32]) + integer(raw[32:])
            sig = os.path.join(tmp, 'sig')
            with open(sig, 'wb') as f:
                f.write(b'\x30' + bytes([len(body)]) + body)
            result = subprocess.run(['openssl', 'dgst', '-sha256', '-verify', pub, '-signature', sig],
                                    input=f'{header}.{payload}'.encode(), capture_output=True)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)


if __name__ == '__main__':
    unittest.main()
