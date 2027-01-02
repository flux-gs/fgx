/* A macro's text is read up to its comments, and "comments ... do not occur
 * within a string or character literals" (K&R A.2.2): a URL keeps its `//' and
 * a string its `/' and `*'.  A quote inside a quote of the other kind, or after
 * a backslash, does not end it, and a comment after the closing one is still a
 * comment.  Host clang agrees.  42. */
int strcmp();
#define URL "http://www.w3.org/1999/xlink"
#define GLOB "src/*.c" /* and a comment */
#define MIX "a/*b*/c" "//" // and a line comment
#define ESC "\"//\\" /* " */
#define DQ '"' // one "
#define SQ '\'' /* ' */
#define SL '/'
#define DIV(a, b) ((a) /* over */ / (b)) // "the quotient"
#define CAT(s) "//" s "/*"

int
main()
{
	if (strcmp(URL, "http:/" "/www.w3.org/1999/xlink")) return 1;
	if (strcmp(GLOB, "src/" "*.c") || sizeof GLOB != 8) return 2;
	if (strcmp(MIX, "a/" "*b*" "/c/" "/")) return 3;
	if (sizeof ESC != 5 || ESC[0] != 34 || ESC[1] != '/' || ESC[3] != 92) return 4;
	if (DQ != 34 || SQ != 39 || SL != 47) return 5;
	if (DIV(84, 2) != 42) return 6;
	if (strcmp(CAT("x"), "/" "/x/" "*")) return 7;
	return DIV(84, 2);
}
