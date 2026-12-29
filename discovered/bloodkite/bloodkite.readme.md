# Bloodkite

Type-safe dynamic Buildkite pipelines and a [Buildkite API](https://buildkite.com/docs/api) client in pure [Blood](https://github.com/anomalyco/blood).

## Usage

From this checkout, with Blood 0.0.23 and Clang 16+:

```sh
blood pkg fetch
blood run  # print this repo's CI pipeline as YAML
```

## API Client

The [client example](examples/list-pipelines/main.blood) reads `BUILDKITE_API_TOKEN` and lists pipelines. Blood's native TLS is experimental; avoid production credentials.

```sh
blood run list_pipelines.main -- my-org
```

## Generating Dynamic Pipelines

Declare the pipeline in Blood. No YAML input or code generation step is required.

```blood
priv fn pipeline(branch: str) -> bloodkite.Plan {
    bloodkite.Plan {
        env: [("CI", "true")],
        steps: [
            .Command { command: "blood test", label: "Test", key: "tests" },
            .When(branch == "main", [
                .Block { block: "Deploy?", key: "approval", depends_on: ["tests"] },
                .Command { command: "./deploy", depends_on: ["approval"] },
            ]),
        ],
    }
}

priv const MAIN: bloodkite.Plan = pipeline("main").checked()
```

`.checked()` validates a `const` plan at compile time. Errors use zero-based paths in the expanded pipeline, e.g. `steps[1].steps[0]: timeout_in_minutes must be at least 1`. For runtime inputs, `pipeline(branch).to_yaml()?` validates the selected steps and returns YAML.

See [our generator](ci/main.blood) and [Buildkite UI bootstrap](.buildkite/pipeline.yml).
