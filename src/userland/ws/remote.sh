#!/bin/sh
# the dock's Secure Shell
echo -n 'user@host: '
read h
case "$h" in '') exit;; esac
ssh $h
echo -n '[done: press Return] '
read h
