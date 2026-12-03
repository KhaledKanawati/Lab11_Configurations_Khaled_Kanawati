#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
echo '$ cat /etc/os-release'
cat /etc/os-release
echo '$ dpkg --path-include=/usr/share/doc/helloworld-khaled-kanawati* -i packages/helloworld_Khaled_Kanawati_1.0.0_amd64.deb'
# Debian slim containers exclude documentation unless it is explicitly included.
dpkg --path-include='/usr/share/doc/helloworld-khaled-kanawati*' -i packages/helloworld_Khaled_Kanawati_1.0.0_amd64.deb
echo '$ dpkg -l helloworld-khaled-kanawati'
dpkg -l helloworld-khaled-kanawati
echo '$ dpkg-query -W -f=${Status} helloworld-khaled-kanawati'
dpkg-query -W -f='${Status}\n' helloworld-khaled-kanawati
echo '$ helloworld_khaled_kanawati'
helloworld_khaled_kanawati
test "$(helloworld_khaled_kanawati)" = 'Hello, World from Khaled_Kanawati!'
echo '$ file /usr/local/bin/helloworld_khaled_kanawati'
file /usr/local/bin/helloworld_khaled_kanawati
echo '$ dpkg -L helloworld-khaled-kanawati'
dpkg -L helloworld-khaled-kanawati
cmp build/linux/helloworld_khaled_kanawati /usr/local/bin/helloworld_khaled_kanawati
test -f /usr/share/doc/helloworld-khaled-kanawati/README.md
test -f /usr/share/doc/helloworld-khaled-kanawati/HELP.txt
test -f /usr/share/doc/helloworld-khaled-kanawati/user_guide.txt
echo 'PASS: installed executable and all three documentation files verified.'
