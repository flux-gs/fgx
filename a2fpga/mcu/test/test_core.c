/*
 * test_core.c -- the published vectors, malformed requests and the framing,
 * through cardmcu_request() and cardlink_*() only.  "test_core speed" times it;
 * "test_core record file" also writes down what was asked and answered.
 * SPDX-License-Identifier: MIT
 */
#include "helpers.h"

static void
test_hashes(void)
{
        /* FIPS 180-4's examples, as NIST publishes them */
        static const struct {
                int alg;
                const char *msg, *digest;
        } v[] = {
                { 1, "abc", "a9993e364706816aba3e25717850c26c9cd0d89d" },
                { 1, "", "da39a3ee5e6b4b0d3255bfef95601890afd80709" },
                { 1, "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq",
                  "84983e441c3bd26ebaae4aa1f95129e5e54670f1" },
                { 2, "abc", "ba7816bf8f01cfea414140de5dae2223"
                  "b00361a396177a9cb410ff61f20015ad" },
                { 2, "", "e3b0c44298fc1c149afbf4c8996fb924"
                  "27ae41e4649b934ca495991b7852b855" },
                { 2, "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq",
                  "248d6a61d20638b8e5c026930c3e6039"
                  "a33ce45964ff2167f6ecedd419db06c1" },
                { 3, "abc", "ddaf35a193617abacc417349ae204131"
                  "12e6fa4e89a97ea20a9eeee64b55d39a"
                  "2192992a274fc1a836ba3c23a3feebbd"
                  "454d4423643ce80e2a9ac94fa54ca49f" },
                { 3, "", "cf83e1357eefb8bdf1542850d66d8007"
                  "d620e4050b5715dc83f4a921d36ce9ce"
                  "47d0d13c5d85f2b0ff8318d2877eec2f"
                  "63b931bd47417a81a538327af927da3e" },
                { 3, ("abcdefghbcdefghicdefghijdefghijkefghijklfghijklm"
                  "ghijklmnhijklmnoijklmnopjklmnopqklmnopqrlmnopqrs"
                  "mnopqrstnopqrstu"),
                  "8e959b75dae313da8cf4f72814fc143f"
                  "8f7779c6eb9f7fa17299aeadb6889018"
                  "501d289e4900f7e4331b99dec4b5433a"
                  "c7d329eeb6dd26545e96e55b874be909" },
        };
        static const char *million[] = { NULL,
                "34aa973cd4c4daa4f61eeb2bdbad27316534016f",
                "cdc76e5c9914fb9281a1c7e284d73e67f1809a48a497200e046d39ccc7112cd0",
                "e718483d0ce769644e2e42c7bc15b4638e1f98b13b2044285632a803afa973eb"
                "de0ff244877ea60a4cb0432ce577c31beb009c5c2c49aa2e4eadb217ad8cc09b" };
        uint8_t a[1000], want[64], data[300];
        size_t i, n, cut, size;
        int alg;

        for (i = 0; i < sizeof v / sizeof v[0]; i++) {
                op(CARDMCU_HASH);
                byte(v[i].alg);
                bytes(v[i].msg, strlen(v[i].msg));
                send();
                CHECK(answer(v[i].digest));
        }
        memset(a, 'a', sizeof a);
        for (alg = 1; alg <= 3; alg++) {
                op(CARDMCU_HASH_START), byte(alg), byte(alg);
                CHECK(send() == 0 && resplen == 2);
        }
        for (i = 0; i < 1000; i++)              /* three slots in step */
                for (alg = 1; alg <= 3; alg++) {
                        op(CARDMCU_HASH_DATA), byte(alg), bytes(a, 1000);
                        if (send() != 0)
                                CHECK(!"hash data");
                }
        for (alg = 1; alg <= 3; alg++) {
                op(CARDMCU_HASH_END), byte(alg);
                send();
                CHECK(answer(million[alg]));
                CHECK(send() == CARDMCU_ESLOT);         /* the slot is empty */
        }

        /* One shot against every cut in two, at lengths around the blocks. */
        for (i = 0; i < sizeof data; i++)
                data[i] = (uint8_t)rnd();
        for (alg = 1; alg <= 3; alg++)
                for (n = 0; n <= 260; n++) {
                        size = alg == 3 ? 128 : 64;
                        if (n % size > 2 && n % size < size / 8 * 7 - 2)
                                continue;
                        op(CARDMCU_HASH), byte(alg), bytes(data, n);
                        CHECK(send() == 0);
                        memcpy(want, resp + 2, resplen - 2);
                        for (cut = 0; cut <= n; cut++) {
                                op(CARDMCU_HASH_START), byte(0), byte(alg);
                                send();
                                op(CARDMCU_HASH_DATA), byte(0), bytes(data, cut);
                                send();
                                op(CARDMCU_HASH_DATA), byte(0),
                                    bytes(data + cut, n - cut);
                                send();
                                op(CARDMCU_HASH_END), byte(0);
                                send();
                                CHECK(resp[1] == 0 &&
                                    !memcmp(resp + 2, want, resplen - 2));
                        }
                }
}

static void
hmac(int alg, const char *key, const char *msg, const char *tag)
{
        size_t at, n;

        op(CARDMCU_HMAC), byte(alg), byte(0);
        at = reqlen - 1;
        n = hex(key);
        req[at] = (uint8_t)n;
        hex(msg);
        send();
        CHECK(answer(tag));
}

static void
repeat(char *out, const char *pair, int n)
{
        for (*out = 0; n > 0; n--)
                strcat(out, pair);
}

static void
test_hmac(void)
{
        char k20[41], k80[161], k131[263], dd[101];

        repeat(k20, "0b", 20);
        repeat(k80, "aa", 80);
        repeat(k131, "aa", 131);
        repeat(dd, "dd", 50);
        /* RFC 2202 */
        hmac(1, k20, "4869205468657265",
            "b617318655057264e28bc0b6fb378c8ef146be00");
        hmac(1, "4a656665", "7768617420646f2079612077616e7420"
            "666f72206e6f7468696e673f",
            "effcdf6ae5eb2fa2d27416d5f184df9c259a7c79");
        repeat(k20, "aa", 20);
        hmac(1, k20, dd, "125d7342b9ac11cd91a39af48aa17b4f63f175d3");
        hmac(1, k80, "54657374205573696e67204c6172676572205468616e20426c6f"
            "636b2d53697a65204b6579202d2048617368204b6579204669727374",
            "aa4ae5e15272d00e95705637ce8a3b55ed402112");
        /* RFC 4231 */
        hmac(2, k20, dd, "773ea91e36800e46854db8ebd09181a7"
            "2959098b3ef8c122d9635514ced565fe");
        hmac(3, k20, dd, "fa73b0089d56a284efb0f0756c890be9"
            "b1b5dbdd8ee81a3655f83e33b2279d39"
            "bf3e848279a722c806b485a47e67c807"
            "b946a337bee8942674278859e13292fb");
        repeat(k20, "0b", 20);
        hmac(2, k20, "4869205468657265", "b0344c61d8db38535ca8afceaf0bf12b"
            "881dc200c9833da726e9376c2e32cff7");
        hmac(3, k20, "4869205468657265", "87aa7cdea5ef619d4ff0b4241a1d6cb0"
            "2379f4e2ce4ec2787ad0b30545e17cde"
            "daa833b7d6b8a702038b274eaea3f4e4"
            "be9d914eeb61f1702e696c203a126854");
        hmac(2, "4a656665", "7768617420646f2079612077616e7420"
            "666f72206e6f7468696e673f", "5bdcc146bf60754e6a042426089575c7"
            "5a003f089d2739839dec58b964ec3843");
        hmac(3, "4a656665", "7768617420646f2079612077616e7420"
            "666f72206e6f7468696e673f", "164b7a7bfcf819e2e395fbe73b56e0a3"
            "87bd64222e831fd610270cd7ea250554"
            "9758bf75c05a994a6d034f65f8f0e6fd"
            "caeab1a34d4a6b4b636e070a38bce737");
        hmac(2, k131, "54657374205573696e67204c6172676572205468616e20426c6f"
            "636b2d53697a65204b6579202d2048617368204b6579204669727374",
            "60e431591ee0b67f0d8a26aacbf5b77f"
            "8e0bc6213728c5140546040f0ee37f54");
        hmac(3, k131, "54657374205573696e67204c6172676572205468616e20426c6f"
            "636b2d53697a65204b6579202d2048617368204b6579204669727374",
            "80b24263c7c1a3ebb71493c1dd7be8b4"
            "9b46d1f41b4aeec1121b013783f8f352"
            "6b56d037e05f2598bd0fd2215d6a1e52"
            "95e64f73f63f0aec8b915a985d786598");
}

static void
pbkdf2(int alg, const char *pass, size_t passlen, const char *salt,
    size_t saltlen, uint32_t rounds, size_t outlen, const char *key)
{
        op(CARDMCU_PBKDF2), byte(alg);
        byte((int)(rounds & 255)), byte((int)(rounds >> 8 & 255));
        byte((int)(rounds >> 16 & 255)), byte((int)(rounds >> 24));
        byte((int)outlen), byte((int)saltlen);
        bytes(salt, saltlen), bytes(pass, passlen);
        send();
        CHECK(answer(key));
}

static void
test_pbkdf2(int slow)
{
        /* RFC 6070 */
        pbkdf2(1, "password", 8, "salt", 4, 1, 20,
            "0c60c80f961f0e71f3a9b524af6012062fe037a6");
        pbkdf2(1, "password", 8, "salt", 4, 2, 20,
            "ea6c014dc72d6f8ccd1ed92ace1d41f0d8de8957");
        pbkdf2(1, "password", 8, "salt", 4, 4096, 20,
            "4b007901b765489abead49d926f721d065a429c1");
        if (slow)
                pbkdf2(1, "password", 8, "salt", 4, 16777216, 20,
                    "eefe3d61cd4da4e4e9945b3d6ba2158c2634e984");
        pbkdf2(1, "passwordPASSWORDpassword", 24,
            "saltSALTsaltSALTsaltSALTsaltSALTsalt", 36, 4096, 25,
            "3d2eec4fe41c849b80c8d83662c0e44a8b291a964cf2f07038");
        pbkdf2(1, "pass\0word", 9, "sa\0lt", 5, 4096, 16,
            "56fa6aa75548099dcc37d7f03425e0c3");
        /* RFC 7914, section 11 */
        pbkdf2(2, "passwd", 6, "salt", 4, 1, 64,
            "55ac046e56e3089fec1691c22544b605f94185216dde0465e68b9d57c20dacbc"
            "49ca9cccf179b645991664b39d77ef317c71b845b1e30bd509112041d3a19783");
        pbkdf2(2, "Password", 8, "NaCl", 4, 80000, 64,
            "4ddcd8f60b98be21830cee5ef22701f9641a4418d04c0414aeff08876b34ab56"
            "a1d425a1225833549adb841b51c9b3176a272bdebba1d078478f62b397f33c8d");
        /* SHA-512 has none in an RFC; this one is in wide use. */
        pbkdf2(3, "password", 8, "salt", 4, 1, 64,
            "867f70cf1ade02cff3752599a3a53dc4af34c7a669815ae5d513554e1c8cf252"
            "c02d470a285a0501bad999bfe943c08f050235d7d68b1da55e63f73b60a57fce");
}

static void
aes_set(int slot, const char *key)
{
        size_t at;

        op(CARDMCU_AES_KEY), byte(slot), byte(0);
        at = reqlen - 1;
        req[at] = (uint8_t)hex(key);
        CHECK(send() == 0 && resplen == 2);
}

/* Both ways, and what comes back as the next IV. */
static void
aes_do(int slot, int enc, int dec, const char *iv, const char *plain,
    const char *cipher, const char *next)
{
        char want[200];

        snprintf(want, sizeof want, "%s%s", next, cipher);
        op(CARDMCU_AES), byte(slot), byte(enc), hex(iv), hex(plain);
        send();
        CHECK(answer(want));
        snprintf(want, sizeof want, "%s%s", next, plain);
        op(CARDMCU_AES), byte(slot), byte(dec), hex(iv), hex(cipher);
        send();
        CHECK(answer(want));
}

#define P4 "6bc1bee22e409f96e93d7e117393172aae2d8a571e03ac9c9eb76fac45af8e51" \
           "30c81c46a35ce411e5fbc1191a0a52eff69f2445df4f9b17ad2b417be66c3710"
#define IV "000102030405060708090a0b0c0d0e0f"
#define CT "f0f1f2f3f4f5f6f7f8f9fafbfcfdfeff"
#define CTN "f0f1f2f3f4f5f6f7f8f9fafbfcfdff03"

static void
test_aes(void)
{
        static const char *k[3] = { "2b7e151628aed2a6abf7158809cf4f3c",
                "8e73b0f7da0e6452c810f32b809079e562f8ead2522c6b7b",
                ("603deb1015ca71be2b73aef0857d7781"
                "1f352c073b6108d72d9810a30914dff4") };
        static const char *ecb[3] = {           /* SP 800-38A, F.1 */
                "3ad77bb40d7a3660a89ecaf32466ef97f5d3d58503b9699de785895a96fdbaaf"
                "43b1cd7f598ece23881b00e3ed0306887b0c785e27e8ad3f8223207104725dd4",
                "bd334f1d6e45f25ff712a214571fa5cc974104846d0ad3ad7734ecb3ecee4eef"
                "ef7afd2270e2e60adce0ba2face6444e9a4b41ba738d6c72fb16691603c18e0e",
                "f3eed1bdb5d2a03c064b5a7e3db181f8591ccb10d410ed26dc5ba74a31362870"
                "b6ed21b99ca6f4f9f153e7b1beafed1d23304b7a39f9f3ff067d8d8f9e24ecc7" };
        static const char *cbc[3] = {           /* F.2 */
                "7649abac8119b246cee98e9b12e9197d5086cb9b507219ee95db113a917678b2"
                "73bed6b8e3c1743b7116e69e222295163ff1caa1681fac09120eca307586e1a7",
                "4f021db243bc633d7178183a9fa071e8b4d9ada9ad7dedf4e5e738763f69145a"
                "571b242012fb7ae07fa9baac3df102e008b0e27988598881d920a9e64f5615cd",
                "f58c4c04d6e5f1ba779eabfb5f7bfbd69cfc4e967edb808d679f777bc6702c7d"
                "39f23369a9d9bacfa530e26304231461b2eb05e2c39be9fcda6c19078c6a9d1b" };
        static const char *ctr[3] = {           /* F.5 */
                "874d6191b620e3261bef6864990db6ce9806f66b7970fdff8617187bb9fffdff"
                "5ae4df3edbd5d35e5b4f09020db03eab1e031dda2fbe03d1792170a0f3009cee",
                "1abc932417521ca24f2b0459fe7e6e0b090339ec0aa6faefd5ccc2c6f4ce8e94"
                "1e36b26bd1ebc670d1bd1d665620abf74f78a7f6d29809585a97daec58c6b050",
                "601ec313775789a5b7a7f504bbf3d228f443e3ca4d62b59aca84e990cacaf5c5"
                "2b0930daa23de94ce87017ba2d84988ddfc9c58db67aada613c2dd08457941a6" };
        uint8_t data[500], want[516], iv[16];
        size_t i, n, at;
        int j, mode;

        /* FIPS 197, appendices B and C */
        aes_set(0, k[0]);
        aes_do(0, 0, 1, IV, "3243f6a8885a308d313198a2e0370734",
            "3925841d02dc09fbdc118597196a0b32", IV);
        aes_set(0, IV);
        aes_set(1, IV "1011121314151617");
        aes_set(2, IV "101112131415161718191a1b1c1d1e1f");
        aes_do(0, 0, 1, IV, "00112233445566778899aabbccddeeff",
            "69c4e0d86a7b0430d8cdb78070b4c55a", IV);
        aes_do(1, 0, 1, IV, "00112233445566778899aabbccddeeff",
            "dda97ca4864cdfe06eaf70a0ec0d7191", IV);
        aes_do(2, 0, 1, IV, "00112233445566778899aabbccddeeff",
            "8ea2b7ca516745bfeafc49904b496089", IV);

        for (j = 0; j < 3; j++) {
                aes_set(j + 1, k[j]);
                aes_do(j + 1, 0, 1, IV, P4, ecb[j], IV);
                aes_do(j + 1, 2, 3, IV, P4, cbc[j], cbc[j] + 96);
                aes_do(j + 1, 4, 4, CT, P4, ctr[j], CTN);
        }
        /* The count carries through all 16 bytes, and a part block uses one. */
        op(CARDMCU_AES), byte(1), byte(4);
        hex("ffffffffffffffffffffffffffffffff"), bytes("x", 1);
        CHECK(send() == 0 && resplen == 19 && resp[2] == 0 && resp[17] == 0);

        /* In pieces, carrying on with the IV that came back. */
        for (i = 0; i < sizeof data; i++)
                data[i] = (uint8_t)rnd();
        for (mode = 0; mode <= 4; mode++) {
                n = mode == 4 ? 500 : 496;
                op(CARDMCU_AES), byte(3), byte(mode), hex(CT), bytes(data, n);
                CHECK(send() == 0 && resplen == n + 18);
                memcpy(want, resp + 2, n + 16);
                for (j = 0; j < 50; j++) {
                        unhex(iv, CT);
                        for (at = 0; at < n; at += i) {
                                i = 16 * (rnd() % 8);
                                if (i > n - at || rnd() % 20 == 0)
                                        i = n - at;
                                op(CARDMCU_AES), byte(3), byte(mode);
                                bytes(iv, 16), bytes(data + at, i);
                                CHECK(send() == 0 && resplen == i + 18);
                                CHECK(!memcmp(resp + 18, want + 16 + at, i));
                                memcpy(iv, resp + 2, 16);
                        }
                        CHECK(!memcmp(iv, want, 16));
                }
        }
}

static void
x25519_is(const char *k, const char *u, const char *want)
{
        op(CARDMCU_X25519), hex(k), hex(u);
        send();
        CHECK(answer(want));
}

static void
test_x25519(int slow)
{
        uint8_t k[32], u[32];
        int i;

        /* RFC 7748, 5.2 and 6.1 */
        x25519_is("a546e36bf0527c9d3b16154b82465edd62144c0ac1fc5a18506a2244ba449ac4",
            "e6db6867583030db3594c1a424b15f7c726624ec26b3353b10a903a6d0ab1c4c",
            "c3da55379de9c6908e94ea4df28d084f32eccf03491c71f754b4075577a28552");
        x25519_is("4b66e9d4d1b4673c5ad22691957d6af5c11b6421e0ea01d42ca4169e7918ba0d",
            "e5210f12786811d3f4b7959d0538ae2c31dbe7106fc03c3efc4cd549c715a493",
            "95cbde9476e8907d7aade45cb4b873f88b595a68799fa152e6f8f7647aac7957");
#define NINE "0900000000000000000000000000000000000000000000000000000000000000"
#define ASK "77076d0a7318a57d3c16c17251b26645df4c2f87ebc0992ab177fba51db92c2a"
#define APK "8520f0098930a754748b7ddcb43ef75a0dbf3a0d26381af4eba4a98eaa9b4e6a"
#define BSK "5dab087e624a8a4b79e17f8b83800ee66f3bb1292618b6fd1c2f8b27ff88e0eb"
#define BPK "de9edb7d7b7dc1b4d35b61c2ece435373f8343c85b78674dadfc7e146f882b4f"
#define SHARED "4a5d9d5ba4ce2de1728e3bf480350f25e07e21c947d19e3376f09b3c1e161742"
        x25519_is(ASK, NINE, APK);
        x25519_is(BSK, NINE, BPK);
        x25519_is(ASK, BPK, SHARED);
        x25519_is(BSK, APK, SHARED);
        unhex(k, NINE);
        unhex(u, NINE);
        for (i = 1; i <= (slow ? 1000000 : 1000); i++) {
                op(CARDMCU_X25519), bytes(k, 32), bytes(u, 32);
                send();
                memcpy(u, k, 32);
                memcpy(k, resp + 2, 32);
                if (i == 1)
                        CHECK(answer("422c8e7a6227d7bca1350b3e2bb7279f"
                            "7897b87bb6854b783c60e80311ae3079"));
                if (i == 1000)
                        CHECK(answer("684cf59ba83309552800ef566f2f4d3c"
                            "1c3887c49360e3875f2eb94d99532c51"));
                if (i == 1000000)
                        CHECK(answer("7c3911e0ab2586fd864497297e575e6f"
                            "3bc601c0883c30df5f4dd2d24f665424"));
        }
        /* Points that are 0 or more than p, and one of small order. */
        op(CARDMCU_X25519), hex(ASK);
        for (i = 0; i < 32; i++)
                byte(0);
        CHECK(send() == CARDMCU_EFAIL);
        op(CARDMCU_X25519), hex(ASK);
        hex("f6" "ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff");
        CHECK(send() == 0 && answer(APK));      /* p + 9, with the top bit set */
}

static void
test_misc(void)
{
        static const uint8_t ops[] = { 0, 1, 2, 0x10, 0x11, 0x12, 0x13, 0x20,
                0x30, 0x31, 0x40, 0x50, 3, 0x14, 0x21, 0x32, 0x41, 0x51, 0x7f };
        uint8_t small[40], all[256];
        uint32_t i;
        size_t n;
        int j, st;

        for (i = 0; i < 256; i++)
                all[i] = (uint8_t)i;
        op(CARDMCU_PING), bytes(all, 256);
        CHECK(send() == 0 && resplen == 258 && !memcmp(resp + 2, all, 256));
        op(CARDMCU_PING);
        CHECK(send() == 0 && resplen == 2);
        reqlen = CARDMCU_MAXPAYLOAD;
        CHECK(send() == 0 && resplen == CARDMCU_MAXPAYLOAD);
        op(CARDMCU_INFO);
        CHECK(send() == 0 && resp[2] == 2 && resplen == 2 + 1 + 4 &&
            !memcmp(resp + 3, "test", 4));

        op(CARDMCU_RANDOM), byte(0xfe), byte(7);                /* 2046 */
        CHECK(send() == 0 && resplen == CARDMCU_MAXPAYLOAD);
        CHECK((uint8_t)(resp[2] + 1) == resp[3] &&
            (uint8_t)(resp[2046] + 1) == resp[2047]);
        op(CARDMCU_RANDOM), byte(0xff), byte(7);
        CHECK(send() == CARDMCU_EARGS);
        op(CARDMCU_RANDOM), byte(0), byte(0);
        CHECK(send() == 0 && resplen == 2);
        op(CARDMCU_RANDOM), byte(8), byte(0);
        mcu.random = broken_random;
        CHECK(send() == CARDMCU_EFAIL);
        mcu.random = NULL;
        CHECK(send() == CARDMCU_EFAIL);
        mcu.random = counter_random;

        /* Every op cut short, and the statuses the plan names. */
#define BAD(code, status, args) do { op(code); hex(args); \
        CHECK(send() == (status)); } while (0)
        req[0] = 7;
        CHECK(ask(req, 1) == CARDMCU_EARGS);
        CHECK(cardmcu_request(&mcu, req, 0, resp, sizeof resp) == 0);
        CHECK(cardmcu_request(&mcu, req, 2, resp, 1) == 0);
        BAD(0x77, CARDMCU_EOP, "");
        BAD(0x03, CARDMCU_EOP, "00");
        BAD(CARDMCU_INFO, CARDMCU_EARGS, "00");
        BAD(CARDMCU_RANDOM, CARDMCU_EARGS, "");
        BAD(CARDMCU_RANDOM, CARDMCU_EARGS, "01");
        BAD(CARDMCU_RANDOM, CARDMCU_EARGS, "010000");
        BAD(CARDMCU_HASH_START, CARDMCU_EARGS, "");
        BAD(CARDMCU_HASH_START, CARDMCU_EARGS, "00");
        BAD(CARDMCU_HASH_START, CARDMCU_EARGS, "0000");
        BAD(CARDMCU_HASH_START, CARDMCU_EARGS, "0004");
        BAD(CARDMCU_HASH_START, CARDMCU_EARGS, "000100");
        BAD(CARDMCU_HASH_START, CARDMCU_ESLOT, "0401");
        BAD(CARDMCU_HASH_START, CARDMCU_ESLOT, "ff01");
        BAD(CARDMCU_HASH_DATA, CARDMCU_EARGS, "");
        BAD(CARDMCU_HASH_DATA, CARDMCU_ESLOT, "0061");
        BAD(CARDMCU_HASH_DATA, CARDMCU_ESLOT, "0461");
        BAD(CARDMCU_HASH_END, CARDMCU_EARGS, "");
        BAD(CARDMCU_HASH_END, CARDMCU_EARGS, "0000");
        BAD(CARDMCU_HASH_END, CARDMCU_ESLOT, "00");
        BAD(CARDMCU_HASH_END, CARDMCU_ESLOT, "ff");
        BAD(CARDMCU_HASH, CARDMCU_EARGS, "");
        BAD(CARDMCU_HASH, CARDMCU_EARGS, "00");
        BAD(CARDMCU_HASH, CARDMCU_EARGS, "04616263");
        BAD(CARDMCU_HMAC, CARDMCU_EARGS, "");
        BAD(CARDMCU_HMAC, CARDMCU_EARGS, "01");
        BAD(CARDMCU_HMAC, CARDMCU_EARGS, "0000");
        BAD(CARDMCU_HMAC, CARDMCU_EARGS, "010261");
        BAD(CARDMCU_HMAC, CARDMCU_EARGS, "01ff6161");
        BAD(CARDMCU_AES_KEY, CARDMCU_EARGS, "");
        BAD(CARDMCU_AES_KEY, CARDMCU_EARGS, "00");
        BAD(CARDMCU_AES_KEY, CARDMCU_EARGS, "0000");
        BAD(CARDMCU_AES_KEY, CARDMCU_EARGS, "0010" "00");
        BAD(CARDMCU_AES_KEY, CARDMCU_EARGS, "0010" IV "00");
        BAD(CARDMCU_AES_KEY, CARDMCU_EARGS, "0011" IV "00");
        BAD(CARDMCU_AES_KEY, CARDMCU_ESLOT, "0410" IV);
        BAD(CARDMCU_AES_KEY, CARDMCU_OK, "0010" IV);
        BAD(CARDMCU_AES_KEY, CARDMCU_EARGS, "0001" "00");
        BAD(CARDMCU_AES, CARDMCU_EARGS, "");
        BAD(CARDMCU_AES, CARDMCU_EARGS, "0000");
        BAD(CARDMCU_AES, CARDMCU_EARGS, "0000" "0001020304050607");
        BAD(CARDMCU_AES, CARDMCU_OK, "0000" IV);
        BAD(CARDMCU_AES, CARDMCU_EARGS, "0000" IV "00");
        BAD(CARDMCU_AES, CARDMCU_EARGS, "0003" IV IV "00");
        BAD(CARDMCU_AES, CARDMCU_EARGS, "0005" IV IV);
        BAD(CARDMCU_AES, CARDMCU_EARGS, "00ff" IV IV);
        BAD(CARDMCU_AES, CARDMCU_ESLOT, "0400" IV IV);
        memset(&mcu.key[3], 0, sizeof mcu.key[3]);
        BAD(CARDMCU_AES, CARDMCU_ESLOT, "0300" IV IV);
        BAD(CARDMCU_PBKDF2, CARDMCU_EARGS, "");
        BAD(CARDMCU_PBKDF2, CARDMCU_EARGS, "010100000014");
        BAD(CARDMCU_PBKDF2, CARDMCU_OK, "01010000001400");
        BAD(CARDMCU_PBKDF2, CARDMCU_EARGS, "01000000001400");    /* 0 rounds */
        BAD(CARDMCU_PBKDF2, CARDMCU_EARGS, "01010000000000");    /* 0 bytes */
        BAD(CARDMCU_PBKDF2, CARDMCU_EARGS, "01010000001401");    /* no salt */
        BAD(CARDMCU_PBKDF2, CARDMCU_EARGS, "04010000001400");
        mcu.max_rounds = 4;
        BAD(CARDMCU_PBKDF2, CARDMCU_OK, "01040000001400");
        BAD(CARDMCU_PBKDF2, CARDMCU_EFAIL, "01040000001500");
        BAD(CARDMCU_PBKDF2, CARDMCU_OK, "01020000002800");
        BAD(CARDMCU_PBKDF2, CARDMCU_EFAIL, "01ffffffff0100");
        BAD(CARDMCU_PBKDF2, CARDMCU_OK, "03010000000100");
        BAD(CARDMCU_PBKDF2, CARDMCU_EFAIL, "03020000000100");
        BAD(CARDMCU_X25519, CARDMCU_EARGS, "");
        BAD(CARDMCU_X25519, CARDMCU_EARGS, IV IV IV "00");
        BAD(CARDMCU_X25519, CARDMCU_EARGS, IV IV IV IV "00");

        /* The longest AES request that is a whole frame. */
        op(CARDMCU_AES), byte(0), byte(4);
        reqlen = CARDMCU_MAXPAYLOAD;
        CHECK(send() == 0 && resplen == CARDMCU_MAXPAYLOAD - 2);

        /* Random requests, and random room for the answer. */
        for (i = 0; i < 300000; i++) {
                op(ops[rnd() % sizeof ops]);
                n = rnd() % 100;
                while (n-- > 0)
                        byte(rnd() % 3 ? (int)(rnd() % 34) : (int)(rnd() & 255));
                send();
                if (i % 2) {
                        uint8_t *out;

                        n = rnd() % sizeof small;
                        out = (uint8_t *)malloc(n ? n : 1);
                        n = cardmcu_request(&mcu, req, reqlen, out, n);
                        CHECK(n <= sizeof small);
                        free(out);
                }
        }
        /* And nothing but the first two bytes right, at full length. */
        for (j = 0; j < 2000; j++) {
                op(ops[rnd() % sizeof ops]);
                while (reqlen < CARDMCU_MAXPAYLOAD)
                        byte((int)(rnd() & 255));
                st = send();
                CHECK(st >= 0 && st <= 4);
        }
        mcu.max_rounds = 0;
}

/* Feed bytes; keep the last frame and count what came out. */
static struct cardlink_rx rx;
static uint8_t got[CARDLINK_MAXPAYLOAD];
static size_t gotlen;
static int frames, events, wrong;
static const uint8_t *right;
static size_t rightlen;

static void
take(int k)
{
        for (; k; k = cardlink_rx_next(&rx)) {
                if (k == CARDLINK_GOT_EVENT) {
                        events++;
                        continue;
                }
                frames++;
                gotlen = rx.len;
                memcpy(got, rx.data, rx.len);
                if (gotlen != rightlen || memcmp(got, right, gotlen))
                        wrong++;
        }
}

static void
feed(const uint8_t *p, size_t n)
{
        while (n-- > 0)
                take(cardlink_rx_byte(&rx, *p++));
}

static void
test_link(void)
{
        uint8_t pay[CARDLINK_MAXPAYLOAD], f[CARDLINK_MAXFRAME], bad[64];
        uint8_t ev[CARDLINK_EVENT], data[7] = { 1, 2, 3, 4, 5, 6, 7 };
        size_t n, len, i, at;
        int b, total;

        CHECK(cardlink_crc(0xffff, (const uint8_t *)"123456789", 9) == 0x29b1);
        for (i = 0; i < sizeof pay; i++)
                pay[i] = (uint8_t)rnd();
        CHECK(cardlink_frame(f, sizeof f, pay, 0) == 0);
        CHECK(cardlink_frame(f, sizeof f, pay, 2049) == 0);
        CHECK(cardlink_frame(f, 14, pay, 10) == 0);

        right = pay;
        cardlink_rx_init(&rx, 0);
        for (len = 1; len <= sizeof pay; len += len < 300 ? 1 : 97) {
                rightlen = len;
                frames = wrong = 0;
                n = cardlink_frame(f, sizeof f, pay, len);
                CHECK(n == len + 5);
                feed(f, n);
                feed(f, n);
                CHECK(frames == 2 && wrong == 0);
        }
        rightlen = 2048;
        frames = wrong = 0;
        n = cardlink_frame(f, sizeof f, pay, 2048);
        feed(f, n);
        CHECK(frames == 1 && wrong == 0);

        /* Every byte of a frame changed to every other value. */
        rightlen = 30;
        n = cardlink_frame(f, sizeof f, pay, 30);
        total = 0;
        for (at = 0; at < n; at++)
                for (b = 1; b < 256; b++) {
                        memcpy(bad, f, n);
                        bad[at] ^= (uint8_t)b;
                        frames = wrong = 0;
                        feed(bad, n);
                        CHECK(frames == 0);             /* never taken */
                        feed(f, n);                     /* and the next is */
                        take(cardlink_rx_idle(&rx));
                        CHECK(frames == 1 && wrong == 0 && rx.n == 0);
                        total++;
                }
        printf("framing: %d corruptions, none taken, the next frame always is\n",
            total);
        /* A byte lost, and a byte too many, at every place. */
        for (at = 0; at < n; at++) {
                frames = wrong = 0;
                feed(f, at), feed(f + at + 1, n - at - 1);
                take(cardlink_rx_idle(&rx));
                CHECK(frames == 0);
                feed(f, at), feed(pay + 40, 1), feed(f + at, n - at);
                take(cardlink_rx_idle(&rx));
                CHECK(frames == (at == 0) && wrong == 0);
                frames = 0;
                feed(f, n);
                CHECK(frames == 1 && wrong == 0);
        }
        /* The head of a long frame that never comes, then a real one. */
        frames = wrong = 0;
        feed((const uint8_t *)"\xa5\x00\x08", 3);
        feed(f, n);
        CHECK(frames == 0);
        take(cardlink_rx_idle(&rx));
        CHECK(frames == 1 && wrong == 0);
        /* Noise of every kind in between. */
        frames = wrong = 0;
        for (i = 0; i < 20000; i++) {
                for (at = rnd() % 40; at > 0; at--) {
                        uint8_t x = rnd() % 4 ? (uint8_t)rnd() : 0xa5;

                        feed(&x, 1);
                }
                take(cardlink_rx_idle(&rx));
                feed(f, n);
        }
        CHECK(frames - wrong == 20000 && wrong <= 2);

        /* Events between frames, and every corruption of one. */
        cardlink_rx_init(&rx, 1);
        frames = wrong = events = 0;
        CHECK(cardlink_event(ev, 1, data) == 10);
        feed(ev, 10), feed(f, n), feed(ev, 10);
        CHECK(events == 2 && frames == 1 && wrong == 0);
        for (at = 0; at < 10; at++)
                for (b = 1; b < 256; b++) {
                        memcpy(bad, ev, 10);
                        bad[at] ^= (uint8_t)b;
                        take(cardlink_rx_idle(&rx));
                        events = 0;
                        feed(bad, 10);
                        CHECK(events == 0);
                }
        take(cardlink_rx_idle(&rx));
        cardlink_rx_init(&rx, 0);               /* the far end wants none */
        events = frames = 0;
        feed(ev, 10), feed(f, n);
        CHECK(events == 0 && frames == 1);
}

static double
now(void)
{
        struct timespec t;

        clock_gettime(CLOCK_MONOTONIC, &t);
        return (double)t.tv_sec + (double)t.tv_nsec / 1e9;
}

/* Through cardmcu_request(), with the biggest requests there are. */
static void
speed(void)
{
        static const struct { const char *name; uint8_t a, b; int op; } v[] = {
                { "SHA-1", 1, 0, 0x13 }, { "SHA-256", 2, 0, 0x13 },
                { "SHA-512", 3, 0, 0x13 }, { "AES-128-CTR", 0, 4, 0x31 },
                { "AES-256-CTR", 1, 4, 0x31 }, { "AES-128-CBC enc", 0, 2, 0x31 },
                { "AES-128-CBC dec", 0, 3, 0x31 },
        };
        size_t i, n, data;
        double t;

        aes_set(0, IV);
        aes_set(1, IV IV);
        for (i = 0; i < sizeof v / sizeof v[0]; i++) {
                memset(req, 0x55, sizeof req);
                req[1] = (uint8_t)v[i].op, req[2] = v[i].a, req[3] = v[i].b;
                data = v[i].op == 0x13 ? 2045 : v[i].b == 4 ? 2028 : 2016;
                reqlen = data + (v[i].op == 0x13 ? 3 : 20);
                t = now();
                for (n = 0; n % 100 || now() - t < 0.5; n++)
                        cardmcu_request(&mcu, req, reqlen, resp, sizeof resp);
                printf("%-16s %7.1f MB/s\n", v[i].name,
                    (double)(n * data) / (now() - t) / 1e6);
        }
        op(CARDMCU_X25519), hex(ASK), hex(BPK);
        t = now();
        for (n = 0; n % 100 || now() - t < 1; n++)
                cardmcu_request(&mcu, req, reqlen, resp, sizeof resp);
        printf("%-16s %7.0f /s\n", "X25519", (double)n / (now() - t));
        for (i = 1; i <= 3; i++) {
                op(CARDMCU_PBKDF2), byte((int)i), hex("a0860100 14 04 73616c74 70617373");
                t = now();
                cardmcu_request(&mcu, req, reqlen, resp, sizeof resp);
                printf("PBKDF2 alg %d     %7.0f rounds/s\n", (int)i,
                    1e5 / (now() - t));
        }
}

/* A frame of 1,800 bytes, $C3 and $A5 among them, through what takes the card's asking
 * for sound out: all of it has to come out, and does again after a loss and a silence. */
static void
test_sift(void)
{
        static struct cardlink_sift sift;
        static uint8_t p[1800], f[CARDLINK_MAXFRAME];
        uint32_t ms = 5, bad = 0, asks = 0;
        size_t len, i, lost, at;
        int k;

        for (k = 0; k < 500; k++) {
                for (i = 0; i < sizeof p; i++)
                        p[i] = (uint8_t)(rand() % 8 ? rand() : rand() % 2 ? 0xc3 : 0xa5);
                len = cardlink_frame(f, sizeof f, p, sizeof p);
                lost = 1 + (size_t)rand() % 160;
                at = (size_t)rand() % (len - lost);
                for (i = 0; i < len; i++)
                        if (i < at || i >= at + lost)
                                cardlink_sift(&sift, f[i], ms + (uint32_t)(i / 200));
                ms += 9 + 2 + CARDLINK_GAP;             /* it takes 9 ms, and then nothing comes */
                asks += !cardlink_sift(&sift, CARDLINK_SOUND, ms);
                for (i = 0; i < len; i++)
                        bad += !cardlink_sift(&sift, f[i], ms + (uint32_t)(i / 200));
                ms += 9;
                asks += !cardlink_sift(&sift, CARDLINK_SOUND, ms);
                ms += CARDLINK_GAP;
        }
        CHECK(bad == 0);
        CHECK(asks == 1000);
}

int
main(int argc, char **argv)
{
        static uint8_t next;
        int slow = argc > 1 && strcmp(argv[1], "slow") == 0;

        cardmcu_init(&mcu, "test", counter_random, &next, 0);
        if (argc > 1 && strcmp(argv[1], "speed") == 0) {
                speed();
                return 0;
        }
        if (argc > 2 && strcmp(argv[1], "record") == 0 &&
            (tape = fopen(argv[2], "w")) == NULL)
                return 2;
        test_hashes();
        test_hmac();
        test_pbkdf2(slow);
        test_aes();
        test_x25519(slow);
        test_misc();
        test_link();
        test_sift();
        if (tape != NULL)
                fclose(tape);
        printf("%d checks, %d failed\n", checks, failures);
        return failures != 0;
}
