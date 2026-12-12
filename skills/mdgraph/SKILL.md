---
name: mdgraph
description: >-
  Durable memory for a repository: one markdown file per thing worth
  remembering, linked by name, kept on a dedicated `mdgraph` branch. Load this
  skill whenever something should outlive the session: a result and its
  numbers, a question still open, a constraint learned the hard way, a decision and who made it, a trap that cost 30 minutes or more, a correction to an earlier entry, or a
  last note before the context is compacted. Load it at the END of any task in a repository that has a graph if the task produced one of those, even when nobody asked you
  to record anything, because that is the moment the knowledge would be lost.
  Load it before you propose, price or shortlist any option (a firm, a vendor, a
  library, a venue), since a recorded constraint may already rule a candidate
  out. Load it before you assert anything about past work, because a compacted
  session keeps its conclusions and loses the reasons behind them. Load it when `mdgraph check` reports problems or an mdgraph command fails. Use it to set up
  memory in a repository that has none. Reading an existing graph needs no
  skill: run `mdgraph index`, `mdgraph map` or `mdgraph find <words>`.
---

# mdgraph

mdgraph is plain markdown that you write yourself. No model sits between a
finding and its file, so extraction loses nothing and a write costs nothing
extra.

The `mdgraph` CLI does every operation below. It is `bin/mdgraph` inside this
skill's folder. In Claude Code's plugin install, `mdgraph` is also on the Bash
tool's `PATH`. Otherwise call it by its full path, which the session-start card
prints. `-g <repo>` picks a graph by repository path, graph path or repository
name. Without `-g`, the CLI uses the graph of the current directory.

**Without hooks,** nothing prints the session-start card and nothing holds your
first write. This happens in an agent that runs no hooks, such as Antigravity.
Do the hooks' work yourself: run `mdgraph list` once per session, and before
your first change in a repository run `mdgraph -g <repo> index`, or
`mdgraph -g <repo> map` when `list` marks the graph large, then
`mdgraph -g <repo> find <words>` for your task.

**Entries record what happened. They do not argue.** Give enough mechanism and
numbers for a reader to reach their own conclusion. "p99 went from 4.2 s to
11 s because retries stacked up behind the same lock" carries everything. "DEAD,
do not re-attempt" is an opinion and does not belong. Never mark anything
closed.

Record a decision only when you can name **who or what made it**: a stopping
rule declared before the test ran, the user's call, the date something was
adopted. Those are facts about the world. A session that reads a result and
concludes the work should stop has not observed a decision. It has made one.
So record the number and the mechanism, name the authority if there was one,
and leave the conclusion to the reader.

## What an entry looks like

Each thing rule 2 says to record gets its own file, flat at the graph root. **The
filename is the entry's identity and its link target**, so name it after the
thing, not the date. Name its subject in the words a search would use, and put
the finding in the description. A name never changes, so a finding in it stays
even after a later entry corrects it: `nq-rth-day-shape-joint-test`, not
`nq-rth-eight-statistics-differ-jointly-in-sample-resting-on-the-0930-minute`.
Leave existing names as they are, because renaming an entry breaks every link to
it.

**Write every word in full** in the name, the description and the body:
"volatility", not "vol", and "evaluation", not "eval". Keep only abbreviations
that are well known in the field, such as CPI, FOMC or NQ. A search matches the
words an entry uses, so an entry that says "vol" is hidden from a search for
"volatility", and an entry that says "volatility" is hidden from a search for
"vol".

```markdown
---
description: MGC Tokyo burst fade and continuation — five constructions, none survives a split
date: 2026-08-21
---

Tried absorption-timing fade and continuation on MGC Tokyo bursts. Five
constructions, train/test split on the 2024-2026 cohort. Best cell reached
t=1.4 in-sample and 0.2 out. The burst is real. The direction is not.

- **Source:** src/notebooks/reports/topics/mgc_tokyo/mgc_tokyo.ipynb
- **Relates:** [[mgc-open-one-sided-commitment]]
```

**Both frontmatter fields are required.** A third, `standing: true`, is
optional.

- `description` is one sentence of 200 characters or fewer that makes sense
  alone. It is the whole index. Sessions read descriptions and little else, and
  every session that reads the index pays for every description. Say what you
  found, not what the entry is about.
- `date` is the day you found it. File times do not survive a clone, and git
  dates describe the commit, so this is the only date that lasts.
- `standing: true` marks a constraint that holds across subjects: a decision
  the user made, a venue's rule, a scope limit. `mdgraph map` prints every
  standing entry that has no correction, so a session reads it before working on
  any subject. Most entries are about one subject and leave it out. Mark an
  entry standing only when you can name who made the rule. `mdgraph correct`
  marks the correction of a standing entry standing too, so the rule stays in
  the map.

**Frontmatter makes a file an entry.** A README or scratch file at the graph
root has none, so nothing indexes it. That is the only boundary. No directory
rule exists to break, and you cannot start a second graph by accident.

Below the frontmatter, write what happened. **The body holds everything a reader
needs to reproduce the result or rule it out without you:** the setup, the
parameters, the numbers, the mechanism, and what was tried and failed. A body
costs nothing until someone opens it, so leave nothing out.

Two optional lines can follow. One points out of the graph, one points within
it:

- `- **Source:**` names where the evidence lives: a notebook, a file in the
  repository, a URL, or "this entry" when the entry is all there is.
- `- **Relates:** [[name]]` names another entry in this graph by its filename
  without the extension.

**Write `[[name]]` only when an entry with that name exists.** A notebook, topic
or concept with no entry of its own goes on the `Source:` line or in plain
text, never in brackets. A reader must be able to follow any bracket without
checking it first. One bracket that leads nowhere means every other bracket
needs checking too. Plain text costs nothing: grep still finds the name, and it
still counts toward whatever refers to it.

## Writing

```bash
mdgraph -g <repo> new [--standing] <name> "<description>" <<'EOF'
<body>
EOF
mdgraph -g <repo> correct <old> <new> "<what changed>"
mdgraph -g <repo> commit ["<message>"]
```

- `new` writes `<name>.md` dated today. It refuses a name that exists, a name
  that is not lowercase words joined by `-`, a description over 200 characters
  or on several lines, and a `[[name]]` that names no entry. `--standing` adds
  `standing: true`. After writing, it prints the five existing entries nearest
  to the new one. If one of them already records the same finding, delete the
  new file and link that entry where you needed it.
- `correct` marks `<old>` as corrected by `<new>`, as rule 1 below describes.
  `<new>` must exist and must link `[[old]]`.
- `commit` commits only the graph's files. The default message lists the entry
  names.
- Writing a file by hand in the format above also works.

## The rules

1. **One entry, one file, written once.** Two sessions writing at once touch
   different files, so they cannot collide. A correction is a new entry that
   links the one it corrects. The earlier entry stays exactly as written,
   because it is what makes the correction make sense. The rule protects what
   the writer believed, not how they typed it. So you may fix these six things in place, since no claim changes: brackets around a word that never named an
   entry, a misspelled field name, a typo, a description shortened to fit
   200 characters that still says the same thing, a `standing: true` line
   added to an existing entry, and an abbreviation spelled out in full.

   **Mark the corrected entry where the index shows it.** The writer of a
   correction puts `Corrected by [[new-name]] (YYYY-MM-DD): ` at the start of
   the earlier entry's description, and the same line at the top of its body.
   `mdgraph correct` does both. Sessions read the index and little else, so a
   correction that only links back stays invisible to a session that never
   opens the earlier entry. The marker is a pointer, not a claim, and it may
   push the description past 200 characters.
2. **Write when a future session would otherwise repeat the work.** That means
   a result and its numbers, a dead end, an open question, a constraint found
   the hard way, or a trap that cost 30 minutes or more. Progress narration such as
   "refactored the parser" does not qualify.
3. **Date everything, in the text.** Put the date in `date:`. Also put it in the
   prose wherever a number depends on when it was measured. Without dates, a
   session cannot tell last week's result from last year's, and nobody notices
   when an entry goes stale.

## Where a graph lives

In a git repository, the graph lives on an orphan branch named `mdgraph`,
checked out as a worktree in the repository's folder. A repository keeps every
checkout in one folder, one subfolder per branch: `<repo>/main`,
`<repo>/mdgraph`. Anywhere else, the graph is a plain `<repo>/.mdgraph/`
directory. That choice is fixed. The only question for the user is whether to
keep a graph at all, and the time to ask is the first write, not the moment you
arrive.

```bash
git switch --orphan mdgraph && git commit --allow-empty -m "graph" && git switch -
git worktree add ../mdgraph mdgraph
```

Run it from a checkout inside the repository's folder, such as `<repo>/main`.
A repository that is still a single checkout moves into that layout only when the user agrees:

```bash
mv <repo> <repo>.tmp && mkdir <repo> && mv <repo>.tmp <repo>/main
git -C <repo>/main worktree repair
```

Put the worktree beside the checkout, not inside it. Inside, it would sit in an
ignored path, and `git clean -ffxd` would delete it. To find a graph, ask the
CLI with `mdgraph -g <repo> resolve`. It asks git, never guesses a directory
name. The git query it runs:

```bash
git -C <repo> worktree list --porcelain |
  awk '/^worktree /{w=$2} /^branch refs\/heads\/mdgraph$/{print w; exit}'
```

Push the branch like any other. If a `WORKLOG.md` or entry files already exist
in your directory or above it, that is the graph. A second one splits the
memory in two: it gets indexed under its own name, reads as a separate project,
and nothing reports an error.

## The registry

`~/.claude/mdgraph-registry.txt` is tab-separated:
`<project-abs-path> <mode> <graph-abs-path> <YYYY-MM-DD>`, where mode is
`branch`, `in-tree`, `plain` or `declined`. A line means someone already asked
the project, so nothing asks again. Fill in the graph path only when the
conventions above would not find it.

**The registry answers "was this project asked?", not "what graphs exist?"** A
graph created without a registry line is a normal graph, and the hooks index it
anyway because they resolve through git. Never treat the registry as an
inventory. `mdgraph list` scans the disk for both kinds of graph: worktrees on
the `mdgraph` branch and plain `.mdgraph/` directories. By hand, run both of
these, since the first misses plain graphs and the second misses every branch
graph:

```bash
for r in <projects>/*/; do
  git -C "$r" worktree list --porcelain 2>/dev/null |
    awk '/^worktree /{w=$2} /^branch refs\/heads\/mdgraph$/{print w; exit}'
done | sort -u
find <projects> -maxdepth 3 -type d -name .mdgraph
```

`mdgraph check --fix` adds a registry line for any graph the scan finds and the
registry lacks. Getting this wrong fails silently: you conclude that a project
has no memory while the hooks have indexed its entries in every session.

## Reading

`find` ranks by shared words and by meaning. Every other read is plain text
matching over the entry files.

| Command | What it prints |
|---|---|
| `mdgraph index [topic]` | every entry name and description, or those whose line matches `topic`: `grep -h "^description:" <graph>/*.md` |
| `mdgraph map` | the standing entries |
| `mdgraph find <words>` | the 12 entries that best match the words, best first. A corrected entry prints under its correction. Separate alternatives with `\|`, as in `find 'vol target \| risk parity \| trend following'`, and the results take turns between each alternative's own ranking, so one alternative cannot crowd out the rest. A search with alternatives prints up to 15. |
| `mdgraph grep <term>` | matching lines in entry bodies: `grep -rn "<term>" <graph>` |
| `mdgraph refs <name>` | entries that link to `[[name]]`: `grep -rl "\[\[<name>\]\]" <graph>` |

`find` merges two rankings of every entry's name, description and body:

- **Words.** BM25, the keyword ranking that search engines use: an entry scores
  higher the more often it uses a search word, and a rare word counts for more
  than a common one. So `find volatility target` returns an entry whose name says
  "predicted volatility" and whose body says "target" once, which a filter on
  descriptions alone misses.
- **Meaning.** A small embedding model (bge-small-en-v1.5) turns each entry and
  the search into vectors, and entries whose vectors lie close to the search's
  rank high even when they share no word with it. It matches topics, not claims:
  "the filter works" and "the filter does not work" lie close together, so read
  the description before you rely on an entry. The model reads about the first
  400 words of an entry, so the meaning ranking misses a point made only later
  in a long body. The word ranking reads the whole body.

Each entry's two ranks are merged by reciprocal rank fusion: its score is
1/(61 + word rank) + 1/(61 + meaning rank), counting ranks from 0. The vectors
sit in `~/.cache/mdgraph`, outside the graph, keyed by each file's content, so
an edited entry is embedded again at the next search. When more than 20 entries
lack a vector, as on a graph's first search, `find` embeds them in the
background and ranks by words alone until that finishes. Only one build runs on
the machine at a time, and none starts while less than 1,000 MB of memory is
free.

The meaning ranking orders every entry, so `find` always prints 12 entries,
even for words no entry contains. The first entries may still be unrelated, so
read their descriptions.

Without the embedding model, `find` ranks by words alone. It then prints at
least 3 and at most 15 entries, and after the third stops at the first entry
scoring under 40% of the best. It prints nothing and exits with status 1 when
no entry shares a word with the search. `install.sh` installs fastembed in
`~/.local/share/mdgraph/venv`, and the first search downloads the model, about
70 MB, to `~/.cache/mdgraph/models`. `MDGRAPH_PYTHON` names a different Python that
has `fastembed` installed.

Before you propose a test or claim anything about past work, run `find` with
the words of your task, written in full as entries are: `find volatility
target`, not `find vol target`. Then run it again with the words the subject goes by in
the graph's names. A description that starts with `Corrected by [[name]]` has a
correction: read that entry. Before relying on an entry, also run `refs` on its
name, since a later entry can qualify it without marking it corrected.

**A subagent's brief never holds the whole index.** Give it the `find` results
for its task and the standing entries from `map`.

At the start of every session, a hook prints one line per graph on the machine:
its name, its entry count, and its path. It prints no contents, because a graph
is memory for one repository and a session working elsewhere has no use for it.
When you start work in a repository, read that graph's index yourself with
`mdgraph index`. Past 8,000 characters (about 2,000 tokens), the map and a
search cost fewer tokens than the whole index, so the startup line marks the
graph large and `mdgraph index` refuses to print it. Read `mdgraph map`
instead, which keeps the standing constraints in front of you, then `find` for
your task. Until a session has read the whole index of a graph that fits, or
its map, the first write it makes in that repository is refused, once, so that
the read happens before the change. A filtered `index` or a `find` does not
count, because either can print nothing and neither prints the standing
entries. The guard covers
repositories under `$MDGRAPH_PROJECTS` (default `~/Projects`), registered
projects, and any other git checkout outside your home folder. For a graph it
does not cover, read the index yourself before the first change.

## Recall

A `RECALL` file at the graph root holds searches that must keep working. It has
no frontmatter, so it is not an entry. Each line is the words of one search,
then `->`, then the entries that search must return:

```text
volatility target -> sizing-the-night-by-predicted-volatility-saves-no-variance-and-mnq-night-dips-run-deeper-and-recover-more-than-chance
```

Add a line each time a search missed an entry it should have found, in the
words of the search that missed, never in the words of the entry. `mdgraph
recall` runs every line through `find` and lists each entry that `find` does
not print. It exits with status 1 when any does. Its last line says whether
`find` ranked by words and meaning or by words alone, since the two can return
different entries.

## Spelling out abbreviations

`mdgraph doctor` brings entries written with abbreviations up to the
write-every-word-in-full rule. Deciding what a short word means needs judgement
("vol" is volatility in one sentence and volume in another), so the CLI finds
and rewrites, and you decide:

1. `mdgraph doctor` lists candidates: each short word that begins a longer word
   in the graph, with how often each is used, such as
   `vol  231  volatility(214) volume(149)`. Most candidates are ordinary words
   ("the", "per"). Pick the abbreviations, leaving out the well-known ones you
   would keep.
2. `mdgraph doctor <short>...` prints every line that uses them, as
   `file:line<TAB>text`.
3. For each line, decide the full word from the sentence, and pipe the decisions
   to `mdgraph doctor --apply`, one per line, as
   `file:line<TAB>short<TAB>full word`. It rewrites only those words. Inline
   code, `[[links]]`, paths, identifiers with `/` or `_`, and fenced code blocks
   stay as they are. A word written in capitals is spelled out in lower case, and
   a capitalised one keeps its capital.
4. Run `mdgraph check`, since a longer description can pass 200 characters,
   then `mdgraph commit`.

For a graph with hundreds of lines to decide, hand steps 2 and 3 to a
subagent with the line list and this section.

## Checking and repairing

`mdgraph check` lists every problem in every graph on the machine, or in one
graph with `-g`. `mdgraph check --fix` repairs the problems that need no
judgement, then lists what is left. Run it after a crash, after editing entries
by hand, or when the startup line shows descriptions over 200 characters.

| Problem | What `--fix` does |
|---|---|
| A field is spelled `Description:` or `Date:` | Lowercases the field name. |
| The description spans several lines (`description: >-`) | Joins it onto one line. |
| No `date:` | Adds the day git first committed the file, or the file's modification day in a graph with no git history. |
| A date not in `YYYY-MM-DD` | Rewrites it, if `date -d` can read it. |
| A `[[name]]` with no entry | Points it at the entry whose name matches after lowercasing and dropping `.md`, `#section` or `\|alias`. Otherwise removes the brackets, which rule 1 allows. |
| `Corrected by` in the description but not at the top of the body | Adds the line to the body. |
| An entry in a subfolder | Moves it to the graph root, unless that name is taken. |
| Worktrees whose folders are gone | Runs `git worktree prune`. |
| An `mdgraph` branch with no worktree | Checks it out at `<repo folder>/mdgraph`. |
| A graph with no registry line | Appends one. |

Some problems need judgement, so `check` reports them and leaves them:

- A description over 200 characters. Shorten it in place with the same meaning.
- No description, several descriptions, or frontmatter that is missing or never
  closed.
- Uncommitted changes in a graph. Another session may be writing, so look
  before you commit.
- A registry line for a path or graph that does not exist, or for a branch graph
  checked out on another branch.
- A repository with both `.mdgraph/` and an `mdgraph` branch.

## Housekeeping

- If an entry is junk (a misfire, a duplicate, an entry about work that never happened), delete the file.
- If a secret ends up in an entry, redact it and rotate it. Git history keeps
  the old copy either way, so rotating is the real fix.
- A repository whose README or CLAUDE.md names another place for its findings (a findings file, a wiki, a docs folder) keeps them there.
  Each repository needs one home for its memory, not necessarily this one.
