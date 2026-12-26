# clang-tidy

<!-- cspell:ignore zstd pkgs -->

[clang-tidy](https://clang.llvm.org/extra/clang-tidy/) alone for Windows x64, for [RIPTIDE](https://github.com/riptide-editor/riptide)'s packages. RIPTIDE runs it for Clang's static analyzer, which its language server, clangd, does not run.

**This is an unofficial repackaging of a part of LLVM's release**, not made or endorsed by the LLVM project. LLVM publishes `clang-tidy.exe` for Windows only inside an archive of its whole toolchain, hundreds of megabytes large. A workflow here takes the program out of that archive and publishes it with what it needs. The program is LLVM's, byte for byte: it is neither built, changed nor signed here.

## What a release holds

`clang-tidy-VERSION-x86_64-windows.zip`, in one folder, `clang-tidy-VERSION`:

- `bin/clang-tidy.exe` and `lib/clang/MAJOR/include`, clang's own headers, which the program looks for there; both as they are in LLVM's archive
- `LICENSE.TXT` and `licenses`: LLVM's licenses, from its sources, and those of the libraries that its Windows build links in (zlib, zstd and libxml2)
- `SOURCE.txt`: LLVM's archive, its SHA-256 and the program's

Beside it is `SHA256SUMS`, and GitHub holds a build attestation of both: `gh attestation verify FILE --repo riptide-editor/clang-tidy`.

## Where it comes from

[`tools/llvm.sh`](tools/llvm.sh) pins the LLVM release:

| | |
| --- | --- |
| Version | 23.1.0, the version of the clangd that RIPTIDE carries |
| Archive | [`clang+llvm-23.1.0-x86_64-pc-windows-msvc.tar.zst`](https://github.com/llvm/llvm-project/releases/tag/llvmorg-23.1.0) |
| SHA-256 | `1aebf024b959b3835c3bd936da2fa58cd002c61ccf47fce1714447b900bd9837` |

The hash is the digest GitHub shows for the file on LLVM's release page, and the one that LLVM's own build attestation gives for it (the `.jsonl` file beside the archive there). The workflow checks both: the file against the pinned hash, and the attestation with `gh attestation verify`, which must name LLVM's release workflow, the release's tag and its commit.

## Making a release

The workflow [Package](.github/workflows/package.yml) is started by hand. It downloads the archive on GitHub's runner, checks it, takes the files out ([`tools/cut.sh`](tools/cut.sh)), and runs the result on Windows ([`tools/test.sh`](tools/test.sh)): its version, and the analyzer on a small C file. With `publish`, on `main`, it then makes the release. A published release's files are never replaced.

For another version, change the pins in `tools/llvm.sh` and the table above, see whether the libraries of LLVM's Windows build have changed (`llvm/utils/release/build_llvm_release.bat` there; their licenses are in `licenses`), and add the manifest to [riptide-pkgs](https://github.com/riptide-editor/riptide-pkgs) once the release is out.

## License

The scripts here are under the MIT license, see [`LICENSE`](LICENSE). clang-tidy and the rest of LLVM are under the [Apache License 2.0 with LLVM Exceptions](https://llvm.org/LICENSE.txt).
