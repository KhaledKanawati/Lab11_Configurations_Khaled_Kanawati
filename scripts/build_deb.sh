#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build/linux packages
stage=build/linux/package
mkdir -p "$stage/DEBIAN" "$stage/usr/local/bin"
mkdir -p "$stage/usr/share/doc/helloworld-khaled-kanawati"
echo '$ gcc -Wall -Wextra -Werror -O2 -o build/linux/helloworld_khaled_kanawati src/linux/helloworld.c'
gcc -Wall -Wextra -Werror -O2 -o build/linux/helloworld_khaled_kanawati src/linux/helloworld.c
install -m 755 build/linux/helloworld_khaled_kanawati "$stage/usr/local/bin/helloworld_khaled_kanawati"
install -m 644 README.md docs/HELP.txt docs/user_guide.txt "$stage/usr/share/doc/helloworld-khaled-kanawati/"
install -m 644 packaging/debian/control "$stage/DEBIAN/control"
echo '$ dpkg-deb --root-owner-group --build build/linux/package packages/helloworld_Khaled_Kanawati_1.0.0_amd64.deb'
dpkg-deb --root-owner-group --build "$stage" packages/helloworld_Khaled_Kanawati_1.0.0_amd64.deb
echo '$ dpkg-deb --info packages/helloworld_Khaled_Kanawati_1.0.0_amd64.deb'
dpkg-deb --info packages/helloworld_Khaled_Kanawati_1.0.0_amd64.deb
echo '$ dpkg-deb --contents packages/helloworld_Khaled_Kanawati_1.0.0_amd64.deb'
dpkg-deb --contents packages/helloworld_Khaled_Kanawati_1.0.0_amd64.deb
