# tahlil

[![Check](https://github.com/AhmetSIRIM/tahlil/actions/workflows/check.yml/badge.svg)](https://github.com/AhmetSIRIM/tahlil/actions/workflows/check.yml)
[![License](https://img.shields.io/github/license/AhmetSIRIM/tahlil)](LICENSE)

A blood test for your [Blood](https://github.com/anomalyco/blood) project: known vulnerabilities, and what
your packages are allowed to do.

> **Tip:** *tahlil* is the Turkish word for a lab test, most often a blood test (*kan tahlili*). You take one even when you feel fine, because some things do not show from the outside. A project is the same: its build can be green while a known vulnerability runs in its Blood. tahlil takes the sample and tells you what it found.

tahlil is at its beginning. So far it checks the Blood version of a project. Packages, their permissions, and
whether your code calls a vulnerable function come next.

```console
$ tahlil
Vulnerability #1: GHSA-hx98-jqvw-jc2w (high)
    `blood check` in a cloned repo can write through a planted link into the user's own files
  More info: https://github.com/anomalyco/blood/security/advisories/GHSA-hx98-jqvw-jc2w
  Found in:  Blood 0.0.22
  Fixed in:  Blood 0.0.23

...

Blood 0.0.22 has 7 known vulnerabilities.

This does not mean that the project is safe. tahlil only compared its Blood version with the
advisories that Blood has published. It did not look at packages or at the code.
```

## Build

There is no download yet. Install Blood in the version that `package.blood` names, then:

```sh
blood pkg fetch
blood build -o tahlil
```

tahlil is one file. To ask GitHub, it needs `curl` on the computer that it runs on.

## Usage

```sh
tahlil path/to/project
```

Without a folder, tahlil looks at the project in the current one. It reads the version from `toolchain` in
`workspace.blood` or `package.blood`, and finds these files as Blood does. If the project does not pin a version, name
the one that you build with:

```sh
tahlil --blood-version 0.0.22
```

| Status | Meaning |
|--:|---|
| 0 | Nothing was found. |
| 1 | tahlil could not do its work, for example because GitHub did not answer. |
| 2 | The command line is wrong. |
| 3 | There is a known vulnerability, or an advisory that tahlil cannot compare with your version. |

Every status except 0 stops a CI job. GitHub allows few requests without an account, and CI machines share them, so
give tahlil the token of the job there:

```yaml
- run: tahlil
  env:
    GITHUB_TOKEN: ${{ github.token }}
```

`GH_TOKEN` works as well. The token is sent only to `api.github.com`. tahlil sends no other data about your project.

## What a clean result means

It means that no published advisory names your Blood version. It does not mean that your project is safe. tahlil
does not look at:

- your packages and your own code
- vulnerabilities that nobody has published as an advisory in Blood's repository
- the Blood version that is really installed, if it is another one than the project pins

If tahlil cannot get the advisories or cannot read them, you get an error and never a clean result. If an advisory does
not say in a readable way which versions it is about, tahlil shows it and says so.

tahlil only reads the manifest. It never builds or runs the project.

## Why curl

Blood has its own TLS, but [its authors say](https://github.com/anomalyco/blood/blob/HEAD/pkg/http/README.md) that it is not audited yet and not for
production. If somebody could forge the answer of GitHub, a vulnerability would look like a clean result.

## How it is tested

`testdata/projects.json` lists real projects at fixed commits with the expected answers. This runs tahlil on all of
them and fails if an answer differs:

```sh
go run ./cmd/verify -cache /tmp/projects testdata/projects.json
```

Advisories that were published after the answers were written down are only printed.

## License

[MIT](LICENSE)
