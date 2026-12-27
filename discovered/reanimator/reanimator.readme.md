# reanimator

Runs Android dex files on a computer, without Java or an emulator. Written in
[Blood](https://github.com/anomalyco/blood).

It cannot run anything yet. `docs/design.md` describes where it is going.

## Building

You need Blood in the version that `workspace.blood` names, a JDK (21 or newer, `JAVA_HOME`), an Android SDK with build
tools (`ANDROID_HOME`) and Go. The class library comes first, because the program contains it:

```
scripts/build-core.sh
blood build -o reanimator
```

`core/README.md` describes the class library and ends with the known differences to a JVM, each with its reason.
`compare/run.sh` runs the programs in `compare/programs` here and on a JVM and shows every difference.
`compare/missing` lists what these programs need and the class library does not have.
