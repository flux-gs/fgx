/* An int against a LONG constant under `*', `/' or `%' is a long operation.
 * K&R A.2.5.1 types the constant -- an L suffix, or a decimal value past int,
 * makes it long -- and A.6.5 converts the other operand: "if one operand is
 * long int, the other is converted to long int".  A long against a long
 * constant uses the whole constant, not its low word.
 * Seven checks at 6. */
int year = 2026;
int big = 30000;
long three = 3L;

int main(void)
{
    int r = 0;

    if (year * 365L == 739490L) r += 6;
    if (year * 100000L == 202600000L) r += 6;
    if (year * 40000 == 81040000L) r += 6;
    if (big / 65537L == 0L) r += 6;
    if (big % 65537L == 30000L) r += 6;
    if (three * 65538L == 196614L && three * 65537L == 196611L) r += 6;
    if (three * 4L == 12L && year * 4 == 8104) r += 6;
    return r;
}
