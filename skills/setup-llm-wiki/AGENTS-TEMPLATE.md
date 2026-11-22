## LLM wiki

Purpose: <subject and purpose>

Wiki root: <path to the wiki root, resolved relative to this instruction file>. All paths below are relative to the wiki root, regardless of the session's current directory.

Privacy: <agreed rules for storing, tracking, and sharing raw sources, generated pages, and log entries>. Apply these rules before ingesting, filing, or recording an operation; ask the user when the status of a source is unclear.

Format: `FORMAT.md` is the strict format of every file under `wiki/` and every capture and correction record in `raw/`, and the naming of all raw files: names, frontmatter, sections, citations, captures, corrections, the index, and the log. Read it before creating, editing, or linting any of them, and keep each file conforming.

This wiki is a persistent synthesis of the sources, maintained by the agent and read by the user. The user curates sources, guides emphasis, and asks questions; the agent maintains the pages and their connections. For any request to ingest a source, query this subject, file an answer, correct a source, or lint the wiki, follow the corresponding operation below.

### Layers

- `raw/`: curated source documents, the evidence behind the wiki. Read them and leave them unchanged; a wrong or stale passage gets a correction record. Copy new sources here under the name `FORMAT.md` gives, without overwriting an existing source. Sources can be mistaken or disagree.
- `wiki/`: agent-maintained Markdown: source summaries in `sources/`, entity pages in `entities/`, concepts in `concepts/`, and comparisons or other synthesis in `comparisons/`. Update existing pages and their cross-references as knowledge changes.
- This section and `FORMAT.md`: the workflows and the schema for maintaining the wiki. Adapt them together with the user as the wiki evolves.

Attribute claims to their sources and mark inference, uncertainty, and disputes with the labels in `FORMAT.md`. Preserve disagreements and their provenance instead of silently choosing a winner. Use the source date when relevant, rather than treating ingestion order as evidence of recency.

### Index and log

`wiki/index.md` is the content catalog, listing every content page. Update it when pages are added or changed. Read it first when navigating the wiki.

`wiki/log.md` is the chronological, append-only record of ingests, queries, corrections, and lint passes. Add each entry at the end, noting what happened and which pages changed.

### Ingest

1. If the user-selected source is already in `raw/`, use it in place, renaming it to its source slug if needed; if it is a file elsewhere, copy it there under its source slug; if it is content without a file of its own (a web page, an email, pasted text), write it as a capture in the format `FORMAT.md` gives. Never overwrite another source. Preserve its content and record its origin and date when available in the source summary, subject to the privacy rules. Distinguish file timestamps from a source's actual date. Read it; if it cannot be read fully, report the limitation rather than pretending it was processed. Discuss key takeaways and emphasis with the user.
2. Write a source summary in `wiki/sources/`, linked to the raw source. Find existing relevant pages via the index and search. Create or update entity and concept pages, add cross-links, and integrate the evidence into any affected summaries and synthesis. Cite the source at the relevant claims.
3. Flag contradictions, stale claims, and unresolved questions with their sources. Where the new source shows a passage of an earlier source to be wrong or stale, propose a correction and run Correct if the user agrees; otherwise record it as a disagreement. Retain meaningful earlier evidence when later evidence changes the synthesis. Update the index and append an ingest entry to the log listing the source and pages touched.

Ingest one source at a time with the user by default; batch only when requested. Done when the source is represented in the wiki, affected existing pages and links are updated, and the index and log reflect the ingest.

### Query

1. Read the index, then the relevant wiki pages. Consult raw sources when needed to verify claims or fill gaps. Answer the user's question with citations to the supporting pages and sources, distinguishing gaps and uncertainty from supported conclusions.
2. Append a query entry to the log. If the answer contains a useful comparison, analysis, or connection, offer to file it as a page or an update to an existing page.
3. Before filing, trace every factual claim in the proposed page to its raw sources and verify that they support it. Cite those sources at the claims and distinguish inferences, disagreements, and gaps. When a source cannot be checked or a claim is unsupported, tell the user and label it unverified or leave it out.
4. Show the proposed page or update to the user and ask whether it is correct. Incorporate their corrections, verify any changed claims against the raw sources, and show the revised proposal for approval. If a correction lacks supporting evidence, ask for a source or label it as the user's unverified observation; do not present it as a verified source claim. Write only the approved version, update its links and the index, and append a query entry recording the filing. If the user declines, leave the content pages unchanged.

Done when the answer is traceable to evidence, gaps are named, and any filing has been checked, reviewed, approved, and integrated.

### Correct

1. Locate the passage in the raw file, quote it with its locator, and confirm with the user what is wrong, the kind of correction, and its basis.
2. If the basis is a source not yet in the wiki, ingest it first. If the basis is the user's word alone, record their statement verbatim.
3. Write the correction record in `raw/` as `FORMAT.md` gives.
4. Find every page whose footnotes cite the corrected source at that locator. Propose the rewritten claims, using the `**Corrected:**` label or dated stale values, show them to the user, and write the approved version. Pages resting on a `user` basis become `contested`.
5. Update the corrected source summary's `corrected_by`, `## Key claims`, and `## Corrections`, update the index entries of changed pages, and append a correct entry to the log listing the record and pages touched.

Done when the record exists, every claim citing the corrected passage is rewritten or labelled, and the summary, index, and log reflect the correction.

### Lint

Run the mechanical checks in `FORMAT.md`, then inspect the index and wiki for contradictions, stale or superseded claims, orphan pages, missing or broken cross-references, important concepts without pages, and gaps worth investigating. Check claims against their sources where needed. Report findings with affected pages and propose repairs or sources to investigate. Make agreed repairs, preserve the provenance of changes, update the index as needed, and append a lint entry to the log.

Done when the findings and any agreed repairs are recorded, with unresolved gaps made visible to the user.
