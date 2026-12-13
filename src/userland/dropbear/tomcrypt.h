/* SPDX-License-Identifier: Unlicense
 * FGX-Provenance: libtomcrypt src/headers/tomcrypt*.h (Dropbear 2026.95's copy)
 *
 * tomcrypt.h -- libtomcrypt's interface, cut down to what Dropbear needs of it
 * when crypto(4) does the work.  Names and
 * meanings are libtomcrypt's.
 */
#ifndef FGX_TOMCRYPT_H
#define FGX_TOMCRYPT_H

#include <string.h>
#include "../fcrypt/fcrypt.h"

#define CRYPT_OK		0
#define CRYPT_ERROR		1
#define CRYPT_NOP		2
#define CRYPT_INVALID_ARG	16
#define CRYPT_INVALID_PACKET	7
#define CRYPT_BUFFER_OVERFLOW	6
#define CRYPT_HASH_OVERFLOW	25
#define CRYPT_OVERFLOW		19
#define MAXBLOCKSIZE		128
#define LTC_ENCRYPT		0
#define LTC_DECRYPT		1

#if defined(__FGX__) || defined(__MSP430__)
typedef unsigned long	ulong32;
#else
typedef unsigned int	ulong32;
#endif

#define LTC_BASE64
#define LTC_ARGCHK(x)
#define LTC_ARGCHKVD(x)
#define LTC_UNUSED_PARAM(x)	(void)(x)
#define XMEMCPY			memcpy
#define XMEMSET			memset
#ifndef MIN
#define MIN(x, y)		((x) < (y) ? (x) : (y))
#endif

#define STORE32L(x, y)	do { ulong32 w_ = (x); (y)[0] = (unsigned char)w_; \
	(y)[1] = (unsigned char)(w_ >> 8); (y)[2] = (unsigned char)(w_ >> 16); \
	(y)[3] = (unsigned char)(w_ >> 24); } while (0)
#define STORE32H(x, y)	do { ulong32 w_ = (x); (y)[3] = (unsigned char)w_; \
	(y)[2] = (unsigned char)(w_ >> 8); (y)[1] = (unsigned char)(w_ >> 16); \
	(y)[0] = (unsigned char)(w_ >> 24); } while (0)
#define LOAD32H(x, y)	do { x = (ulong32)(y)[0] << 24 | (ulong32)(y)[1] << 16 | \
	(ulong32)(y)[2] << 8 | (ulong32)(y)[3]; } while (0)
/* Hashes. */
typedef struct fc_hash hash_state;

struct ltc_hash_descriptor {
	const char *name;
	unsigned char ID;
	unsigned long hashsize, blocksize;
	int (*init)(hash_state *md);
	int (*process)(hash_state *md, const unsigned char *in, unsigned long n);
	int (*done)(hash_state *md, unsigned char *out);
};
extern const struct ltc_hash_descriptor sha256_desc;
int sha256_init(hash_state *md);
int sha256_process(hash_state *md, const unsigned char *in, unsigned long n);
int sha256_done(hash_state *md, unsigned char *out);

#define find_cipher(name)	(-1)
#define find_hash(name)		(-1)

struct ltc_cipher_descriptor {
	const char *name;
};

int base64_encode(const unsigned char *in, unsigned long len, char *out,
	unsigned long *outlen);
int base64_decode(const char *in, unsigned long len, unsigned char *out,
	unsigned long *outlen);

#endif
