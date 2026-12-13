/* access(2) and setlogin(2) take a name wherever it is: on the stack, which is in
 * bank 0, and in the program's data.  Exit 42. */
extern char *getlogin();
char *strcpy();

char there[] = "/";
char gone[] = "/no/such/name";

int main()
{
	char name[40];
	int ok;

	ok = 0;
	if (access(there, 0) == 0)
		ok += 10;
	if (access(gone, 0) < 0)
		ok += 2;
	strcpy(name, there);
	if (access(name, 0) == 0)
		ok += 10;
	strcpy(name, gone);
	if (access(name, 0) < 0)
		ok += 2;
	strcpy(name, "probe");
	if (setlogin(name) == 0 && strcmp(getlogin(), "probe") == 0)
		ok += 18;
	return ok;
}
