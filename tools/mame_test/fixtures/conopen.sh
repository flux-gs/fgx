# test conopen: a line's modes when another program opens it
stty cbreak -echo
echo another program writes >/dev/console
# stty reports the line on its standard output, on its standard error
stty -a 2>/tmp/modes
echo CONOPEN after an open: `tr ' ;' '\012\012' </tmp/modes | grep 'cbreak$'` `tr ' ;' '\012\012' </tmp/modes | grep 'echo$'` >/tmp/conopen
