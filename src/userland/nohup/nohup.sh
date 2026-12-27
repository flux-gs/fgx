#! /bin/sh
# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
#
# FGX-Provenance: 2.11BSD nohup(1)
#   Ported from nohup.sh, 2.11BSD.  Original work: the Regents of the
#   University of California; the 2.11BSD file carries no copyright notice.
#   FGX changes are BSD-2-Clause.
#
# vendor/2.11BSD/usr/usr.bin/nohup.sh below this comment, but for the
# arguments: upstream's $* takes them apart again at their blanks.
#
trap "" 1 15
if test -t 2>&1  ; then
	echo "Sending output to 'nohup.out'"
	exec nice -5 ${1+"$@"} >>nohup.out 2>&1
else
	exec nice -5 ${1+"$@"} 2>&1
fi
