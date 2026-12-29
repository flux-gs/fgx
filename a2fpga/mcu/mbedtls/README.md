# Mbed TLS 3.6.5

From https://github.com/Mbed-TLS/mbedtls/releases, `mbedtls-3.6.5.tar.bz2` (sha256
`4a11f1777bb95bf4ad96721cac945a26e04bf19f57d905f241fe77ebeddf46d8`): the files that a
TLS client needs, as `../core/tls_config.h` has it.  Used under the first of its two
licenses, Apache-2.0.

`SHA256SUMS` has the files as they were released.  Five of them have lines added, each marked
`FGX`: `library/bignum.c`, `bignum_core.c`, `chacha20.c`, `gcm.c` and `poly1305.c` look
at the clock in their loops (`../core/tls_tick.h`), so that a handshake does not keep the
rest of the program waiting.
