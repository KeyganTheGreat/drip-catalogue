# suture

Aligns, signs and checks APKs with one small program that starts at once and needs no Java. It aims
to do the work of `zipalign`, `apksigner` and `aapt2` from the Android SDK, and is written in
[Blood](https://github.com/anomalyco/blood).

So far it can align and sign APKs, check their signatures, and compile some kinds of resource files.

```console
$ suture align -f -v -P 16 4 app.apk aligned.apk | tail -2
16837004 META-INF/MANIFEST.MF (OK - compressed)
Verification successful
$ suture verify --print-certs app.apk | head -1
V2 Signer: certificate DN: CN=Unknown, OU=Engineering, O=8bit Solutions LLC, L=Jacksonville, ST=Florida, C=US
```

## Build

Install Blood, then:

```sh
blood build -o suture
```

## Commands

`suture align` takes the options of `zipalign`, except `-z`, and writes the same file byte for byte.
`suture align --help` lists them.

`suture sign` aligns an APK and signs it with the schemes v2 and v3. The same input gives the same file
every time:

```sh
suture sign --key release.pem --cert release.crt --out signed.apk app.apk
```

This is different from `apksigner sign`:

- **RSA keys work only for apps with `minSdkVersion` 24 or higher.** Android before version 7 (API 24)
  needs a v1 signature as well. suture makes one with EC keys, but cannot make one with RSA keys yet.
  It then stops with an error and writes nothing.
- suture adds a v1 signature only if the app needs one. apksigner adds one to every APK.
- Android 7 and later get a signature with the padding PSS from RSA keys. apksigner takes PKCS#1 v1.5,
  and on many Java versions it cannot check PSS.
- Keys come from PKCS#8 files, not from keystores. There is one signer, no key rotation, and no v4
  signature (`.idsig`).
- Only RSA keys with 2048 to 4096 bits and an exponent of 65537 to 33 bits, and EC keys on the curves P-256
  and P-384 work.
- There are no options to choose the schemes or to keep the alignment of the input. Libraries are
  aligned to 16 KB unless the APK asks for something else.
- For apps that need a v1 signature, no file may be larger than 512 MB. As with apksigner, EC keys then
  need Android 4.3 (API 18).

`suture verify` checks signatures of the schemes v1, v2, v3 and v3.1 like `apksigner verify`. It ends
with status 0 if they are right and 1 if they are wrong or missing. Status 3 means that it cannot
tell, because the APK uses one of these:

- RSA keys below 2048 or above 8192 bits, or with an exponent below 65537, as in
  Android's public test keys
- RSA signatures with MD5 or SHA-1, which `apksigner` makes for apps that run on Android before 4.3
- DSA keys, EC keys on the curve P-521, SHA-224, ML-DSA, signatures of the scheme v3.2
- certificates that are not in the usual form (DER)
- v1 signatures with anything that signing programs do not normally write, such as time stamps, lists of
  revoked certificates or unused certificates with odd keys. Nobody signs these parts, so that a
  stranger could change them.
- with v1 only: file names that are not UTF-8, or a manifest that is damaged or says something
  about Android versions in an unusual way
- without `--min-sdk-version`: a manifest that is damaged
- numbers in the zip64 extension, which `apksigner` reads. Some zip programs write them for files that
  they read from a pipe.
- a manifest or signature file above 64 MB, a compressed file above 512 MB (with v1 only), or more than
  100 signatures in one block

It does not look at v4 signatures (`.idsig` files) and source stamps.

`suture compile` turns resource files into the `.flat` files that `aapt2 link` reads, like `aapt2 compile`
and byte for byte the same:

```sh
suture compile --dir app/src/main/res -o compiled.zip
```

It compiles XML files such as layouts, menus and drawables, and copies other files such as fonts.
`suture compile --help` lists the options. These are not supported yet and give an error that says so:

- files with values, such as `values/strings.xml`
- PNG files without `--no-crunch`, and nine-patch images (`.9.png`)
- `--pseudo-localize`, `--pseudo-localize-gender-values`, `--pseudo-localize-gender-ratio`,
  `--filter-product`, `--feature-flags` and `--trace-folder`

## PNG files

The part of suture that compiles PNG files and 9-patches is done, but `suture compile` does not use it yet.
It takes and refuses the same files as aapt2, apart from the differences below. It picks the same kind of
colours, leaves out notes and colour profiles, and forgets the colour of transparent pixels. Like aapt2, it
keeps the original if packing it again does not make it smaller. The frame of a 9-patch is taken off and
stored in the form that Android reads.

## The same results

The comparisons for `align`, `verify` and `sign` run both programs on real apps and on the test files of
Android's own tools. They fail if one byte, one printed line or the exit status differs. For `sign`,
apksigner has to accept every result and name the right certificate, and all bytes outside of the
signing block have to be the same. With a v1 signature, or if one of the differences below applies, that
goes for the content and the headers of the files and the text of the signed lists.
`known-answers.txt` lists the answers of `suture verify` that may differ: it ends with status 3,
apksigner crashes, or a v3 signature stands alone:

```sh
scripts/fetch-samples.sh samples
scripts/compare-align.sh ./suture "$ANDROID_HOME/build-tools/37.0.0/zipalign" samples/*/*.{apk,zip}
go run ./cmd/compare-verify -known scripts/known-answers.txt ./suture "$ANDROID_HOME/build-tools/37.0.0/apksigner" samples/a*/*.apk
go run ./cmd/compare-sign ./suture "$ANDROID_HOME/build-tools/37.0.0/apksigner" samples/bcprov.jar samples/apps/*.apk samples/apksig/golden*.apk
```

`compare-compile` compiles resource folders of Android and of open source apps file by file, as a folder
and as a zip file, and fails if one byte or one decision differs. With `-damaged` it also damages XML files
at random and makes files that are meant to do harm:

```sh
scripts/fetch-resources.sh resources
go run ./cmd/compare-compile -damaged 1000 ./suture "$ANDROID_HOME/build-tools/37.0.0/aapt2" testdata/compile resources/*
```

The comparison for PNG files compiles them with a small program that holds only this part of suture, and
with aapt2. It fails if a pixel, the kind of colours, a chunk, the order of the chunks or the decision to refuse
a file differs, and if suture keeps an original that is not smaller than its packed file. The packed bytes may
differ. The differences for PNG files below are printed as `known`:

```sh
blood build suture.image.main -o suture-png
go run ./cmd/compare-png ./suture-png "$ANDROID_HOME/build-tools/37.0.0/aapt2" testdata/image samples/apps/*.apk
```

Different on purpose, for all:

- Error messages have their own words.

For `verify`:

- It stops at the first error and prints no warnings then.
- A changed file is also found by its v3.1 signature. apksigner compares only v2 and v3 with the file.
- Digital signatures (ECDSA) have to be in the exact form that Android checks. apksigner takes a few others.
- A broken source stamp is ignored. apksigner may crash on it, on damaged digests, which are an error here,
  and on a damaged manifest, which matters here only if the answer depends on it.
- A v3 signature alone is not enough for Android 7 and 8, which do not know it. Some versions of
  apksigner accept it with `--min-sdk-version 24`.
- RSA signatures with the padding PSS are checked. apksigner fails on most Java versions, which know this
  algorithm only under another name.
- Damaged parts of a certificate that say nothing about its key or its owner, such as most extensions, are
  an error for apksigner with every scheme. suture looks at them with v1 only, where nobody has signed
  the certificate.
- An APK is refused if its last record names fewer files than its list holds, or if there are other bytes
  between the two. Android does the same for v2 and v3 signatures.
- v3 signers are refused if their Android versions overlap, or if their lists of past keys differ in the
  middle or at the end, or if they only announce a v3.2 signature that is not there.
- With a v1 signature, a packed file that ends too early is refused.

For `sign`:

- Bytes between the files of an APK that belong to none of them are left out. apksigner copies them.
- Lists of pinned files (`pinlist.meta`) are removed and not made anew.
- Folders, old signatures, `stamp-cert-sha256` and `META-INF/SIG-*` are removed, as apksigner does. A
  folder with content is an error.
- An uncompressed file is always aligned to at least 4 bytes. apksigner follows an APK that asks for
  less, and Android may refuse the result.
- These are errors: an APK without `AndroidManifest.xml` or with one above 64 MB, files that overlap, an
  uncompressed file with two different sizes, more than 65,535 files with the signature files, a comment
  that looks like the end of another zip file, odd disk numbers, zip64 archives, a result above 4 GB, and padding that does
  not fit into a header.
- With `--min-sdk-version`, the content of `AndroidManifest.xml` is not looked at, so that a damaged one is
  signed too.
- If the app needs a v1 signature, these are errors as well:
  - a file name that is not UTF-8 or has a line break or zero byte in it
  - a signature file in a folder below `META-INF`, which Android would take for one more signature
  - an old or new list of files above 64 MB, or an old one with names of attributes above 68 letters or
    values that are not UTF-8
  - a certificate that `suture verify` would not take, such as one that may not sign or one with an odd
    certificate in its chain
- An old `META-INF/MANIFEST.MF` that is empty, has no version or has very long lines is taken. apksigner
  fails.

For `align`:

- The new file takes its place only when it is complete. zipalign can leave half a file behind.
  A program that is stopped from outside leaves a file ending in `.tmp` next to it.
- The input may also be the output, under another spelling of its path. zipalign fails then.
- A name with a zero byte in it is kept. zipalign cuts it there. The same goes for comments.
- Padding that does not fit into a header is an error. zipalign writes a damaged file.
- Page sizes and alignments are plain numbers. zipalign also takes `16kb` or ` 16`.
- `-c` fails for an archive whose files lie outside of it.
- An archive with something between its list of files and its last record is an error.
- The last record is found even if the comment in it contains the four bytes that mark one.
- Writing a file needs the right to create files in its folder. Other hard links to a replaced file keep the old
  content.
- A link to a missing file counts as an existing file without `-f`.
- Archives that would grow over 4 GB are an error.

For `compile`:

- Wrong options end with status 2, and `--help` with 0. aapt2 ends with 1.
- A zip file with results is written only if every file could be compiled. aapt2 leaves an incomplete one
  behind.
- If a result cannot be written, suture stops. aapt2 goes on with the next file.
- Files from `--zip` are compiled in the order of the archive. aapt2 takes the order of a hash table, which
  shows in a zip file with results and in which one stays if two results have the same name. `aapt2 link`
  does not depend on it.
- XML may be nested as deeply as it likes. aapt2 runs out of stack and crashes.
- These are errors, because a small file could fill the memory: entities and declared
  attributes that grow above 64 MB, and results or repeated namespaces above 64 MB that are more than a hundred
  times the size of the file.
- A `--zip` archive is also refused if it needs the extension zip64, names several disks, says two
  different things about one file, has something between its list of files and its last record, or has a name
  that is not correct UTF-8. aapt2 is less strict about these.
- If the content of an XML file in a `--zip` archive cannot be unpacked, suture says so and goes on with the
  other files. aapt2 crashes. Unused bytes behind packed content are ignored; aapt2 refuses the file if there are
  more than 32 KB of them.
- The letters ª, µ and º in the name of a tag, an attribute or an entity are an error in every encoding, as XML
  says. aapt2 takes them in files in UTF-16 and Latin-1, but not in UTF-8.
- The environment variables of aapt2 are not read.
- `-v` prints other lines.

For PNG files:

- The packed size differs. Blood packs many images smaller than aapt2 does, and many others larger. Near the
  limit, one of the two then keeps the original where the other takes its packed file. Both look the same.
- Packed pixels whose end or checksum is damaged or missing are always refused. aapt2 takes them if a chunk
  or its buffer happens to end right before that place.
- A file with more than 64 KB of other data behind the last pixel is refused. aapt2 takes it if this data is
  not cut off. A small file can hold gigabytes in this place, and suture would have to unpack all of them
  into memory to find the end.

## Speed and memory

Median of 11 runs after one that is not counted, and the highest memory use of all runs. Apple M4 Max with 14 cores and
36 GB, macOS, Blood 0.0.24, build-tools 37.0.0 and Java 17, on December 27th, 2026. Two idle Android
emulators were running (load average 1.7 to 1.9).

| APK | Command | suture | Android tool | Faster | suture memory | Android tool memory |
|---|---|--:|--:|--:|--:|--:|
| aegis, 6.6 MB | `align` | 6.0 ms | 18.3 ms | 3.0x | 9 MB | 9 MB |
| aegis, 6.6 MB | `verify` | 10.8 ms | 231.6 ms | 21.5x | 18 MB | 128 MB |
| aegis, 6.6 MB | `sign` | 6.7 ms | 184.7 ms | 27.4x | 17 MB | 95 MB |
| termux, 33.5 MB | `align` | 16.7 ms | 30.0 ms | 1.8x | 36 MB | 9 MB |
| termux, 33.5 MB | `verify` | 6.1 ms | 223.9 ms | 36.6x | 37 MB | 94 MB |
| termux, 33.5 MB | `sign` | 12.6 ms | 226.1 ms | 18.0x | 71 MB | 205 MB |
| bitwarden, 140.3 MB | `align` | 23.6 ms | 66.9 ms | 2.8x | 143 MB | 9 MB |
| bitwarden, 140.3 MB | `verify` | 11.3 ms | 505.2 ms | 44.8x | 144 MB | 205 MB |
| bitwarden, 140.3 MB | `sign` | 31.5 ms | 312.4 ms | 9.9x | 285 MB | 379 MB |

- apksigner needs about 0.15 s even for a tiny APK, to start Java and load its code. That is most of its time
  for small and medium APKs.
- `align` needs more memory than zipalign: suture maps the whole APK, and the pages that it has read count.
  The system can take them back at any time. `sign` maps the new APK as well.
- `verify` uses all cores and apksigner hardly does, so that the lead is much smaller with fewer cores. Both
  programs use many cores for `sign`.
- `sign` makes the schemes v2 and v3 with an EC key on both sides.
- 1 MB is 1,048,576 bytes here.

To measure on your own computer:

```sh
blood build -o suture
go run ./cmd/measure -tools "$ANDROID_HOME/build-tools/37.0.0" -runs 11 small.apk large.apk
```

## License

[MIT](LICENSE)
