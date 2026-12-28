# bcell

Long-term memory for AI agents: one native binary, one SQLite file, no server and no API key. Written in
[Blood](https://github.com/anomalyco/blood).

bcell stores the text you give it word for word. To recall, it ranks memories by shared words (BM25) and by meaning
(the [multilingual-e5-small](https://huggingface.co/intfloat/multilingual-e5-small) model, run in the same process),
then merges the two rankings. A question in one language finds an answer written in another.

## Install

Linux x86-64 with AVX2. You need Blood 0.0.25, Clang 16 or newer, and `curl`.

```sh
git clone https://github.com/B0redDev/bcell && cd bcell
blood build bcell.main -o bcell
scripts/fetch-model.sh                      # 490 MB from Hugging Face, checksums verified
ln -s "$PWD/bcell" ~/.local/bin/bcell
```

Two environment variables configure it; there is no configuration file:

| Variable | Default | What it sets |
|---|---|---|
| `BCELL_HOME` | `~/.local/share/bcell` | Folder of the database and the model |
| `BCELL_MIN_COSINE` | `0.84` | Lowest similarity a memory needs when it shares fewer than two words with the query |

The first write of each day copies the database to `backup/bcell-YYYY-MM-DD.db` in the same folder, and the last seven
copies are kept. To go back to one, copy it over `bcell.db`.

### omp

The extension recalls memories once per session, on the first prompt of at least three words, not counting common ones
such as "della" or "with". It also saves each finished turn and adds the tools `bcell_recall`, `bcell_retain` and
`bcell_forget`:

```sh
ln -s "$PWD/omp/bcell.ts" ~/.omp/agent/extensions/bcell.ts
```

A project is the name of the git repository, shared by its worktrees. In a folder that holds repositories, a turn
belongs to the one its tool calls work on, and recall searches every project.

### Any MCP client

```sh
claude mcp add bcell -- bcell mcp
```

It serves the tools `recall`, `retain` and `forget` over stdio.

## Commands

Each command prints one JSON value. `TEXT` and `QUERY` come from standard input when omitted or `-`.

| Command | What it does |
|---|---|
| `retain [--project P] [--kind fact\|turn] [--source S] [TEXT]` | Stores a text, split into passages of up to 1200 bytes. Without a project, every project sees it. A fact, the default kind, also returns the `similar` older facts, so you can `forget` the ones it replaces. |
| `recall [--project P] [--all] [--limit N] [--min-words N] [QUERY]` | Finds the closest memories of the project and the global ones; `--all` searches every project. Facts come first and fill at most half of the list while there are turns to show. With `--min-words`, a query with fewer words, common ones aside, prints `null`. |
| `forget ID...` | Deletes memories. |
| `move [--project P] ID...` | Gives memories to another project, or to every project. |
| `show ID` | Prints one memory. |
| `stats` | Counts memories per project. |
| `tokenize TEXT`, `embed [--query] TEXT` | Print token ids, or the 384 numbers of the vector. |
| `bench` | Times the encoder. |
| `model prepare` | Compiles `tokenizer.json`; `fetch-model.sh` runs it. |
| `import-mnemopi DIR` | Imports the conversations of omp's Mnemopi backend. |
| `mcp` | Serves MCP on standard input and output. |

## Speed

`bcell bench` on a Ryzen 7 9800X3D (8 cores, WSL2), median of 20 runs:

| Text | Time |
|---|---|
| Query, 12 tokens | 6.8 ms |
| Passage, 256 tokens | 46 ms |

## Limits

- The model reads at most 512 tokens of a passage. Dense code can pass that within 1200 bytes; its tail then counts
  only for word search.
- Recall compares the query with every memory in scope, which stays fast up to about 200,000 passages.
- Memories with a cosine under 0.84 count as unrelated unless they share two words with the query, or its only word.
  Common Italian and English words, such as "della" or "with", don't count as shared.
- Text is expected in Unicode NFC, the form keyboards and editors produce.

## Development

```sh
blood test --skip-tag model   # no model needed
blood test --tag model        # token ids and vectors against Hugging Face, from tests/golden.json
bun test omp                  # which project a turn belongs to
tests/e2e.sh                  # the built binary, command line and MCP
```

`tools/golden.py` regenerates the reference values.

## License

[MIT](LICENSE). The model is MIT too, by its authors.
