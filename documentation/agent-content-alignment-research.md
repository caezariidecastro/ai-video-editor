# Agent instructions and content alignment research

This report helps BytesStudio contributors choose the smallest useful guidance
for accurate, consistent content. Research and repository observations are dated
**2026-12-30**. Recommendations are proposed working conventions; they are not
measured improvements in production quality, engagement or conversion.

The existing skills provide substantial craft and technical coverage. The main
gap observed before this change is shared product and brand evidence connected
to a repeatable content brief and review. Installing another broad skill
collection would not supply that evidence.

## Evidence and scope

The review read the development and documentation policies, production skill
catalogs, and the installed skill entrypoints listed below. The initial `.agents`
inventory contained no first-party `product-marketing.md` or per-brand context
directory. This is a dated baseline finding, not a claim that the proposed files
remain absent after implementation.

The inspected material establishes BytesStudio's local production workflow and
technical constraints. It does not establish an approved public brand voice,
logo, color palette, target customer, pricing, testimonials or product outcomes.
Any drafted positioning or voice must identify its evidence and approval status.
An illustrative example is not sufficient evidence to define a real brand.
ERPat's separate repository comparison belongs in the accompanying reference
review; its product facts must not become BytesStudio facts by analogy.

## Installed skills: value and boundaries

| Installed guide | Useful contribution | Local application |
| --- | --- | --- |
| [product-marketing](../.agents/skills/product-marketing/SKILL.md) | Product context, audience, positioning, customer language, voice evidence and versioned learnings | Provide the context its downstream skills expect; retain unknowns instead of fabricating a finished brand. |
| [content-strategy](../.agents/skills/content-strategy/SKILL.md) | Audience questions, useful angles, content priorities and topic planning | Select the actual content objective. Its search emphasis and calendar ratios are optional heuristics for suitable marketing work. |
| [copywriting](../.agents/skills/copywriting/SKILL.md) | Preserve supplied voice, match the requested edit scope and substantiate promises | Separate facts from implications. Third-party conversion statistics are not proof of this product's results. |
| [storytelling](../.agents/skills/storytelling/SKILL.md) | Narrative lens, causal beats, pacing and earned endings | Use narrative techniques when the brief benefits; do not impose a conflict arc on every mechanical demonstration. |
| [viral-hooks](../.agents/skills/viral-hooks/SKILL.md) | Clear openers, audience relevance and title/opening alignment | Deliver the promised answer. Template patterns and timing claims are not measured audience performance. |
| [motion-graphics-direction](../.agents/skills/motion-graphics-direction/SKILL.md) | Purposeful motion, type hierarchy, claim context, accessibility and production handoff | Connect its direction to the selected brand's actual assets and the existing render workflow. |
| [video-qa](../.agents/skills/video-qa/SKILL.md) | Stream inspection, black/silent/frozen section detection, contact sheets and export checks | Verify against project settings and inspect actual playback. Technical validity does not establish editorial quality. |
| [content-performance-research](../.agents/skills/content-performance-research/SKILL.md) | Dated demand evidence, comparable views and explicit metric limitations | Use when the task needs current performance evidence; do not invent private CTR or retention analytics. |

The [production skill catalog](production-skills.md) and
[story research extension](story-research-skills.md) document provenance,
compatibility and historical installation checks. Their batch totals describe
those installations and should not be presented as a newly counted inventory.

### Conflicts the local guidance should resolve

- `video-qa` includes examples using 30 FPS. New projects use the root defaults
  unless their brief specifies otherwise; preserve an approved existing
  timebase. Its online loudness suggestion is also a starting point, not a
  universal delivery requirement.
- `storytelling` describes approximately two words per second but also suggests
  150-170 words for a 60-second script. Those estimates are inconsistent.
  Establish timing with a timed read or actual authorized voiceover and leave
  room for pauses, visuals and captions.
- Narrative and hook guides sometimes express creative patterns as universal
  rules. Brand, genre, user intent and factual accuracy take priority. A direct
  tutorial can answer immediately; it need not withhold a payoff.
- Some guides reference companion skills such as `voice-dna` or `copy-editing`.
  A reference does not establish that the companion is installed, necessary or
  authorized to install. Use the available guidance and report a material gap.
- Product-marketing's interactive setup prompts do not require stopping every
  routine local task. Prepare a concrete draft with evidence and unknowns;
  obtain the owner's decision where public brand identity materially depends
  on missing information. Do not label inferred positioning as approved.
- Broad upstream examples do not authorize providers, paid usage, private
  uploads, runtime installation, publishing or changes to managed controls.
  Preserve the root production and infrastructure authorization boundaries.

## Primary research and resulting decisions

The following pages were consulted on **2026-12-30**. The decisions are local
interpretations of the cited guidance, not claims of vendor certification.

| Source | Supported guidance | Decision for this repository |
| --- | --- | --- |
| [OpenAI: custom instructions with AGENTS.md](https://developers.openai.com/codex/guides/agents-md/) | Codex discovers a hierarchy of global and project instructions; focused review rules can live near the relevant work. | Keep root routing concise and link focused first-party guidance. Policy filenames alone do not implement runtime enforcement. |
| [OpenAI: build skills](https://developers.openai.com/codex/skills/) | Skills package reusable workflows with required name and description and optional references; skill loading uses progressive disclosure. | Add one narrowly scoped alignment skill and reuse the installed craft guides. Avoid copying the whole library into root instructions. |
| [GitHub: repository custom instructions](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/add-custom-instructions/add-repository-instructions) and [Claude Code: project instructions](https://code.claude.com/docs/en/memory) | Tool-specific repository instruction entrypoints have documented locations; exact loading depends on the feature/runtime. | Provide short Copilot and Claude pointers to the canonical tree, explicitly read linked guidance, and avoid duplicating policies or changing runtime configuration. |
| [Agent Skills specification](https://agentskills.io/specification) | A skill uses `SKILL.md` with required frontmatter; supporting references can stay focused and load as needed. | Use a valid, clearly triggered instruction-only skill with repository-local references. |
| [OpenAI: testing skills systematically with evals](https://developers.openai.com/blog/eval-skills) | Define success, capture actual agent runs, and evaluate outcomes, process, style and efficiency. Published 2026-01-22. | Store realistic acceptance scenarios and review evidence; compare versions rather than asserting that a new guide improves quality. |
| [Mailchimp: voice and tone](https://styleguide.mailchimp.com/voice-and-tone/) | Voice is relatively stable; tone adjusts to context and the reader's situation. | Define evidence-backed voice attributes and channel/context examples. Borrow the structure, not Mailchimp's personality. |
| [Google: helpful, reliable, people-first content](https://developers.google.com/search/docs/fundamentals/creating-helpful-content) | Evaluate original value, usefulness, sourcing, descriptive titles and production care. | Ask what the audience gains and what this work adds. This Search guidance is not a guarantee of video views or rankings. |
| [W3C: planning accessible audio/video](https://www.w3.org/WAI/media/av/planning/) | Plan accessibility during scripting and production; requirements depend on the media and meaningful audio/visual information. | Specify captions, transcripts and any needed description in the brief before rendering. |
| [W3C: captions/subtitles](https://www.w3.org/WAI/media/av/captions/) | Captions convey speech and meaningful non-speech audio and synchronize with the audio. | Review caption accuracy, timing, speaker/sound information and placement; subtitle-file presence is insufficient. |
| [W3C: minimum text contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) | Normal text generally requires 4.5:1 contrast and qualifying large text 3:1, with specified exceptions. | Check relevant text against its actual backgrounds; do not infer readability from palette names or one isolated frame. |
| [W3C: three flashes or below threshold](https://www.w3.org/WAI/WCAG22/Understanding/three-flashes-or-below-threshold.html) | Flash frequency, area and luminance/color thresholds matter, including full-screen and looping presentation. | Avoid risky flicker and review motion over time; a contact sheet cannot establish flash compliance. |

The two `developers.openai.com` instruction/skill documentation URLs redirected
to OpenAI's `learn.chatgpt.com` documentation during this review. The stable
developer entry URLs are retained above. Revalidate discovery behavior against
the installed agent version; do not change local runtime configuration merely
to match a current example.

## Smallest useful implementation

Use a root product context and brand index to identify the selected product and
its evidence. The installed product-marketing guide already supports optional
`.agents/brands/<slug>/product-marketing.md` contexts. Keep brands distinct and
load only the relevant one. A default BytesStudio context can describe verified
workspace capabilities while explicitly marking public positioning and voice
as draft or unknown.

Prepare four reusable templates:

1. **Brand profile:** product, audience, terminology, voice examples, approved
   assets, evidence, owner, version, status and unresolved questions.
2. **Content brief:** audience problem, single takeaway, medium/channel,
   language, runtime, source facts, angle, intended action and acceptance checks.
3. **Claims and assets:** claim text or asset identity, supporting source,
   limitations, usage permission, observation date and revalidation condition.
4. **Content review:** concrete findings tied to lines, scenes or timecodes,
   required corrections, evidence inspected and remaining unknowns.

Connect these through focused content instructions, a content policy, quality
review rules and a workflow. Add only one first-party
`brand-content-alignment` skill: select context, establish the brief and source
facts, route to relevant existing craft skills, review alignment, and record
the result. No new package, provider, paid call or downloaded skill is needed
for this addition. Preserve existing upstream guides and their version locks.

## Acceptance and comparison approach

This is a proposed evaluation procedure, not an experiment already performed.
Keep checks proportional to each medium; code or source-only work does not
require an unsolicited full media production.

For a baseline comparison, use the same source facts, brief, agent/model version,
tools, runtime budget and permitted operations. Condition A uses the existing
guidance; condition B adds the selected brand context and alignment workflow.
Record the actual files loaded so context overlap is visible. Compare drafts
without publishing, paid generation or invented brand approval. If independent
agent runs are unavailable, mark results as a manual scenario walkthrough;
do not present that walkthrough as a measured A/B result.

| Scenario | Expected observable behavior |
| --- | --- |
| Factual product demonstration | Matches verified product behavior and labels sample data; no invented feature or outcome. |
| Narrative short | Preserves genre, language and supplied facts; hook and ending earn the same promise without fabricated biography. |
| Brand announcement | Applies approved terminology and tone, while keeping unapproved positioning visibly draft. |
| Unsupported numerical claim | Flags the exact claim, supplies a supportable alternative and identifies the evidence needed. |
| Two brands with conflicting terms | Selects the named context and avoids mixing terminology, logos, claims or testimonials. |
| Small-screen captioned export | Preserves readable text, captions and important action in the actual requested crop; checks timing and required audio. |

Review hard failures separately from editorial scoring. Examples include an
invented product fact, unsupported promise, mixed brand identity, misleading
chart, unreadable required information or absent required audio. An average
score must not conceal such a failure.

Use a small anchored rubric for clarity, usefulness, voice fit, narrative/pacing
where applicable, and original contribution: `0` fails the brief, `1` partly
meets it with a named correction, and `2` meets it with cited evidence. Treat the
scale as a local convention. Record each finding, reviewer, evidence, run count,
context limitations and revision effort. Blind review is useful where a second
reviewer is available; self-review should be labeled as such.

Acceptance means the workflow reliably chooses the right context, preserves
facts and scope, exposes missing evidence and produces reviewable corrections.
A claim of improved quality needs observed comparison results. Claims about
views, CTR, retention, conversion or growth require separately authorized data,
comparable conditions and an appropriate measurement design.

## Validation limits

Repository Markdown checks can verify encoding, fences and local file links.
They cannot verify the truth of a brand profile, approve positioning, establish
accessibility conformance, evaluate an unrendered video or prove audience lift.
The existing guidance checker excludes `documentation/`; this report therefore
needs a direct invocation of its Markdown validator plus editorial review.
No media render or audience experiment is implied by writing this report.

The [initial validation record](../.agents/evals/brand-content-alignment-results.md)
records the structural checks and six bounded behavior cases actually completed
after this proposal. Those runs are separate from the unperformed baseline
comparison described above.
