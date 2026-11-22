# Wiki format

The strict format of every file under `wiki/`, of every capture and correction record the agent writes into `raw/`, and the naming and placement of every other file under `raw/`. Paths are relative to the wiki root. The workflows that create and change these files live in <path to the active instruction file, relative to the wiki root>.

## Global rules

- **Slugs**: lowercase ASCII kebab-case (`[a-z0-9-]`). A page's file is `<slug>.md`, and the slug is its permanent ID: links depend on it, so a page keeps its slug for life and is retired by superseding it.
- **Text**: UTF-8, LF line endings, one trailing newline.
- **Dates**: ISO 8601 `YYYY-MM-DD`. Write `YYYY-MM` or `YYYY` for a partial date and `unknown` when no date is known.
- **Links**: relative Markdown links that resolve as file paths from the linking file, such as `[Transformer](../concepts/transformer.md)`, with `#anchor` when pointing at a section.
- **Headings**: a wiki page has one `#` title equal to the frontmatter `title`, then the `##` sections listed for the page type, in that order, all present. Under a section with nothing to say yet, write `None yet.`
- **Size**: keep a page under about 400 lines. Split a longer one into linked sub-pages.

## `raw/`

A raw file is either an **added file**, which the user supplies as a file and which keeps its original bytes, or a **capture**, which the agent writes from content that arrives without a file of its own (a web page, an email, pasted text, a transcript), or a **correction record**, which the agent writes to correct part of another raw file. All follow these rules; captures also follow [Captures](#captures), and correction records [Correction records](#correction-records).

- **Name**: `raw/<source-slug>.<original-ext>` for an added file and `raw/<source-slug>.md` for a capture, where the source slug is `<source-date>-<short-title>`, such as `raw/2017-06-12-attention-is-all-you-need.pdf`. A correction record is `raw/<recorded-date>-correction-<short-title>.md`. Append `-2`, `-3` when a slug is taken. The source summary carries the same slug.
- **Assets**: images and attachments of a source go in `raw/assets/<source-slug>/`. Download the images of a web clipping there, so the source stands without remote URLs.
- **Derived text**: an extracted text copy of a hard-to-read added file sits beside it as `raw/<source-slug>.extracted.md`, listed in the source summary with `kind: derived`.
- **Provenance**: the source summary frontmatter records origin, dates, and privacy once. For a capture, the facts of the capture itself (URL, capture time, method, gaps) live only in the capture's frontmatter, and the summary links the capture in place of repeating them.
- **Immutable**: once written, a raw file stays as it is. A later or fuller version of a source becomes a new source with its own slug, and a wrong or stale passage gets a correction record.

### Captures

```markdown
---
type: capture
capture_kind: webpage | email | paste | transcript
url: https://example.com/post          # webpage only
captured: YYYY-MM-DDTHH:MMZ            # when the agent wrote this file
method: fetched | pasted-by-user | forwarded-file
fidelity: verbatim | readable-extract  # readable-extract: page clutter removed, text otherwise untouched
omissions: []                          # what was left out, such as [navigation, comments, ads]
redactions: []                         # what the privacy rules removed
---
# <original title or subject, unchanged>

<content>
```

- **Verbatim**: the original wording, spelling, and order. A capture is evidence: summaries, corrections, and commentary belong in the wiki pages.
- **Gaps in place**: each gap is marked where it occurs, as `[omitted: comments]`, `[redacted: phone number]`, or `[unreadable: image]`, and listed in `omissions` or `redactions`.
- **Structure**: headings, lists, tables, links, and quotes stay, as Markdown. Images are downloaded to `raw/assets/<source-slug>/` and linked relatively. The capture is the only file: the page's HTML is left behind.
- **Email**: a header block, then the body exactly as sent:

  ```markdown
  - From: Jane Doe <jane@example.com>
  - To: ...
  - Cc: ...
  - Date: YYYY-MM-DDTHH:MM+HH:MM
  - Subject: ...
  - Message-ID: <...>

  <body exactly as sent>
  ```

  A thread is one capture with one `## <Date> | <From>` section per message, each opening with its header block, oldest first. Quoted replies stay in place. Attachments go in `raw/assets/<source-slug>/`.

### Correction records

A correction record is new evidence about passages in other raw files: what they said, what is right instead, and on what basis. One record covers one correction event and may correct several passages or sources.

```markdown
---
type: correction
corrects:
  - source: <slug of the corrected raw file>
    locator: "§3.1, p. 4"                         # same locator style as citations
    kind: error | stale | retracted | clarification
basis: source | user | external
basis_ref: <source slug or URL; null when basis is user>
recorded: YYYY-MM-DD
effective: YYYY-MM-DD   # stale only: when the claim stopped being true; else null
---
# Correction: <short title>

## Original
> <exact quote of each corrected passage, with its locator>

## Correction
<what is right instead, as stated by the basis or, for basis user, the user's words verbatim>
```

- **Kinds**: `error`, never true; `stale`, true as of the source date and no longer; `retracted`, withdrawn by its author; `clarification`, misleading as written.
- **Basis**: `source`, a source in `raw/`, ingested in its own right; `external`, a URL or document outside the wiki; `user`, the user's word alone.
- **Chains**: a correction to a correction is a new record whose `corrects` names the earlier record.
- **Catalog**: a correction record has no source summary or index line of its own; the summary of each source it corrects lists it.

## Content page frontmatter

Every page under `wiki/sources/`, `wiki/entities/`, `wiki/concepts/`, and `wiki/comparisons/` opens with:

```yaml
---
type: source | entity | concept | comparison
title: Human-readable title
slug: same-as-file-name
aliases: []          # other names and acronyms
tags: []             # kebab-case topics
status: draft | stable | contested | superseded
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: []          # slugs of every source the page cites
related: []          # slugs of closely related pages
superseded_by: null  # slug, set only when status is superseded
---
```

`status` means: `draft`, still thin or unreviewed; `stable`, cited and consistent; `contested`, records an unresolved disagreement or rests on a correction whose basis is `user`; `superseded`, replaced by `superseded_by`. `sources` and `related` list exactly the sources cited and the pages linked in the body.

## Claims and citations

Each factual sentence carries a citation or a label.

- **Citation**: a footnote whose definition links the source summary and gives a locator in the raw file (section, page, timestamp, or line):

  ```markdown
  Attention replaces recurrence entirely.[^vaswani-1]

  [^vaswani-1]: [Attention Is All You Need](../sources/2017-06-12-attention-is-all-you-need.md), raw §3.1, p. 4
  ```

  Footnote IDs are `<short-source-name>-<n>`, unique within the page. Definitions sit together at the end of the page.
- **Labels**: a cited sentence with no label is a source claim. Other statements open with one of:
  - `**Inference:**` the agent's reasoning, citing the claims it builds on.
  - `**Unverified:**` a claim that could not be checked against a source; for the user's own observation, add `(user, YYYY-MM-DD)`.
  - `**Disputed:**` a point the sources disagree on, citing each side and linking the page's `## Disagreements` section.
  - `**Corrected:**` a claim a correction record changes, citing the record and the original passage: `**Corrected:** The base model has 65M parameters[^corr-1]; the source stated 213M.[^vaswani-2]`. When the record's basis is `user`, use `**Corrected:** **Unverified:**` and add `(user, YYYY-MM-DD)`.
- **Stale claims**: a claim with a `stale` correction keeps both values with their dates in place of the `**Corrected:**` label: `213M as of 2017[^vaswani-2]; 65M since 2024.[^corr-1]`
- **Citing a correction record**: the footnote links the raw record directly and names what it corrects: `[^corr-1]: [Correction: base model size](../../raw/2025-01-10-correction-base-model-size.md), corrects [Attention Is All You Need](../sources/2017-06-12-attention-is-all-you-need.md) §3.1, p. 4`

## Page types

<Adapt: one subsection per agreed page type, each with its folder, extra frontmatter, and ordered sections.>

### Source: `wiki/sources/<source-slug>.md`

Extra frontmatter:

```yaml
raw:
  - path: raw/<source-slug>.<ext>
    kind: original | derived | capture
origin: <URL, "user upload", "capture" (details in the capture frontmatter), or a redaction the privacy rules call for>
authors: []
source_date: YYYY-MM-DD   # when the source was published or written
ingested: YYYY-MM-DD      # when it entered the wiki
source_kind: paper | article | book | transcript | note | dataset | other
privacy: <agreed privacy levels>
read_completeness: full | partial
corrected_by: []         # slugs of correction records that correct this source
```

Sections: `## Summary` (3 to 8 sentences), `## Key claims` (numbered, each with a raw locator, and `(corrected: [record](<path>))` after a corrected claim), `## Corrections` (one bullet per corrected passage: locator, kind, and a link to the record), `## Entities and concepts` (links to the pages this source feeds), `## Limitations` (bias, method weaknesses, unread parts; required reason when `read_completeness` is `partial`), `## Open questions`.

### Entity: `wiki/entities/<slug>.md`

People, organisations, products, places, works. Extra frontmatter: `entity_kind: person | org | product | place | work | other`.

Sections: `## Summary` (one defining paragraph), `## Facts` (cited bullets), `## Timeline` (`- YYYY-MM-DD: event[^x]`, oldest first), `## Relationships` (`- <relation> [Other](../entities/other.md)[^x]`), `## Disagreements`, `## Open questions`.

### Concept: `wiki/concepts/<slug>.md`

Ideas, methods, terms. Sections: `## Definition` (one or two cited sentences), `## Explanation`, `## Evidence` (grouped by source), `## Disagreements`, `## Related` (each link with a one-line note on the relation), `## Open questions`.

### Comparison: `wiki/comparisons/<slug>.md`

Comparisons, analyses, and filed query answers. Extra frontmatter:

```yaml
question: "The question this page answers"
subjects: []                  # slugs compared
filed_from_query: YYYY-MM-DD  # date of the log entry, or null
approved_by_user: YYYY-MM-DD
```

Sections: `## Question`, `## Answer` (conclusion first), `## Comparison` (a table when there are two or more subjects, each cell cited or labelled), `## Reasoning` (`**Inference:**` paragraphs), `## Gaps`, `## Sources consulted`.

### Superseded pages

Set `status: superseded` and `superseded_by`, keep the body, and make the first line under the title `> Superseded by [New title](<relative path>) on YYYY-MM-DD: <reason>.` The page stays in place, so old links and provenance still resolve.

## `wiki/index.md`

```markdown
---
type: index
updated: YYYY-MM-DD
---
# Index

## Sources
- [Attention Is All You Need](sources/2017-06-12-attention-is-all-you-need.md): introduces the Transformer. `stable` · 2017-06-12

## Entities

## Concepts

## Comparisons
```

One `##` category per page type. Each content page appears exactly once, as `- [Title](path): one-line summary. ` followed by its `status` in backticks, and for sources ` · <source_date>`. Entries sort alphabetically by title within a category; superseded pages stay listed with their status.

## `wiki/log.md`

```markdown
---
type: log
---
# Log

## [YYYY-MM-DD] init | Wiki created
- Notes: wiki root <path>
- Created: index.md, log.md

## [YYYY-MM-DD] ingest | Attention Is All You Need
- Source: [Attention Is All You Need](sources/2017-06-12-attention-is-all-you-need.md)
- Created: concepts/transformer.md, entities/ashish-vaswani.md
- Updated: index.md
- Flags: None yet.
```

- **Heading**: `## [YYYY-MM-DD] <operation> | <title>`, with operation `init`, `ingest`, `query`, `correct`, or `lint`.
- **Body**: bullets with the keys `Source`, `Copied`, `Question`, `Created`, `Updated`, `Filed`, `Flags`, and `Notes`, in that order, each used only when it applies. Paths are relative to `wiki/`, except `Copied`, which gives the `raw/` path, original location, and source date as the privacy rules allow.
- **Append-only**: new entries go at the end. A fix to a past entry is a new entry whose `Notes` names the entry it fixes.

## Mechanical checks

Lint runs these before its judgement checks:

- Every content page has valid frontmatter for its type, its slug matches its file name, and its sections match its type, in order.
- Every footnote reference has a definition, and every link and anchor resolves.
- `sources` and `related` match the citations and links in the body.
- Every content page appears in the index exactly once, and every content page is linked from at least one other content page.
- Every raw added file and capture has a source summary, and every source summary's `raw` paths exist.
- Every capture has valid capture frontmatter, and every in-place gap marker is listed in `omissions` or `redactions`.
- Every correction record has valid frontmatter, each `corrects` locator resolves in its raw file, and each `## Original` quote matches that file exactly.
- Every footnote citing a corrected locator sits on a `**Corrected:**` claim or a dated stale claim.
- Each source summary's `corrected_by` and `## Corrections` match the correction records that name it.
- Every log heading matches the heading format.
