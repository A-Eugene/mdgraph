# mdgraph

Memory for a repository, kept as plain markdown files that a coding agent reads and writes.

- One file per thing worth remembering: a result and its numbers, a dead end, an open question, a constraint found the hard way.
- Files link to each other by name, as `[[name]]`.
- The files live on their own `mdgraph` branch, checked out beside the repository. Outside git, they live in a plain `.mdgraph/` folder.
- No model sits between a finding and its file, so nothing is lost in extraction and a write costs nothing extra.

[`skills/mdgraph/SKILL.md`](skills/mdgraph/SKILL.md) holds the full rules a session follows.

## How it works

**An entry** is a markdown file with two frontmatter fields. The filename is its name and its link target.

```markdown
---
description: MGC Tokyo burst fade and continuation — five constructions, none survives a split
date: 2026-08-21
---

Five constructions, train/test split on the 2024-2026 cohort. Best cell reached
t=1.4 in-sample and 0.2 out. The burst itself is real. The direction is not.

- **Source:** src/notebooks/reports/topics/mgc_tokyo/mgc_tokyo.ipynb
- **Relates:** [[mgc-open-one-sided-commitment]]
```

- `description` is one sentence of 200 characters or fewer. The descriptions together are the index a session reads.
- An optional `standing: true` marks a constraint that holds across subjects, such as a decision the user made. `mdgraph map` prints these.
- An entry records numbers and mechanism, never a verdict. A correction is a new entry, and the earlier one gets a `Corrected by [[new-name]]` marker.

**The `mdgraph` CLI** does every operation. `-g` picks a graph by repository path, graph path or name. Without it, the CLI uses the current directory's graph.

| Command | What it does |
|---|---|
| `mdgraph index [topic]` | Prints entry names and descriptions, filtered by a topic |
| `mdgraph map` | Prints the standing entries |
| `mdgraph find <words>` | Prints the 12 entries that best match (up to 15 for `a \| b \| c`), ranked over name, description and body by shared words (BM25) and by meaning (a local embedding model) |
| `mdgraph recall` | Runs the searches in the graph's `RECALL` file and lists the entries they miss |
| `mdgraph grep <term>` | Searches entry bodies |
| `mdgraph refs <name>` | Lists the entries that link to `[[name]]` |
| `mdgraph new [--standing] <name> "<description>"` | Writes an entry dated today, with the body from stdin, and prints the five nearest entries |
| `mdgraph correct <old> <new> "<why>"` | Marks `<old>` as corrected by `<new>` |
| `mdgraph commit` | Commits the graph's files |
| `mdgraph list` | Lists every graph on the machine |
| `mdgraph doctor [--apply \| <short>...]` | Lists candidate abbreviations, prints the lines that use them, and spells out the ones you decide, so entries follow the write-every-word-in-full rule |
| `mdgraph check [--fix]` | Finds broken entries and graphs, and with `--fix` repairs what needs no judgement |

**Search.** `find` merges two rankings of every entry by reciprocal rank fusion: an entry scores 1/(61 + its word rank) + 1/(61 + its meaning rank).

- **Words:** BM25 in the CLI's perl, over the name and description (each counted three times) and the whole file.
- **Meaning:** `bin/mdgraph-embed`, a Python script next to the CLI, runs the bge-small-en-v1.5 embedding model on the CPU through fastembed. It turns the search into a vector, compares it with each entry's vector and returns the entries in order of similarity. Each search starts the script, which loads the model, answers and exits. No server runs and nothing leaves the machine.
- **Vectors:** each entry is embedded once as "name. description. body" and stored in `~/.cache/mdgraph/<graph>-<model>.npz`, outside the graph, keyed by a hash of the file's content. A new or edited entry is embedded at the next search. When more than 20 entries lack a vector, a background build embeds them, one build on the machine at a time, and until it finishes `find` ranks by words alone.
- **Without the model** (no Python environment, Windows, or a failed load), `find` ranks by words alone and prints 3 to 15 entries.

The model only ranks. It never writes or changes an entry.

**Three hooks** make sessions follow the rules without loading the skill:

| Hook | Runs on | What it does |
|---|---|---|
| `mdgraph hook index` | session start | Prints the rules and one line per graph on the machine |
| `mdgraph hook guard` | before a tool call | Refuses the first write to a repository until the session has read its graph's whole index or its map, once per session |
| `mdgraph hook nudge` | end of a turn | Warns when the code has had commits since the last graph entry |

`scripts/convert-to-entries.py` (Python 3) splits an older `WORKLOG.md` graph into one file per entry. It runs as a dry run first, and `--apply` writes the entries.

## Install

Install it once per tool, with the tool's plugin system or with `install.sh`. Don't use both in one tool, or every hook runs twice.

| Tool | Plugin | Script | Hooks run |
|---|---|---|---|
| Claude Code | `/plugin install mdgraph@mdgraph` | `./install.sh claude` | yes |
| Codex | `codex plugin add mdgraph@mdgraph` | `./install.sh codex` | yes, after you trust them in `/hooks` |
| Antigravity (agy) | `agy plugin install ./mdgraph` | `./install.sh agy` | no |

### Claude Code

```text
/plugin marketplace add A-Eugene/mdgraph
/plugin install mdgraph@mdgraph
```

This puts `mdgraph` on the Bash tool's `PATH`. Update with `/plugin marketplace update mdgraph`.

### Codex

```bash
codex plugin marketplace add A-Eugene/mdgraph
codex plugin add mdgraph@mdgraph
```

Then open `/hooks` in Codex and trust the three mdgraph hooks. Codex skips a plugin's hooks until you trust them.

### Antigravity

```bash
git clone https://github.com/A-Eugene/mdgraph
agy plugin install ./mdgraph
```

agy converts the Claude Code plugin. In a test with agy 1.4.9 on 2026-10-29, agy ran none of the hooks, so the skill tells the session to run `mdgraph list` and `mdgraph index` itself.

### By script

```bash
git clone https://github.com/A-Eugene/mdgraph
cd mdgraph
./install.sh                  # every tool whose folder exists: ~/.claude, ~/.codex, ~/.gemini
./install.sh claude codex     # only the tools you name
```

| Tool | Skill and CLI | Hooks |
|---|---|---|
| `claude` | `~/.claude/skills/mdgraph/` | `~/.claude/settings.json` |
| `codex` | `~/.codex/skills/mdgraph/` | `~/.codex/hooks.json`. Trust them with `/hooks` |
| `agy` | `~/.gemini/skills/mdgraph/` | none |

- Each hooks file keeps its other hooks, and gets a backup at `<file>.bak-mdgraph` first.
- Every run also creates a home graph at `~/.mdgraph` for work that is not about one repository.
- The CLI looks for repositories under `~/Projects`. Set `PROJECTS` when you run `install.sh`, or `MDGRAPH_PROJECTS` at run time, if yours are elsewhere.
- For `claude`, it also registers `update.sh` as a SessionStart hook. At each session start it checks GitHub, and when `main` has moved past the installed commit it reinstalls in the background with the same command and `PROJECTS`. The new version loads in the next session. An install from uncommitted or unpushed changes is left alone.

### Requirements

| System | Needs |
|---|---|
| Linux | bash 4 or later, git and perl. For `find`'s meaning ranking, python3 with venv and pip: `install.sh` puts fastembed, about 230 MB, in `~/.local/share/mdgraph/venv`, and the first search downloads the model, about 70 MB, to `~/.cache/mdgraph`. Without them `find` ranks by words alone. |
| Windows | Git for Windows, whose Git Bash brings bash, perl, GNU sed and coreutils. Run `install.sh` from Git Bash. `find` ranks by words alone. |
| macOS | `brew install bash gnu-sed coreutils`, with GNU sed and coreutils first on `PATH` |

Linux is tested. Windows and macOS have not been run yet.

## License

MIT
