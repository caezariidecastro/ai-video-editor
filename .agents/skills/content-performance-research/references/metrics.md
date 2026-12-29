# Video performance: measures and limits

## Capture before ranking

Keep each video's source URL/ID, channel, publication timestamp, observation timestamp, duration, format, view count and precision (exact/rounded/snippet). Preserve geography/language scope where the source actually supplies it. A researcher's location or a channel's declared country is not proof of the viewers' locations.

Public views are not unique viewers. Platform definitions and short/long-form view accounting can differ. Compare within a platform and format rather than adding or directly ranking incompatible counts.

## Three different questions

| Question | Suitable measure | Limitation |
| --- | --- | --- |
| What has a large audience count? | Views observed at a stated time | May mostly reflect old consumption; views are not unique people |
| What is growing now? | `(views_t2 - views_t1) / elapsed_hours`, from two dated observations | Requires comparable snapshots; counter revisions may produce a negative change |
| What beat a channel's normal performance? | Winner views divided by a documented median of comparable uploads at matched ages | Requires a real baseline; ratio alone does not explain cause |

With one snapshot, `views / hours_since_publication` is an average since publication, not current views/hour. Label it as an estimate; use a minimum-age rule appropriate to the dataset to avoid ranking a few-minute-old upload on unstable rates. Do not substitute subscriber count for a channel-video baseline. When only differently aged baseline videos exist, describe the bias rather than presenting the ratio as age-matched.

Likes/comments per view are optional public-engagement indicators, not retention, satisfaction or evidence of organic distribution. Give the sample size and avoid causal claims. Separate Shorts, long videos and streams; do not identify a video as a Short from duration alone when the source does not confirm its format.

## Source access

- [YouTube videos.list](https://developers.google.com/youtube/v3/docs/videos/list) supports public video metadata/statistics queries with an API key and region/category `mostPopular` charts. A chart is its source-defined selection, not a complete niche inventory. Verify the current API contract before calling it.
- [YouTube video resource/statistics](https://developers.google.com/youtube/v3/docs/videos#statistics) defines available counts. Private/owner-only data are not public competitor metrics.
- [YouTube Analytics authorization](https://developers.google.com/youtube/analytics/guides/authorization) governs authorized analytics access. Retention, impressions/CTR and unique-viewer claims need the appropriate owner-access dataset or export, not an inference from public pages.
- [Google Trends data FAQ](https://support.google.com/trends/answer/4365533?hl=en) explains sampling, normalization and the 0–100 index. Interest depends on query, location, time range and search type. Report those settings.
- [TikTok Creative Center](https://ads.tiktok.com/business/creativecenter/inspiration/popular/hashtag/pc/en) can supply publicly visible trend signals; fields and regional coverage may vary. Do not assume unrestricted access or equivalence with all-platform viewer counts.

Review dates and live fields when using these sources. If an API key, data connection or page is unavailable, say which source could not be checked and continue with the supported evidence. For a task that requires credentials, selectively load only the relevant authorized entry from `C:/Users/Admin/.config/.env`; keep values out of chat, reports and repository files. Account access is not authorization for paid credits.

## Evidence handoff

A useful table has `video_url`, `channel`, `title`, `published_at`, `observed_at`, `format`, `duration_seconds`, `views`, `count_precision`, `source_url`, and optional `previous_observed_at`, `previous_views`, `measured_views_per_hour`, `channel_baseline_method`, `outlier_ratio`, `coverage_notes`.

Keep raw counts apart from estimates. Rank only supported opportunities and explain confidence. A measured trend is a selection signal; producing a video on it does not guarantee reach.
