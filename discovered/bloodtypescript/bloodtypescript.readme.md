# bloodtypescript

Checks JSON files against the TypeScript types you already have. No schema, no build step. Written in [Blood](https://github.com/anomalyco/blood).

```
$ bloodtype check users.jsonl --type User --from src/types.ts
users.jsonl:200000:1: email: missing
users.jsonl:300000:7: id: expected number, got string "42"
392803 checked, 2 do not match User
```

TypeScript types are gone when your program runs, so wrong data from an API, a log, a fixture or a language model gets through. This finds it, with the line and the field.

## Use

```
bloodtype check DATA... --type NAME --from FILE.ts [--strict] [--max-errors N] [--format text|json] [--quiet] [--single-thread]
bloodtype types --from FILE.ts
```

- `DATA` is a `.json` file with one value, a `.jsonl` or `.ndjson` file with one value per line, or `-` for lines from standard input.
- Several files are checked in the order given, with one total at the end. A file that cannot be read is reported, and the others are still checked.
- Files with one value per line, and standard input, can be larger than memory: they are read in blocks of 64 MB. Only a single line has to fit in memory.
- `--strict` also refuses fields that the type does not name.
- `--max-errors N` prints at most N errors, 20 if not given, for all files together. All values are still counted.
- `--quiet` prints nothing and only sets the exit code. Only wrong usage is still explained.
- `types` lists the types of a file, one per line, each with `ok` or the place and the reason why it is not supported. Its exit code is 0 if the file could be read, whatever the list says.
- Exit codes: 0 all match, 1 some do not, 2 wrong usage or unreadable file, 3 the type uses something not supported. With several files the highest one counts.

## How fast

One 100 MB JSON Lines file, 392,803 nested values, two of them wrong. M4 MacBook Pro, 16 GB. Median of 9 alternating runs, whole program from start to exit. All of them find the same two errors.

| | Seconds |
|---|---:|
| **bloodtype** | **0.045** |
| bloodtype, one core | 0.22 |
| A check written by hand, Node 22 | 0.44 |
| typia 15.7.0, Node 22 | 0.45 |
| Ajv 8.21.0, Node 22 | 0.49 |

The Node programs use one core, and most of their time is `JSON.parse`. They also end up with objects that a program can use; bloodtype only says yes or no. Inside a running Node program, typia or Ajv is the better choice. One file and one Mac: measure your own.

A `.json` file that holds one big array is also checked on all cores: 0.05 s for the same data. Any other single value uses one core.

## How right

The expected answers come from the TypeScript compiler (7.1.2, `strict`), not from us:

- 673 written cases, 168 of them made after the code they test was finished
- 4,375 random pairs of a type and a value

Cases with a type that bloodtype refuses are not counted. It agrees on all the others, except where it differs on purpose because this is data and not code:

- a string enum accepts its values (`"admin"` for `Role.Admin`)
- an object type accepts only JSON objects; the compiler lets `[1]` pass for `{ length: number }`
- an object with only unknown fields matches a type whose fields are all optional

## Types

**Supported:** interfaces with `extends` and merging, aliases, object, array and tuple types, unions, intersections, literals, enums with constant values, index signatures with string keys, generics, recursive types, `Array`, `ReadonlyArray`, `Record`, `Partial`, `Required`, `Readonly`, `Pick`, `Omit`, `NonNullable`, `Exclude`, `Extract`, `keyof` of an object type, indexed access (`User["address"]`, `T[number]`), mapped types over text literals or `keyof`, template literal types (`` `id-${number}` ``), and imports from relative paths.

**Refused, with the file and line:** conditional types, `typeof`, mapped types with `as` or with template literals as keys, `keyof` of unions and arrays, `Uppercase` and the like, classes, functions, `Date` and other global types, and types from packages. `bloodtype types --from FILE.ts` shows which of your types work. Nothing is ever treated as `any` because it was not understood.

Data nested more than 100 levels deep is an error. JSON Lines are read in blocks of 64 MB, so a file can be larger than your memory. A `.json` file is read whole.

## Build

Needs Blood 0.0.23.

```sh
blood test bloodtype
blood build bloodtype.main --release -o bloodtype
```

## Thanks

[lava](https://github.com/lostcoords/lava) by Lost Coordinates parses the TypeScript (MIT, in `vendor/lava`). The code was written by AI agents.

MIT licence.
