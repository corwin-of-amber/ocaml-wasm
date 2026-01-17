#!/bin/bash -e
export COPYFILE_DISABLE=1

#
# Make zip and tar archives of stdlib + otherlibs.
# (All path prefixes are stripped.)
# 
BYTE="ocaml ocamlc stdlib/*.cm[ai] stdlib/*.cmo otherlibs/str/*.cm[ai] otherlibs/unix/*.cm[ai] otherlibs/systhreads/*.cm[ai]"

rm -f base.zip
echo '💾  base.zip'
zip -qj base.zip $BYTE

# sry this is bsdtar-specific
rm -f base.tar
echo '💾  base.tar'
bsdtar cf base.tar -s '#.*/##g' $BYTE

#
# Create NPM packages
#
VER=`node -p 'require("./package.json").version'`

rm -rf package 
mkdir -p package/bin
cp runtime/ocamlrun.wasm otherlibs/*/*.wasm package/bin/
cp package.json README.md package/
touch package/index.js
npm pack ./package


VER=`node -p 'require("./package.base.json").version'`
FN=ocaml-wasm-$VER--base.tgz

rm -rf package
mkdir -p package
cp package.base.json package/package.json
cp README.md base.zip package/
touch package/index.js
mv `npm pack ./package` $FN
echo $FN

# cleanup
rm -rf package
