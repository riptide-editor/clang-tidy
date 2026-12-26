#!/usr/bin/env bash
# cspell:ignore zstd vcruntime msvcp newermt
# Takes clang-tidy.exe, clang's own headers and the licenses out of the LLVM
# release that llvm.sh names, unchanged, into dist/PACKAGE_FILE. It downloads
# LLVM's whole archive, so CI runs it (package.yml); needs gh with GH_TOKEN,
# zstd, zip and objdump, and LLVM's sources at LLVM_COMMIT in work/source.
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/llvm.sh

mkdir -p work dist
curl -fL --retry 3 --no-progress-meter -o "work/$LLVM_ARCHIVE" "$LLVM_URL"
size=$(stat -c %s "work/$LLVM_ARCHIVE")
[ "$size" = "$LLVM_SIZE" ] || { echo "the archive has $size bytes, not $LLVM_SIZE" >&2; exit 1; }
echo "$LLVM_SHA256  work/$LLVM_ARCHIVE" | sha256sum -c -
# LLVM's attestation: its release workflow, at the release's tag and commit, made this file
gh attestation verify "work/$LLVM_ARCHIVE" --repo llvm/llvm-project \
  --signer-workflow llvm/llvm-project/.github/workflows/release-binaries.yml \
  --source-ref "refs/tags/$LLVM_TAG" --source-digest "$LLVM_COMMIT" --deny-self-hosted-runners
echo "attested by LLVM: $LLVM_TAG, $LLVM_COMMIT"

rm -rf work/llvm "work/$PACKAGE"
mkdir -p work/llvm "work/$PACKAGE/bin" "work/$PACKAGE/licenses"
headers=lib/clang/$LLVM_MAJOR/include
tar -C work/llvm --zstd -xf "work/$LLVM_ARCHIVE" "$LLVM_FOLDER/bin/clang-tidy.exe" "$LLVM_FOLDER/$headers"
rm "work/$LLVM_ARCHIVE"

to=work/$PACKAGE
from=work/llvm/$LLVM_FOLDER
cp -p "$from/bin/clang-tidy.exe" "$to/bin/"
mkdir -p "$to/$(dirname "$headers")"
cp -Rp "$from/$headers" "$to/$headers"

# LLVM's licenses, from its sources, and those of the libraries its Windows
# build links in (llvm/utils/release/build_llvm_release.bat)
[ "$(git -C work/source rev-parse HEAD)" = "$LLVM_COMMIT" ]
cp work/source/LICENSE.TXT "$to/LICENSE.TXT"
for part in llvm clang clang-tools-extra openmp; do
  cp "work/source/$part/LICENSE.TXT" "$to/licenses/$part.txt"
done
cp work/source/clang-tools-extra/clang-tidy/cert/LICENSE.TXT "$to/licenses/clang-tidy-cert.txt"
cp work/source/llvm/lib/Support/COPYRIGHT.regex "$to/licenses/regex.txt"
cp work/source/llvm/lib/Support/BLAKE3/LICENSE "$to/licenses/blake3.txt"
cp licenses/*.txt "$to/licenses/"

exe_sha256=$(sha256sum "$to/bin/clang-tidy.exe" | cut -d ' ' -f 1)
cat > "$to/SOURCE.txt" <<END
clang-tidy $LLVM_VERSION, an unofficial repackaging of a part of LLVM's release
(https://github.com/riptide-editor/clang-tidy). Every file but this one and
those in licenses is as LLVM published it.

From:    $LLVM_URL
SHA-256: $LLVM_SHA256
Source:  https://github.com/llvm/llvm-project/tree/$LLVM_COMMIT

SHA-256 of bin/clang-tidy.exe: $exe_sha256
END

# only Windows' own libraries, so that the program runs from its folder alone
imports=$(objdump -p "$to/bin/clang-tidy.exe" | sed -n 's/^\s*DLL Name: //p' | sort -fu)
[ -n "$imports" ] || { echo "no imports read" >&2; exit 1; }
echo "$imports"
if grep -iE '^(vcruntime|msvcp|concrt|lib)' <<< "$imports"; then
  echo "clang-tidy.exe needs the libraries above" >&2
  exit 1
fi

# in order and with LLVM's times, those of the texts being the commit's
commit_time=$(git -C work/source log -1 --format=%ct)
find "$to" -newermt "@$commit_time" -exec touch -d "@$commit_time" {} +
rm -f "dist/$PACKAGE_FILE"
(cd work && find "$PACKAGE" -type f | LC_ALL=C sort | TZ=UTC zip -q -X -9 "../dist/$PACKAGE_FILE" -@)
unzip -tq "dist/$PACKAGE_FILE"
(cd dist && sha256sum "$PACKAGE_FILE" > SHA256SUMS && cat SHA256SUMS && stat -c '%s bytes' "$PACKAGE_FILE")
