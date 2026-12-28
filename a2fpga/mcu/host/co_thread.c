/*
 * co_thread.c -- co.h with a thread that runs only while the main line waits for it.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 */
#include <pthread.h>
#include <stdlib.h>

#include "co.h"

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t moved = PTHREAD_COND_INITIALIZER;
static pthread_t thread;
static int made, its, dropped;          /* there is one; it is its turn; it is to go */
static void (*begin)(void);

static void
wait_for(int turn)
{
        while (its != turn)
                pthread_cond_wait(&moved, &lock);
}

static void
give(int turn)
{
        its = turn;
        pthread_cond_broadcast(&moved);
}

static void *
run(void *arg)
{
        int go;

        pthread_mutex_lock(&lock);
        wait_for(1);
        go = !dropped;
        pthread_mutex_unlock(&lock);
        if (go)
                begin();
        return arg;
}

void
co_drop(void)
{
        if (!made)
                return;
        pthread_mutex_lock(&lock);
        dropped = 1;
        give(1);
        pthread_mutex_unlock(&lock);
        pthread_join(thread, NULL);
        made = its = dropped = 0;
}

void
co_make(void *stack, size_t size, void (*body)(void))
{
        (void)stack, (void)size;        /* a thread has its own */
        co_drop();
        begin = body;
        if (pthread_create(&thread, NULL, run, NULL) != 0)
                abort();
        made = 1;
}

void
co_go(void)
{
        pthread_mutex_lock(&lock);
        give(1);
        wait_for(0);
        pthread_mutex_unlock(&lock);
}

void
co_back(void)
{
        int go;

        pthread_mutex_lock(&lock);
        give(0);
        wait_for(1);
        go = !dropped;
        pthread_mutex_unlock(&lock);
        if (!go)
                pthread_exit(NULL);
}
