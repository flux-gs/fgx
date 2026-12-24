/* FGX libc -- stdint.h (C99 7.18): the integer types of exact width, and their
 * limits.  int is 16 bits here, long 32 and long long 64. */
#ifndef _STDINT_H
#define _STDINT_H

typedef signed char		int8_t;
typedef unsigned char		uint8_t;
typedef int			int16_t;
typedef unsigned int		uint16_t;
typedef long			int32_t;
typedef unsigned long		uint32_t;
typedef long long		int64_t;
typedef unsigned long long	uint64_t;

/* A pointer is four bytes (bank:offset), so the integer that holds one is a
 * long.  The greatest width is long long's. */
typedef long			intptr_t;
typedef unsigned long		uintptr_t;
typedef long long		intmax_t;
typedef unsigned long long	uintmax_t;

#define INT8_MAX	127
#define INT8_MIN	(-128)
#define UINT8_MAX	255
#define INT16_MAX	32767
#define INT16_MIN	(-32767 - 1)
#define UINT16_MAX	65535U
#define INT32_MAX	2147483647L
#define INT32_MIN	(-2147483647L - 1)
#define UINT32_MAX	4294967295UL
#define INT64_MAX	9223372036854775807LL
#define INT64_MIN	(-9223372036854775807LL - 1)
#define UINT64_MAX	18446744073709551615ULL

/* These were missing, and an undefined name is 0 in #if: a test such as
 * `UINTPTR_MAX >= UINT64_MAX' read 0 >= 0 and chose 64-bit code paths on
 * this 16-bit machine (OpenTyrian's swar.h). */
#define INTPTR_MIN	INT32_MIN
#define INTPTR_MAX	INT32_MAX
#define UINTPTR_MAX	UINT32_MAX
#define INTMAX_MIN	INT64_MIN
#define INTMAX_MAX	INT64_MAX
#define UINTMAX_MAX	UINT64_MAX
#ifndef SIZE_MAX
#define SIZE_MAX	UINT32_MAX	/* size_t is 32 bits */
#endif

#endif /* _STDINT_H */
