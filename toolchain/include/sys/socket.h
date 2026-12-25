/* FGX libc — sys/socket.h.  BSD socket API (the C mirror of the SYS_SOCKET
 * family; cf. src/userland/lib/socket_h.h).  The kernel reads the sockaddr
 * buffer by byte offset via the caller's DBR, so struct sockaddr is a 16-byte
 * generic address matching sockaddr_in's layout. */
#ifndef _SYS_SOCKET_H
#define _SYS_SOCKET_H
#include <sys/types.h>

#define AF_UNSPEC    0
#define AF_MAX       20
#define AF_UNIX      1
#define AF_INET      2
#define AF_LINK      18     /* link layer interface: 4.3BSD-Reno's, <net/if_dl.h> */
#define PF_UNIX      AF_UNIX
#define PF_INET      AF_INET
#define PF_UNSPEC    AF_UNSPEC

#define SOCK_STREAM  1
#define SOCK_DGRAM   2
#define SOCK_RAW     3

#define SOL_SOCKET   0xFFFF
#define SO_DEBUG     0x0001
#define SO_ACCEPTCONN 0x0002 /* socket has had listen() */
#define SO_REUSEADDR 0x0004
#define SO_KEEPALIVE 0x0008
#define SO_DONTROUTE 0x0010
#define SO_BROADCAST 0x0020
#define SO_USELOOPBACK 0x0040
#define SO_LINGER    0x0080  /* linger on close if data present */
#define SO_OOBINLINE 0x0100

/* Additional options, not kept in so_options. */
#define SO_SNDBUF    0x1001  /* send buffer size */
#define SO_RCVBUF    0x1002  /* receive buffer size */
#define SO_SNDLOWAT  0x1003  /* send low-water mark */
#define SO_RCVLOWAT  0x1004  /* receive low-water mark */
#define SO_SNDTIMEO  0x1005  /* send timeout */
#define SO_RCVTIMEO  0x1006  /* receive timeout */
#define SO_ERROR     0x1007  /* get error status and clear */
#define SO_TYPE      0x1008  /* get socket type */
#define SO_DIRECT    0x1080  /* FGX: int, on or off: a connected UDP socket's
                                send(2) and recv(2) go straight to its Uthernet
                                II.  EAGAIN until the peer's Ethernet address
                                is known; EOPNOTSUPP where it cannot be. */

#define MSG_OOB      0x0001
#define MSG_PEEK     0x0002
#define MSG_DONTWAIT 0x0080

#define SHUT_RD      0       /* shutdown how: stop receiving (no-op on FGX) */
#define SHUT_WR      1       /* stop sending: send FIN (half-close)         */
#define SHUT_RDWR    2       /* both: send FIN                              */

struct linger {             /* 2.11BSD sys/socket.h, verbatim */
    int     l_onoff;        /* option on/off */
    int     l_linger;       /* linger time */
};

struct sockaddr {           /* 2.11BSD sys/socket.h, verbatim */
    u_short sa_family;      /* 0: address family */
    char    sa_data[14];    /* 2..15: up to 14 bytes of address */
};

/* sendmsg(2)/recvmsg(2)'s message: 2.11BSD sys/socket.h, verbatim.  An
 * AF_UNIX message's access rights are an array of descriptors. */
struct msghdr {
    caddr_t msg_name;           /* optional address */
    int     msg_namelen;        /* size of address */
    struct  iovec *msg_iov;     /* scatter/gather array */
    int     msg_iovlen;         /* # elements in msg_iov */
    caddr_t msg_accrights;      /* access rights sent/received */
    int     msg_accrightslen;
};

int socket(int domain, int type, int proto);
int bind(int s, struct sockaddr *addr, int addrlen);
int connect(int s, struct sockaddr *addr, int addrlen);
int listen(int s, int backlog);
int accept(int s, struct sockaddr *addr, int *addrlen);
int send(int s, char *buf, int len, int flags);
int recv(int s, char *buf, int len, int flags);
int sendto(int s, char *buf, int len, int flags, struct sockaddr *to, int tolen);
int recvfrom(int s, char *buf, int len, int flags, struct sockaddr *from, int *fromlen);
int setsockopt(int s, int level, int optname, char *optval, int optlen);
int getsockopt(int s, int level, int optname, char *optval, int *optlen);
int shutdown(int s, int how);
int getpeername(int s, struct sockaddr *name, int *namelen);
int getsockname(int s, struct sockaddr *name, int *namelen);
int sendmsg(int s, struct msghdr *msg, int flags);
int recvmsg(int s, struct msghdr *msg, int flags);
#endif
