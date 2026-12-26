#!/usr/bin/env bash
# cspell:ignore nostdlibinc
# Runs the packaged clang-tidy, unpacked from dist, as RIPTIDE does: its
# version, and Clang's analyzer on tests/null.c with clang's own headers alone.
# In CI only, on Windows (package.yml).
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/llvm.sh

(cd dist && sha256sum -c SHA256SUMS)
rm -rf work/test
mkdir -p work/test
# Windows has no unzip, but a tar that reads ZIP archives
"$(cygpath -S)/tar.exe" -xf "dist/$PACKAGE_FILE" -C work/test
tidy=work/test/$PACKAGE/bin/clang-tidy.exe
grep -F "$(sha256sum "$tidy" | cut -d ' ' -f 1)" "work/test/$PACKAGE/SOURCE.txt"

version=$("$tidy" --version)
echo "$version"
grep -F "LLVM version $LLVM_VERSION" <<< "$version" > /dev/null

found=$("$tidy" --quiet '--checks=-*,clang-analyzer-*' tests/null.c -- -nostdlibinc)
echo "$found"
grep -F "[clang-analyzer-core.NullDereference]" <<< "$found" > /dev/null
if grep -F "error:" <<< "$found"; then exit 1; fi
