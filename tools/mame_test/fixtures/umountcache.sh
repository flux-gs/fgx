# umountcache.sh -- a disk is checked, through its block device, right after it was unmounted:
# tests/umountcache.json.  One block in fifty that a file system hands out was a link of its free
# list, which is read through the device.  Sixty directories take one of those at least, and
# fsck(8) reads every directory.
mkfs -s 2000 -i 8192 -m 1 /dev/sd1 > /dev/null
mount /dev/sd1 /mnt
for a in 1 2 3 4 5 6
do
	for b in 0 1 2 3 4 5 6 7 8 9
	do
		mkdir /mnt/d$a$b
	done
done
umount /dev/sd1
fsck -f -n /dev/sd1 | tail -12
echo UCDONE
