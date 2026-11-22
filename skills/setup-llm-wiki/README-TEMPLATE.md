# <Wiki title>

<Subject and purpose, one or two sentences.>

This is an LLM-maintained wiki. You collect sources and ask questions; an agent reads the sources, writes and updates the wiki pages, and keeps them linked and cited. You read the wiki and steer what matters.

## What is where

- [`raw/`](raw/): your sources, kept exactly as added. Web pages, emails, and pasted text become verbatim Markdown captures. The agent reads them and leaves them unchanged.
- [`wiki/index.md`](wiki/index.md): the catalog of every page. Start reading here.
- [`wiki/log.md`](wiki/log.md): the history of every ingest, query, correction, and lint, newest at the end.
- [`FORMAT.md`](FORMAT.md): how every file is named and laid out, including how citations, labels, and page statuses read.
- [<active instruction file>](<path to the active instruction file>): the workflows the agent follows. Start agent sessions in <session start directory> so the agent loads them.

## Privacy

<Agreed rules for storing, tracking, and sharing sources and pages, in plain words.>

## Add and ingest a source

Drop a file into `raw/`, give the agent a path or URL, or paste an email or text, and ask:

> Ingest raw/my-article.pdf

What to expect:

1. The agent names the file in `raw/` by the wiki's scheme (writing a URL or pasted content as a capture, with anything left out or redacted marked in place), reads it, and tells you if any part could not be read.
2. It discusses the key takeaways with you and asks what to emphasise. Your answers shape the pages it writes.
3. It writes a source summary, creates or updates the affected entity and concept pages, and cites the source at each claim.
4. It reports contradictions with earlier sources, stale claims, and open questions, then updates the index and log. When the new source shows an earlier one to be wrong or out of date, it offers to record a correction (see below).

Sources go one at a time by default, so you can steer each one. Ask for a batch when you want speed over involvement.

## Ask questions

> What does the wiki say about X?
> Compare A and B.

The agent answers from the wiki pages, checks raw sources where needed, cites what supports each point, and names gaps. Every question is logged.

When an answer is worth keeping, the agent offers to file it as a page. Before anything is written, it verifies every claim against the raw sources and shows you the proposed page. You correct and approve it; your own observations are kept, labelled as unverified unless a source backs them. Declining leaves the wiki unchanged.

## Correct a source

Sources in `raw/` are never edited, even when part of one turns out wrong or out of date. Instead you add a correction:

> Correct raw/2017-06-12-attention-is-all-you-need.pdf: §3.1 is outdated, see this paper.
> The meeting notes from March are wrong about the deadline, it is June.

What to expect:

1. The agent quotes the passage back and confirms what is wrong and why: an error, outdated, retracted, or just misleading.
2. If you point to a new source, it ingests that first. If the correction is only your word, it records your statement as you gave it.
3. It writes a correction record in `raw/` next to the source, then shows you every wiki claim built on that passage with the proposed rewrite. Outdated claims keep both values with their dates, so the history stays readable.
4. After you approve, it updates the pages, the source summary's list of corrections, the index, and the log.

A correction backed only by your word is marked unverified, and the pages it touches are marked contested, until a source backs it. How corrections appear on a page is in [`FORMAT.md`](FORMAT.md).

## Lint

> Lint the wiki

Run it after a batch of ingests or whenever the wiki feels inconsistent. The agent checks file formats and links, then looks for contradictions, stale claims, orphan pages, and missing concepts. It reports findings and proposes repairs and sources to look for; it repairs only what you agree to.

## Reading the wiki

Start at the index and follow links. Footnotes on a claim lead to the source summary and the exact place in the raw file. Labels on a sentence and each page's status tell you how far to trust it: [`FORMAT.md`](FORMAT.md) explains both.

## Changing the rules

Ask the agent to change the workflows or formats, such as adding a page type. It updates <active instruction file> and `FORMAT.md` together, so the two stay consistent.

## Optional tools

Obsidian opens this folder as a vault and renders the links and frontmatter. Git gives you history, subject to the privacy rules above. Neither is required.
