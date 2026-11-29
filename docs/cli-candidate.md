# Yuejian CLI candidate

The [checks workflow](https://github.com/cn-nnzy/mtyuejian/actions/workflows/check.yml)
builds native CLI candidates on Linux, macOS and Windows. Open the successful run
for the commit you want and download the artifact named `cli-candidate-OS-ARCH`.
Use the operating system and CPU architecture indicated by the artifact name.
Each GitHub download contains a platform archive and `SHA256SUMS`.

Extract the GitHub download and verify the inner archive from that directory.
On Linux or macOS, run one of these checksum commands:

```sh
sha256sum -c SHA256SUMS
# macOS
shasum -a 256 -c SHA256SUMS
```

On Windows, compare the hash printed by `Get-FileHash` with the one in
`SHA256SUMS` using PowerShell:

```powershell
Get-FileHash .\yuejian-*.zip -Algorithm SHA256
Get-Content .\SHA256SUMS
```

Extract the verified inner archive and enter its directory. It contains the
native executable, a manifest with the source commit and file digests, and
everything needed for the offline example. On Linux or macOS:

```sh
./yuejian help
./yuejian check-bom samples/cargo.cdx.json samples/RUSTSEC-2020-0071.json
./yuejian capture-bom samples/cargo-partial.cdx.json samples/RUSTSEC-2020-0071.json > receipt.json
./yuejian verify-bom receipt.json
./yuejian compare-bom-scope samples/cargo.cdx.json samples/cargo.spdx.json
```

In PowerShell substitute `.\yuejian.exe` for `./yuejian`. The native
redirection example requires PowerShell 7.4 or later. On earlier versions,
use `cmd.exe` redirection to preserve the UTF-8 bytes.
[Microsoft redirection reference](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_redirection#redirecting-output-from-native-commands)

```powershell
cmd.exe /c "yuejian.exe capture-bom samples/cargo-partial.cdx.json samples/RUSTSEC-2020-0071.json > receipt.json"
.\yuejian.exe verify-bom receipt.json
```

The check exits 1 for the known version match. The receipt can be transferred
on its own and recomputed from its saved inputs. Verify exits 3 because the example
preserves an unresolved component. The scope command exits 0 because both supplied
BOMs describe one instance of the same Cargo version. These examples evaluate
the supplied version evidence and package identities.

For trusted handoff, record a receipt's `sha256` through a separate approved
channel and pass it to `verify-bom --expected-sha256 DIGEST receipt.json`.
The archive checksum detects corruption. Choose a candidate from the intended
repository and source commit.

To reproduce packaging from a clean checkout with the native C toolchain, run
`moon update` and then `moon run scripts/cli_candidate.mbtx Linux X64`, using
the actual OS and architecture. Windows packaging requires Python 3. The script
prints the archive path after it re-extracts the archive and runs its native CLI.
