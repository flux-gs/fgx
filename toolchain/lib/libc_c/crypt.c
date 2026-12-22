/* ---- crypt(3) -------------------------------------------------------------
 * NOT DES.  A 25-round DES crypt at 2.8 MHz would make login visibly pause and
 * buys close to nothing on a single-user IIgs (2026-07-31).  This is an
 * FNV-1a over salt+key, printed as "$f$<salt>$<8 hex>".
 *
 * The "$f$" TAG is the forward-compatibility seam: a real DES crypt can be
 * added later and coexist, because a 13-character untagged DES hash cannot be
 * confused with a tagged one.  Callers must dispatch on the tag, never assume
 * a length.
 *
 * Being explicit about the threat model: this stops a shoulder-surfer and a
 * casual reader of /etc/passwd.  It is not a defence against an attacker who
 * has the file and wants the password.  Say so in passwd(1) too.
 */
static char _crypt_buf[16];

/* _crypt_salt -- the salt in a stored hash.  A "$f$xy$........" hash carries it
 * after the tag; an untagged (DES-shaped) hash starts with it.  crypt() applies
 * this to its salt, so the stored hash is a salt, as with any crypt(3). */
static char *_crypt_salt(hash)
	char *hash;
{
	if (hash == (char *)0)
		return (hash);
	if (hash[0] == '$' && hash[1] != '\0' && hash[2] == '$')
		return (hash + 3);
	return (hash);
}

static char _crypt_hexd(v)
	int v;
{
	return (char)(v < 10 ? '0' + v : 'a' + (v - 10));
}

char *crypt(key, salt)
	char *key;
	char *salt;
{
	unsigned long h;
	char *p;
	int i, nyb;

	/* FNV-1a, 32-bit.  fcc has real 32-bit longs; the multiply is the
	 * expensive part and runs 2 + strlen(key) times, which is nothing. */
	salt = _crypt_salt(salt);
	h = 2166136261L;
	for (p = salt; p != (char *)0 && *p != '\0' && p < salt + 2; p++) {
		h = h ^ (unsigned long)(unsigned char)*p;
		h = h * 16777619L;
	}
	for (p = key; p != (char *)0 && *p != '\0'; p++) {
		h = h ^ (unsigned long)(unsigned char)*p;
		h = h * 16777619L;
	}

	_crypt_buf[0] = '$';
	_crypt_buf[1] = 'f';
	_crypt_buf[2] = '$';
	_crypt_buf[3] = (salt != (char *)0 && salt[0] != '\0') ? salt[0] : '.';
	_crypt_buf[4] = (salt != (char *)0 && salt[0] != '\0'
	              && salt[1] != '\0') ? salt[1] : '.';
	_crypt_buf[5] = '$';
	for (i = 0; i < 8; i++) {
		nyb = (int)((h >> ((7 - i) * 4)) & 0x0FL);
		_crypt_buf[6 + i] = _crypt_hexd(nyb);
	}
	_crypt_buf[14] = '\0';
	return _crypt_buf;
}
void cfree(void *p)                    { free(p); }

