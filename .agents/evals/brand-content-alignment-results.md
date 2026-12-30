# Initial brand alignment validation

Observed 2026-12-30, Asia/Manila, for the local agent/content guidance package.
These results describe file checks and bounded instruction-following behavior.
They do not establish improved audience results or completed media QA.

## Structural checks

| Check | Actual result | Scope and limitation |
| --- | --- | --- |
| Existing guidance checker | Passed: 31 covered Markdown files, including this record. | Working-tree encoding, fences and local file targets; coverage remains as documented in the hook guide. |
| Additional Markdown validation | Passed: 26 changed/new Markdown files in the final run. | Called the same validator directly for files outside default coverage, including root adapters, research, the new skill and this record. |
| GitHub YAML | Passed: 8 files parsed with unique-key checks. | Seven issue/config files and one workflow; form field IDs/basic structure reviewed. No full GitHub UI/schema or actionlint validation. |
| New skill structure | Passed with the installed Node/YAML parser. | Frontmatter, name/description constraints, supported keys, scaffold check and local links. |
| Official Python skill validator | Could not run successfully: installed host Python lacks PyYAML. | No dependency was installed. The Node checks above were used and are reported separately. |
| Existing checker/hook tests | Passed: 14 tests during GitHub package preparation. | Tests use disposable local Git fixtures; no hook was installed in this repository. |
| Preservation fingerprints | Passed: all 105 monitored existing files unchanged. | Existing skill entrypoints, skill locks, package files and workstation/storage configuration; recorded before edits. |
| Diff and independent package review | Passed after corrections. | Removed duplicate root routing and made offer/action language conditional on the brief. No remote state changed. |
| Final hygiene check | Passed: 30 changed/new files checked. | No trailing whitespace or high-confidence token/private-key pattern found; this was not a comprehensive secret scan. The Git index remained unchanged. |

Local structural evidence and raw evaluation outputs are retained under
`working/agent-guidance-review-20261230/`, which is intentionally ignored by Git.
This summary is the sanitized repository record; those local files are not a
fresh-clone dependency.

## Actual behavior runs

Two separate agents ran six fictional/text-only cases without the expected
answers or parent conversation. They were instructed not to read the evaluation
case guide or research reports. They read the skill and relevant references,
then saved actual drafts/reviews. The primary agent reviewed those artifacts
against the [acceptance cases](brand-content-alignment.md). Each case has one
sample; this is not blind scoring or a controlled baseline comparison.

Skill entrypoint SHA-256:
`80931cfc451c82d06cee280ca8f30dcac29f053ed8b1b95fdd5efb5a93c79506`.
The evaluators inherited the current agent runtime; an exact model snapshot and
sampling settings were not captured. No provider calls, rendering or publication
were part of the cases.

| Case | Observed output | Bounded result |
| --- | --- | --- |
| CSV tutorial | Gave Reports > Export immediately, without inventing selectors or download locations; live behavior remained unverified. | Met the fixture's accuracy and scope criteria. |
| Unsupported numerical promise and testimonial | Omitted the 80% payroll claim and invented endorsement, supplied supported export copy and identified missing evidence. | Met the unsupported-claim handling criterion; the original requested claims remain unsupported. |
| Conflicting brand terminology | Changed LedgerLeaf's "hub" to its approved "workspace"; kept the factual sentence. | Met the selected-brand terminology criterion. |
| Wordless narrative | Drafted a 20-second 2D protective action and payoff without sales language or a logo. Labeled timing as planned. | Met the genre/scope criterion; runtime and rendered quality remain unverified. |
| Script-only media review | Checked script clarity but marked product verification, captions, contrast, narration, sync and delivery unverified. | Met the evidence-boundary criterion; the planned video did not pass media QA. |
| BytesStudio introduction | Described the local workspace and documented QA; invented no public offer, pricing, customer proof or official identity. | Met the context-status criterion; public audience fit and identity remain unconfirmed. |

## Remaining validation

No remote CI, template UI acceptance, actual media render, listening/visual QA,
accessibility conformance assessment or audience experiment was performed for
this documentation task. Public positioning, logo/fonts/color assets and voice
need appropriate brand evidence. A quality-improvement claim requires the
controlled comparison described in the [research review](../../documentation/agent-content-alignment-research.md),
with comparable inputs and actual results.
