#!/bin/bash -e
export COPYFILE_DISABLE=1

BYTE="ocaml ocamlc stdlib/*.cm[ai] stdlib/*.cmo otherlibs/str/*.cm[ai] otherlibs/unix/*.cm[ai] otherlibs/systhreads/*.cm[ai]"

rm -f base.zip
zip -j base.zip $BYTE

# sry this is bsdtar-specific
rm -f base.tar
bsdtar cf base.tar -s '#.*/##g' $BYTE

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
