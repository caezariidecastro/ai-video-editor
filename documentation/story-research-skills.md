# Storytelling and current-content research skills

Sources and popularity were checked on 29 December 2026. Selection weighs the actual instructions, relevance to video, permissions, available tools, licensing and repository popularity. Repository stars are not an individual skill's rating or proof that it will increase views.

| Guide | Use | Source |
| --- | --- | --- |
| `storytelling` | Narrative angle, causal beats, pacing, conversational scripts and earned endings | [artemnovitckii/content-skills](https://github.com/artemnovitckii/content-skills), 292 repository stars |
| `viral-hooks` | Clear, relevant opening lines; hook audits; title/opening promise alignment | Same source, 292 repository stars |
| `last30days` v5.1.2 | Recent cross-source topic research and supported discovery workflows | [mvanhorn/last30days-skill](https://github.com/mvanhorn/last30days-skill), 88,581 repository stars |
| `content-performance-research` | Dated video-demand research, view comparisons, measured momentum, channel baselines, evidence tables and original topic recommendations | Original BytesStudio guide, created with the installed skill-creator guidance; no GitHub popularity claim |

The first two are focused video-writing guides and need no added runtime. The more popular `last30days` supplies a substantial research engine; its source-specific coverage depends on available tools, credentials and source health. The local guide connects research evidence to our storytelling and production workflow without pretending that every platform is configured.

## Selection and source identity

- `artemnovitckii/content-skills`: commit `1c6e909c975b15d80f6ffcb0e2b60904b7da6656`, MIT; selected only `storytelling` and its required hook companion. Existing copywriting, social and content-strategy skills remain intact.
- `mvanhorn/last30days-skill`: commit `d95277f2d684b4004383158cd71772e82dfd5cdb`, MIT; installed `skills/last30days` with its references, engine and bundled library. No plugin hooks or account setup are activated.
- Each source archive and installed file is hashed in `config/story-research-skills.lock.json`; original source bytes, metadata and review records are under `reports/skills-install/20261229-story-research/`.

Other reviewed candidates include `yaxeen/storytelling-skills` (81 stars, useful long-form/retention recipes), `xcrrr/claude-skills` (6 stars), and TubeLabHQ's YouTube research collection (1,861 stars). TubeLab's `trend-report` requires its MCP service, which is not connected here; it was not installed as though that service were available. Broad collections from alirezarezvani and sickn33 have higher repository counts but were not preferred merely for aggregate popularity. The specialized video-writing source was a stronger fit for this addition. Candidates with unclear license metadata or unrelated emphasis were not selected. Full observed metadata is in `research.json`.

## Current capability and limits

Use the installed PowerShell 7 and Python 3.13.18 at `C:/Users/Admin/AppData/Roaming/uv/python/cpython-3.13-windows-x86_64-none/python.exe` for last30days; it requires Python 3.12+. Preserve the existing Python 3.11.9 installation for its established workflows. No new interpreter, browser, package, model, service account or provider is installed.

The host's native web search can inspect current public sources. last30days has source-specific routes, including keyless routes, but its authenticated YouTube/X/TikTok/Instagram coverage has not been verified by this installation. Do not read browser cookies, create accounts, install capture hooks, use paid providers or migrate memory configuration merely because its onboarding instructions suggest them. Relevant authorized credentials come selectively from `C:/Users/Admin/.config/.env`, with values kept out of logs and source control.

For high-view content, record the video URL, channel, title, upload time, observation time, format and observed view count. A lifetime view total is not evidence of current growth; measured views/hour needs two observations. A one-snapshot average since publication must be labeled as an estimate. Compare channel outliers using a real, comparable baseline rather than subscriber counts. Google Trends measures normalized search interest, not video views. Competitor retention, CTR and unique-viewer metrics cannot be inferred from public views.

The local guide cites [YouTube's public video API](https://developers.google.com/youtube/v3/docs/videos/list), [video statistics](https://developers.google.com/youtube/v3/docs/videos#statistics), [owner-authorized analytics](https://developers.google.com/youtube/reporting) and [Google Trends' data explanation](https://support.google.com/trends/answer/4365533?hl=en). Revalidate live data and fields when researching a concrete topic. A blocked or unconfigured source is unavailable, not evidence of zero demand.

## Validation and reruns

`validation.json` records discovery metadata, reference checks, per-file hashes and preservation of the 87 existing skills and protected software files. The 169 bundled Python files were parsed using existing Python 3.13 without executing their research operations. `smoke.json` records the separate engine startup/help check and its actual result. CLI startup is not an authenticated-source test, and no topic-specific trend report was generated by this installation.

The skill-creator's upstream quick validator requires PyYAML, which is absent in the existing Python environments. Explicit stdlib checks validate the new guide's skill name, frontmatter, JSON-quoted YAML description, reference links, lack of unfinished scaffold placeholders and file hashes. No validation dependency is installed solely for this guide.

From PowerShell 7, in any working directory:

```powershell
& 'C:\BytesStudio\scripts\setup\install-story-research-skills.ps1' -CheckOnly -Smoke
& 'C:\BytesStudio\scripts\setup\install-story-research-skills.ps1' # repeat installation reuses verified guides
```

Useful requests after the next user turn:

- "Research this week's Philippine tech topics for YouTube. Show recent high-view examples with dates and source links, then propose original animated-video ideas."
- "Use storytelling and viral-hooks to turn the strongest supported idea into a 60-second script for ITManPH."
- "Compare these channels' recent uploads using their actual views and a documented baseline. State which metrics are unavailable."

The four additions bring the project catalog from 87 to 91 skills. Installation and preservation checks passed: all 2,773 existing skill files and ten protected software/configuration records are unchanged. A second installation from `C:\` installed zero upstream skills. last30days startup/help passed with exit code 0 using the existing Python 3.13.18. Authenticated source coverage remains untested; no topic-specific live trend report was generated. Historical batches retain their original totals.
