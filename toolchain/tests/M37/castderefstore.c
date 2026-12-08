/* A store through a member of `*(struct T **)E', and through a member pun on
 * a computed pointer that is not a structure pointer.
 *
 * K&R A.7.5: a cast "causes conversion of the value of the expression to the
 * named type", so `(struct node **)p' is a `struct node **' and, by A.7.4.3,
 * "If the type of the expression is ``pointer to T,'' the type of the result
 * is T": `*(struct node **)p' is a `struct node *', whose member A.7.3.3
 * finds ("the identifier must name a member of the structure").  The cast
 * kept its structure only at one pointer level, so the member was taken as
 * a pun on an unknown pointer and followed once more: the store landed 10
 * bytes into whatever the node's first pointer pointed at.  The read was
 * right.  A pun through `(p + 2)->m' had the same extra step.
 *
 * An NFS client's `(*(struct nfsnode **)vp->v_data)->n_flag = 0' cleared a
 * word of its hash table this way.
 * Seven checks at 6. */
struct node { struct node *n_chain[2]; int n_pad; short n_flag; };
struct holder { int h_a; char h_data[8]; };

#define TONODE(h) (*(struct node **)((h)->h_data))

struct node head, a;
struct holder hold;
char raw[16];

static int store(struct holder *h) { TONODE(h)->n_flag = 7; return TONODE(h)->n_flag; }

int main(void)
{
    int r = 0;
    char *p;

    a.n_chain[0] = &head;
    head.n_flag = 99;
    TONODE(&hold) = &a;
    if (store(&hold) == 7 && a.n_flag == 7 && head.n_flag == 99) r += 6;
    TONODE(&hold)->n_flag += 3;
    if (a.n_flag == 10 && head.n_flag == 99) r += 6;
    TONODE(&hold)->n_flag++;
    if (a.n_flag == 11 && head.n_flag == 99) r += 6;
    p = (char *)&hold;
    (*(struct node **)(p + 2))->n_pad = 5;
    if (a.n_pad == 5 && head.n_pad == 0) r += 6;
    ((struct node *)raw)->n_flag = 3;
    if (((struct node *)raw)->n_flag == 3) r += 6;
    p = raw;
    (p + 0)->n_pad = 4;
    if (((struct node *)raw)->n_pad == 4 && raw[0] == 0) r += 6;
    if (TONODE(&hold) == &a && a.n_chain[0] == &head) r += 6;
    return r;
}
