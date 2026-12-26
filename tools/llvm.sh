# shellcheck shell=bash
# shellcheck disable=SC2034
# cspell:ignore llvmorg
# The LLVM release clang-tidy is taken from, sourced by the scripts here.
# The version is the clangd's that RIPTIDE carries (.github/servers there).
# SHA-256 and size: GitHub's digest and size of the release's file, the same
# digest as in LLVM's own build attestation (the file's name and .jsonl).
LLVM_VERSION=23.1.0
LLVM_TAG=llvmorg-$LLVM_VERSION
# what the tag names, and the attestation's source
LLVM_COMMIT=ea7d852a70e8bdfaf601d6626a760f9771b2c4b4
LLVM_FOLDER=clang+llvm-$LLVM_VERSION-x86_64-pc-windows-msvc
LLVM_ARCHIVE=$LLVM_FOLDER.tar.zst
LLVM_URL=https://github.com/llvm/llvm-project/releases/download/$LLVM_TAG/$LLVM_ARCHIVE
LLVM_SHA256=1aebf024b959b3835c3bd936da2fa58cd002c61ccf47fce1714447b900bd9837
LLVM_SIZE=490116109
# the folder of clang's own headers, lib/clang/MAJOR
LLVM_MAJOR=${LLVM_VERSION%%.*}

PACKAGE=clang-tidy-$LLVM_VERSION
PACKAGE_FILE=$PACKAGE-x86_64-windows.zip
