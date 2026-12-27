# coagulate

Compiles Java bytecode to Android's dex format, like `d8` from the Android SDK, but as one small program that needs no
Java. It is written in [Blood](https://github.com/anomalyco/blood).

It is at its very beginning and cannot compile anything yet.

## Build

Install Blood, then:

```sh
blood build -o coagulate
```

## License

[MIT](LICENSE)
