#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
"""mkroots.py bundle.pem out -- /etc/ssl/roots, whom https believes, of a bundle of PEM certificates.

wget(1)'s way to the card's TLS (src/userland/fcrypt/ftls.c) looks them up in it by subject.
All numbers are low byte first.  How many roots there are (2); for each a sum of its subject (2)
and where it is in the file (4); and there the length of the subject (2) and of the certificate
(2), and both, as DER.  The bundle is Mozilla's list as curl.se/docs/caextract.html
has it.  mkroots.py --self-test looks at the reading of DER.
"""
import base64, hashlib, re, struct, sys

MAX_SUBJECT = 512       # ftls.c's room for one
MAX_CERT = 2038         # a request to the card, less what goes before it
MAX_ROOTS = 256


def key(name):
    """ftls.c's sum of a subject."""
    k = 0
    for b in name:
        k = (k * 31 + b) & 0xFFFF
    return k


def part(der, at):
    """Where what is in the part at at begins and ends."""
    n, at = der[at + 1], at + 2
    if n & 0x80:
        k = n & 0x7F
        n, at = int.from_bytes(der[at:at + k], "big"), at + k
    if at + n > len(der):
        raise ValueError("a certificate that is cut short")
    return at, at + n


def subject(der):
    """[version] serial algorithm issuer dates SUBJECT, in the first part of the first."""
    at = part(der, part(der, 0)[0])[0]
    if der[at] == 0xA0:
        at = part(der, at)[1]
    for _ in range(4):
        at = part(der, at)[1]
    return der[at:part(der, at)[1]]


def roots(pem):
    out, seen = [], set()
    for c in re.findall("-----BEGIN CERTIFICATE-----(.*?)-----END", pem, re.S):
        der = base64.b64decode(c)
        name = subject(der)
        if der in seen:
            continue
        seen.add(der)
        if len(der) > MAX_CERT or len(name) > MAX_SUBJECT:
            sys.exit("mkroots: one of %d bytes, with a name of %d, does not fit" % (len(der), len(name)))
        out.append((name, der))
    if not 0 < len(out) <= MAX_ROOTS:
        sys.exit("mkroots: %d certificates" % len(out))
    return out


def the_file(certs):
    index, body, at = struct.pack("<H", len(certs)), b"", 2 + 6 * len(certs)
    for name, der in certs:
        index += struct.pack("<HI", key(name), at + len(body))
        body += struct.pack("<HH", len(name), len(der)) + name + der
    return index + body


def self_test():
    def tlv(tag, body):
        n = len(body)
        return bytes([tag]) + (bytes([n]) if n < 128 else b"\x82" + struct.pack(">H", n)) + body
    name = tlv(0x30, b"n" * 200)
    for version in (b"", tlv(0xA0, b"\x02\x01\x02")):
        cert = tlv(0x30, tlv(0x30, version + tlv(2, b"1") + tlv(0x30, b"a") + tlv(0x30, b"issuer") +
                                   tlv(0x30, b"dates") + name + tlv(0x30, b"key" * 90)) + tlv(3, b"signature"))
        assert subject(cert) == name
        pem = "-----BEGIN CERTIFICATE-----\n%s\n-----END CERTIFICATE-----\n" % base64.b64encode(cert).decode()
        assert roots(pem * 2) == [(name, cert)]
        f = the_file([(b"x", b"y"), (name, cert)])
        n, k, at = (*struct.unpack_from("<H", f), *struct.unpack_from("<HI", f, 8))
        assert (n, k) == (2, key(name)) and f[at:] == struct.pack("<HH", len(name), len(cert)) + name + cert
        try:
            subject(cert[:100])
        except (ValueError, IndexError):
            pass
        else:
            raise AssertionError("a short one was taken")
    print("mkroots: good")


if __name__ == "__main__":
    if sys.argv[1:] == ["--self-test"]:
        self_test()
    elif len(sys.argv) != 3:
        sys.exit(__doc__.split("\n")[0])
    else:
        made = roots(open(sys.argv[1], encoding="utf-8").read())
        whole = the_file(made)
        open(sys.argv[2], "wb").write(whole)
        print("%d roots, %d bytes" % (len(made), len(whole)))
