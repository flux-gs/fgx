#!/bin/sh
# play -- the games on the games' disk: start one, or say which there are.
# play(6), games(5).
#
#	play [ -w ] [ game [ option ... ] ]
#
# fdm(8) runs it with -w, for a button of its panel: whatever went wrong then
# stays on the screen until RETURN, since the panel comes next.
#
# FGX-Provenance: none.  Original FGX code.
PATH=/bin:/usr/bin:/sbin:/usr/fgx/bin
export PATH
LIB=/usr/fgx/lib/games
WAIT=
if [ "$1" = -w ]
then
	WAIT=yes
	shift
fi

if [ $# = 0 ]
then
	for d in $LIB/*
	do
		[ -f $d/start ] || continue
		WAIT=no
		echo "`basename $d`	`sed 1q $d/title`"
	done
	[ "$WAIT" ] && exit 0
	echo 'play: there is no games disk here; see games(5)' >&2
	exit 1
fi

GAME=$1
shift
TITLE=$GAME
SAID=/tmp/play.$$
CODE=1
case "$GAME" in
*/*|.*)
	echo "play: $GAME: not the name of a game" >$SAID
	;;
*)
	if [ ! -f $LIB/$GAME/start ]
	then
		echo "play: there is no game $GAME in $LIB" >$SAID
	else
		cd $LIB/$GAME
		TITLE=`sed 1q title`
		# in a window of the workspace a window says where to start it
		/usr/libexec/needconsole "$TITLE" && exit 1
		case "`stty -f /dev/tty size 2>/dev/null`" in
		*' 160')
			SNESMAX=
			[ -f /etc/games.conf ] && . /etc/games.conf
			export SNESMAX
			echo "Starting $TITLE ..."
			sh ./start ${1+"$@"} 2>$SAID
			CODE=$?
			;;
		*)
			echo "$TITLE is played on the A2FPGA card's screen, and this is not it" >$SAID
			;;
		esac
	fi
	;;
esac

if [ $CODE != 0 ]
then
	echo
	echo "$TITLE has ended with an error:"
	tail -3 $SAID
	if [ "$WAIT" ]
	then
		echo
		echo -n 'Press RETURN. '
		read n
	fi
fi
rm -f $SAID
exit $CODE
