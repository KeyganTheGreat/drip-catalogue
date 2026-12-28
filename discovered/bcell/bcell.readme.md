# bcell

Long-term memory for AI agents: one native binary, one SQLite file, no server and no API key. Written in
[Blood](https://github.com/anomalyco/blood).

bcell stores the text you give it word for word. To recall, it ranks memories by shared words (BM25) and by meaning
(the [multilingual-e5-small](https://huggingface.co/intfloat/multilingual-e5-small) model, run in the same process),
then merges the two rankings. A question in one language finds an answer written in another.

![bcell browse: projects on the left, facts in the middle, the open one on the right](docs/browse.png)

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
| `BCELL_MIN_COSINE` | `0.84` | Similarity around which a memory counts as related to the query; see [Limits](#limits) |

The first write of each day copies the database to `backup/bcell-YYYY-MM-DD.db` in the same folder, and the last seven
copies are kept. To go back to one, copy it over `bcell.db`.

### omp

The extension recalls memories once per session, on the first prompt of at least three words, or two in a question, not
counting common ones such as "della" or "with". It also saves each finished turn and adds the tools `bcell_recall`,
`bcell_retain` and `bcell_forget`:

```sh
ln -s "$PWD/omp/bcell.ts" ~/.omp/agent/extensions/bcell.ts
```

A project is the name of the git repository, shared by its worktrees. In a folder that holds repositories, a turn
belongs to the one its tool calls work on, and recall searches every project.

### Claude Code and Codex

Both run a command when you send a prompt and when the agent has answered. `bcell hook` gives the first real prompt of a
session its memories and saves each finished turn. Put this in `~/.claude/settings.json` for Claude Code, or in
`~/.codex/hooks.json` for Codex, which then asks you to trust it with `/hooks`:

```json
{
  "hooks": {
    "UserPromptSubmit": [{ "hooks": [{ "type": "command", "command": "bcell hook", "timeout": 5 }] }],
    "Stop": [{ "hooks": [{ "type": "command", "command": "BLOOD_THREADS=2 bcell hook", "timeout": 30 }] }]
  }
}
```

Don't make the `Stop` hook `async`: a session that closes right after its answer would lose the turn.

For the tools to search, save and delete memories, add the MCP server:

```sh
claude mcp add --scope user bcell -- bcell mcp
codex mcp add bcell -- bcell mcp
```

### Any MCP client

`bcell mcp` serves the tools `recall`, `retain` and `forget` over stdio. Without a project, they use the git repository
of the folder the client started the server in. Outside one, `recall` searches every project and `retain` stores a
memory every project sees.

## Commands

Each command except `browse` prints one JSON value. `TEXT` and `QUERY` come from standard input when omitted or `-`.

| Command | What it does |
|---|---|
| `retain [--project P] [--kind fact\|turn] [--source S] [TEXT]` | Stores a text, split into passages of up to 1200 bytes. Without a project, every project sees it. A fact, the default kind, also returns the `similar` older facts, so you can `forget` the ones it replaces. |
| `recall [--project P] [--all] [--limit N] [--min-words N] [QUERY]` | Finds the closest memories of the project and the global ones; `--all` searches every project. Facts come first and fill at most half of the list while there are turns to show. With `--min-words`, a query with fewer words, common ones aside, prints `null`; a question needs one less. |
| `list [--project P] [--kind fact\|turn] [--limit N]` | Prints the newest facts, or conversations with `--kind turn`. With a project, only its own and the global ones. |
| `browse` | Opens the browser below, to read, search and delete memories. |
| `forget ID...` | Deletes memories. |
| `move [--project P] ID...` | Gives memories to another project, or to every project. |
| `show ID` | Prints one memory. |
| `stats` | Counts memories per project. |
| `tokenize TEXT`, `embed [--query] TEXT` | Print token ids, or the 384 numbers of the vector. |
| `bench` | Times the encoder. |
| `model prepare` | Compiles `tokenizer.json`; `fetch-model.sh` runs it. |
| `import-mnemopi DIR` | Imports the conversations of omp's Mnemopi backend. |
| `hook` | Answers an event of Claude Code or Codex, read from standard input. |
| `mcp` | Serves MCP on standard input and output. |

`bcell browse` opens on the facts, what your agents take as true, so you can delete the wrong ones: `x`, then `y`.
`f` switches to every memory, `←` and `→` change the project, `/` searches by words or meaning, and `q` quits.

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
- A memory counts as related from a cosine of 0.84 if it is a fact, 0.858 if it is a conversation. Facts pass at 0.80 in
  the project you recall for, and at 0.82 when the query names their project; any other fact from 0.822 comes last,
  when there is room.
- Sharing words with the query is enough from a cosine of 0.822, if they are at least two and make 40% of its words,
  where rare words weigh more. A memory with all the words always counts. Common Italian and English words, such as
  "della" or "with", are ignored.
- Text is expected in Unicode NFC, the form keyboards and editors produce.

## Development

```sh
blood test --skip-tag model   # no model needed
blood test --tag model        # token ids and vectors against Hugging Face, from tests/golden.json
bun test omp                  # which project a turn belongs to
tests/e2e.sh                  # the built binary, command line and MCP
```

`tools/golden.py` regenerates the reference values.

`tools/quality.py` measures recall on a frozen copy of your own memories, with questions you write: run it before and
after a change of the search. Its first lines say how.

## License

[MIT](LICENSE). The model is MIT too, by its authors.
