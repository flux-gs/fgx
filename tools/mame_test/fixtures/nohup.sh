cd /tmp
nohup sh -c "sleep 4; echo it went on" &
P=$!
sh -c "sleep 4; echo it did not" > plain &
Q=$!
sleep 1
ps l | grep "[s]leep 4"
kill -1 $P $Q
sleep 5
echo NOHUP `cat nohup.out` "`cat plain`."
nice; nice -3 true; echo NICE $?
