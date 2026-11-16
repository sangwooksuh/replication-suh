# Data provenance

`global_sites_trackers_panel_balanced.rds` is an unchanged copy of the authors' processed main-analysis panel, obtained from the local checkout of:

https://github.com/karlolukic/impact-of-GDPR-on-online-tracking

- Original path: `01_data/global_sites_trackers_panel_balanced.rds`
- Author repository commit: `4f0cf0068a05cfe96fe71320e4ee606c07a36db9` (2025-03-16)
- Copied into this project: 2026-11-16
- SHA-256: `8a9dfbac9646ba5938a4b9e1d8a247d63f52da813adde08424bbfebf9ee9e581`
- Dimensions: 9,408 publisher-month observations and 86 variables
- Sample: 294 publishers (67 treated, 227 controls), May 2017–December 2019
- Unit: one publisher in one calendar month

The file is processed data, not original browsing records or original source releases. The panel merges WhoTracks.me tracker data with publisher classification information and tracker privacy classifications. The supplied publisher selection and classifications are retained. The Rmd creates only short treatment-variable aliases and their interaction; it does not reconstruct the original source-data pipeline.

The authors' sample construction retains 354 publishers present in both balanced global and EU/US samples, then excludes 60 controls based on pre-treatment trends. Their released analysis script does not implement the complete exclusion rule. No additional exclusions are made here. The single government publisher is omitted only as a separate Figure 5 subgroup, as in the authors' analysis.

## Variables used

| Variable | Use |
| --- | --- |
| `site_id`, `site` | Publisher identifier and domain |
| `period_id`, `ym` | Month identifier and YYYY-MM label |
| `is_treated_target_audience` | Supplied EU treatment assignment, combining target audience and top-level domain |
| `post_GDPR` | 1 from May 2018, 0 before |
| `n_trackers` | Total tracker count; Table 9 outcome |
| `n_trackers_broadly_essential`, `n_trackers_broadly_non_essential` | Tracker counts by necessity |
| `n_trackers_privacy_friendly_site_analytics` | Privacy-friendly analytics trackers |
| `n_trackers_essential` | Tags, error reports, and performance trackers; distinct from broadly essential |
| `n_trackers_consent`, `n_trackers_cdn`, `n_trackers_hosting` | Consent, content delivery, and hosting counts |
| `n_trackers_advertising`, `n_trackers_site_analytics` | Advertising and analytics counts; use `site_analytics` for Figure 5, not the older `analytics` variable |
| `n_trackers_social_media`, `n_trackers_comments` | Social media and comment counts |
| `n_trackers_audio_video_player`, `n_trackers_misc` | Audio/video and miscellaneous counts |
| `n_trackers_customer_interaction`, `n_trackers_unknown` | Customer interaction and unknown-purpose counts |
| `n_trackers_do_not_collect_or_share_pii` | Trackers classified as not collecting or sharing personal information |
| `n_trackers_collect_does_not_share_pii` | Trackers collecting but not sharing personal information |
| `n_trackers_collect_and_share_pii` | Trackers collecting and sharing personal information |
| `n_trackers_unknown_pii` | Unknown personal-information practices |
| `publisher_industry` | News/non-news subgroup |
| `site_category` | Specific publisher-type subgroup |
| `n_trackers_from_high_market_share_providers_pre_post_GDPR` | Trackers from high-market-share providers, using supplied pre/post classifications |
| `n_trackers_from_low_market_share_providers_pre_post_GDPR` | Trackers from low-market-share providers, using supplied pre/post classifications |

All outcome variables are counts, not logs or shares. The full 86-column source file is preserved to retain its provenance. The Table 9/Figure 5 analysis uses this file alone. The identification diagnostics additionally use the location-specific panel described below. The remaining six authors' RDS files and full proprietary SimilarWeb source data are not needed.

Please cite Miller, Lukic, and Skiera (2026) and their replication repository when using this data. No separate data license is asserted by this project.


## Location-specific panel for the SUTVA diagnostics

`eu_us_sites_trackers_panel.rds` is an unchanged copy of `01_data/eu_us_sites_trackers_panel.rds` from the same author commit listed above, copied on 2026-11-16.

- SHA-256: `539cf23fed12f3b3fbb4894660fed4cc1f02621f13a7ccac01f7c7173dbe62b9`
- Dimensions: 12,348 rows and 85 original variables
- 294 publishers, 588 publisher-user-location instances, 21 months
- Period: April 2018 through December 2019 (one pre-treatment month)
- `country`: user location, `eu` or `us`
- `target_audience`: supplied EU/non-EU publisher designation (66 EU, 228 non-EU)
- `site_instance_id`: publisher-user-location pair; this is the Table 19 fixed-effect and clustering unit
- `site_id`: original publisher identifier
- `is_treated_target_audience`: instance exposure, equal to one if the user is in the EU OR the publisher is EU-designated; unlike the main panel, it is not purely a publisher-level classification
- `n_trackers`: tracker count for that instance and month
- `post_GDPR`: one starting May 2018

The Rmd preserves the original publisher identifier as `publisher_id`, then aliases `site_instance_id` to `site_id` to reuse the transparent scalar DiD function with the correct Table 19 unit. No observations or original on-disk fields are changed.
