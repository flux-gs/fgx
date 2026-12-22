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

#define INT8_MAX	127
#define INT8_MIN	(-128)
#define UINT8_MAX	255
#define INT16_MAX	32767
#define INT16_MIN	(-32767 - 1)
#define UINT16_MAX	65535U
#define INT32_MAX	2147483647L
#define INT32_MIN	(-2147483647L - 1)
#define UINT32_MAX	4294967295UL

#endif /* _STDINT_H */
