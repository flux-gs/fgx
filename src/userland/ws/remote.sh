#!/bin/sh
# the dock's Secure Shell
echo 'user@host: \c'
read h
case "$h" in '') exit;; esac
ssh $h
echo '[done: press Return] \c'
read h
