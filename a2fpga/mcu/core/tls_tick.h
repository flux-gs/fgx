/*
 * tls_tick.h -- in Mbed TLS's loops: is it time to let the main loop go on?
 * SPDX-License-Identifier: MIT
 */
#ifndef TLS_TICK_H
#define TLS_TICK_H
#ifdef __cplusplus
extern "C" {
#endif
void tls_tick(void);
#ifdef __cplusplus
}
#endif
#define TLS_TICK()      tls_tick()
#endif
