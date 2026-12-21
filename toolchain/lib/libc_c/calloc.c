/* calloc(3): malloc + zero (kmalloc does not clear).
 *
 * The product is taken in 32 bits.  It was `int n * int size' -- 16 bits, and
 * signed -- so calloc(64000, 1) handed malloc's 32-bit size_t -1536, widened
 * to 0xFFFFFA00, and came back NULL: OpenTyrian's 320x200 picture decode then
 * wrote its image over bank 0.  The arguments stay one word each (unsigned
 * now), which is what every caller already pushes.
 *
 * memset counts in 16 bits, so a block past 64 KB is cleared in 32 KB pieces.
 * Such a block is malloc's dedicated MM block, bank-aligned at offset 0, so no
 * piece straddles a bank; a smaller one never reaches its bank's end. */
char *calloc(unsigned n, unsigned size)
{
    unsigned long total = (unsigned long)n * size;
    unsigned long off, left;
    char *p = malloc(total);

    if (p != 0)
        for (off = 0; off < total; off += 0x8000UL) {
            left = total - off;
            memset(p + off, 0, left > 0x8000UL ? 0x8000U : (unsigned)left);
        }
    return p;
}

/* strdup(3): malloc + copy. */
char *strdup(char *s)
{
    char *p = malloc(strlen(s) + 1);

    if (p != 0)
        strcpy(p, s);
    return p;
}

