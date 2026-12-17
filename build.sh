#!/bin/csh
#
# Build the DR1-native Intel 8254x (e1000) kernel driver.
#
# Run on an OPENSTEP/Rhapsody machine with the DR1 installation CD mounted.
# NEXT_ROOT may point at the CD root; defaults to /Rhapsody_Dev.
#
#   csh build.sh
#
# Output: Pro1000.config/  (complete installable bundle)
#
set ROOT = `dirname "$0"`
cd "$ROOT"
set ROOT = `pwd`

if ( ! $?NEXT_ROOT ) setenv NEXT_ROOT /Rhapsody_Dev
setenv PATH ${NEXT_ROOT}/lib/i386:${NEXT_ROOT}/bin:${NEXT_ROOT}/usr/bin:/usr/bin:/bin

set HDR = ${NEXT_ROOT}/NextLibrary/Frameworks/System.framework/Versions/B/Headers

# cc looks for /lib/i386/specs with an absolute path; provide it if absent.
if ( ! -e /lib/i386 ) then
    ln -s ${NEXT_ROOT}/lib/i386 /lib/i386
endif

set CFLAGS = "-static -pipe -Wno-format -nostdinc -I. -I.. -I$HDR -I$HDR/bsd -DKERNEL -DMACH_USER_API -DKERNEL_SERVER_INSTANCE=Pro1000_instance -static -g -Wall -O -arch i386"

mkdir -p Pro1000.config/English.lproj build

cd src
${NEXT_ROOT}/bin/cc $CFLAGS -c Pro1000.m -o ../build/p1000.o >& ../build/build.log
${NEXT_ROOT}/bin/cc $CFLAGS -c Pro1000_instance.m -o ../build/p1000inst.o >>& ../build/build.log
cd ..

sh build/kld_dr1.sh -ObjC -o Pro1000.config/Pro1000_reloc \
    build/p1000.o build/p1000inst.o \
    -n Pro1000 -l src/Load_Commands.sect -i Pro1000_instance >>& build/build.log

${NEXT_ROOT}/bin/strip -S Pro1000.config/Pro1000_reloc >>& build/build.log

# Copy the bundle resources (executable stub, config tables, localization).
cp src/resources/Pro1000 Pro1000.config/Pro1000
cp src/resources/Default.table Pro1000.config/Default.table
cp src/resources/Instance0.table Pro1000.config/Instance0.table
cp src/resources/English.lproj/Localizable.strings Pro1000.config/English.lproj/Localizable.strings

echo "Built complete bundle Pro1000.config/"
sum Pro1000.config/Pro1000_reloc
