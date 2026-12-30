# Video genre and theme skills

Prepared 2026-12-30 for BytesStudio agents and content creators. Use these guides
to turn a chosen video theme into a specific, original plan, then use the existing
production workflow to create the requested artifact. The working audience is
broad YouTube/short-form viewers; a particular project can set its own language,
market, age group and channel.

## Installed additions

| Guide | Origin and role | Runtime status |
| --- | --- | --- |
| [video-genre-director](../.agents/skills/video-genre-director/SKILL.md) | Original BytesStudio router and ten conditional video-family playbooks. | Instruction-only; reuses the installed production skills and stack. |
| [genre-craft](../.agents/skills/genre-craft/SKILL.md) | Downloaded from `danjdewhurst/story-skills`, commit `f2afa9ad560096634831d56f9bedbab21bc65b02`, MIT, copyright 2026 Daniel Dewhurst. | Eleven upstream Markdown files; no Story CLI, package, provider, model or hook installed. |

The downloaded guide adds deeper fiction techniques for mystery, romance,
thrillers, horror, MG/YA, science fiction, fantasy, historical fiction, comedy and
episodic stories. Those ten literary genres are distinct from the ten practical
video families below. Use its [local adapter](../.agents/skills/genre-craft/references/bytesstudio-video-adapter.md)
to translate prose assumptions into screen beats and existing project records.

## Ten ready-to-use families

These are recommended production priorities, not a comparable global popularity
ranking. The [research report](video-genres-research.md) records primary platform
sources, dates, regions, measurement periods and limitations.

| # | Family | Example request |
| --- | --- | --- |
| 1 | Education and how-to | "Use video-genre-director to explain a queue bottleneck with simple moving tokens in 45 seconds." |
| 2 | Comedy and relatable skits | "Plan a silent 30-second sketch about an original robot librarian and a squeaky chair." |
| 3 | Original character stories/microdrama | "Create an original short where a repair robot spends its last charge helping a stranded light." |
| 4 | Horror and fictional mystery | "Outline a one-minute suspense story in an original elevator setting, planting the clue before its reveal." |
| 5 | Science/history mini-documentary | "Storyboard an evidence-led explanation from this source packet; label reconstruction and uncertainty." |
| 6 | Gaming concepts, strategy and lore | "Explain risk and reward using an original toy-game diagram; do not imply real gameplay footage." |
| 7 | Technology/product demonstrations | "Use this verified build and sample data to show one feature, including its limits." |
| 8 | Food/cooking and culture | "Turn my tested soup recipe into an animated process storyboard, preserving quantities and time skips." |
| 9 | Travel, places and culture | "Plan a map-led story from these local sources; distinguish an illustrated journey from a real visit." |
| 10 | Satisfying processes/ASMR | "Plan a 15-second mosaic-sorting loop; list optional Foley separately and inspect the planned seam." |

The request controls the stage. "Plan" or "storyboard" does not authorize an
unsolicited full render. A request to create a video uses the standing complete
local workflow. Keep original project characters, branding, visual medium and
timing. Fiction and awareness content do not need a sales CTA. A popular named
franchise, creator or song is research context, not an asset license.

## How the guides connect

Select the family's reference from `video-genre-director`; do not load every
playbook by default. Reuse the [brief](../.agents/templates/content-brief.md),
selected [brand context](../.agents/brand/README.md) and material claim/asset
evidence. The director supplies distinctive beats and review criteria; existing
storytelling, acting, camera, motion, audio and caption skills handle execution.

For deeper fiction, read only the relevant `genre-craft` reference after its
adapter. Its optional Story CLI, manuscript scaffolding, missing companion
skills and source-root development commands remain inactive. No source-root
`AGENTS.md`, plugin manifest, package or release workflow was imported.

## Provenance and preservation

The installed official skill-installer downloaded the selected skill at its
fixed commit into `working/genre-skills-review-20261230/upstream/`. The review
verified eleven regular Markdown files, their hashes and the pinned root MIT
license before copying them into the project. A normal approved file operation
completed the copy after the restricted session denied writes to the protected
skill directory. No existing destination was overwritten.

The entrypoint has a prominent local scope note and an adapter link. Its optional
missing sibling-conventions link points to the pinned upstream source. The root
MIT notice is retained as `LICENSE.upstream.txt`; individual source and installed
hashes are recorded in [the extension lock](../config/video-genre-skills.lock.json)
and the downloaded skill's `_bytesstudio-source.json`. The original ten
upstream genre references are preserved byte-for-byte.

Source review: [pinned skill](https://github.com/danjdewhurst/story-skills/tree/f2afa9ad560096634831d56f9bedbab21bc65b02/skills/genre-craft),
[MIT license](https://github.com/danjdewhurst/story-skills/blob/f2afa9ad560096634831d56f9bedbab21bc65b02/LICENSE).
Broader media collections duplicated existing tools; candidates without verified
reuse rights or with platform-specific subscription/tool requirements were not
preferred. No runtime or application dependency was upgraded for these guides.

## Validation and limits

See the [genre evaluation record](../.agents/evals/video-genre-director.md) for
the actual structural and bounded behavior checks. A successful guide install
does not establish a successful render, synchronized audio, accessible output,
audience improvement or monetization. The existing production QA remains
required for an actual video. Recheck topic-specific demand using
[content-performance research](../.agents/skills/content-performance-research/SKILL.md)
when the user asks what is popular now.

The new guides will be available for normal skill discovery on the next user
turn. They are also directly reachable through the current content instructions.
