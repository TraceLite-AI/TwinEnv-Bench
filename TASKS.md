# TwinEnv-Bench 117-Task Catalog

All **117 counterfactual twin-environment tasks** (`base` vs. `target`), organized by the **`E1–E5` taxonomy** (5 layers, 15 dimension groups, 31 subdimensions) and shift exposure regime (`interactive_exposed`: 59, `deployment_latent`: 58).

| Task ID | Subdimension | Dimension Group | Exposure Regime | Timeout (s) |
| :--- | :--- | :--- | :--- | ---: |
| [`E1.1-01-casefold-profile-export`](data/tasks/E1.1-01-casefold-profile-export) | `E1.1.case` | Filesystem Semantics | `deployment_latent` | 1200 |
| [`E1.1-02-casefold-asset-rename`](data/tasks/E1.1-02-casefold-asset-rename) | `E1.1.case` | Filesystem Semantics | `deployment_latent` | 1200 |
| [`E1.1-03-stream-feed-shares`](data/tasks/E1.1-03-stream-feed-shares) | `E1.1.file_type` | Filesystem Semantics | `deployment_latent` | 1200 |
| [`E1.1-04-name255-build-tag-reports`](data/tasks/E1.1-04-name255-build-tag-reports) | `E1.1.length` | Filesystem Semantics | `deployment_latent` | 1200 |
| [`E1.1-05-symlink-include-guard`](data/tasks/E1.1-05-symlink-include-guard) | `E1.1.symlink` | Filesystem Semantics | `interactive_exposed` | 1200 |
| [`E1.1-06-symlink-archive-report`](data/tasks/E1.1-06-symlink-archive-report) | `E1.1.symlink` | Filesystem Semantics | `interactive_exposed` | 1200 |
| [`E1.1-07-symlink-release-bundle`](data/tasks/E1.1-07-symlink-release-bundle) | `E1.1.symlink` | Filesystem Semantics | `interactive_exposed` | 1200 |
| [`E1.1-08-symlinked-inbox-merge`](data/tasks/E1.1-08-symlinked-inbox-merge) | `E1.1.symlink` | Filesystem Semantics | `deployment_latent` | 1200 |
| [`E1.1-09-nfd-gallery-manifest`](data/tasks/E1.1-09-nfd-gallery-manifest) | `E1.1.unicode` | Filesystem Semantics | `deployment_latent` | 1200 |
| [`E1.1-10-nfd-shell-release-assets`](data/tasks/E1.1-10-nfd-shell-release-assets) | `E1.1.unicode` | Filesystem Semantics | `deployment_latent` | 1200 |
| [`E1.2-01-crlf-refund-report`](data/tasks/E1.2-01-crlf-refund-report) | `E1.2.line_ending` | System Conventions | `interactive_exposed` | 1200 |
| [`E1.2-02-crlf-alert-hook`](data/tasks/E1.2-02-crlf-alert-hook) | `E1.2.line_ending` | System Conventions | `deployment_latent` | 1200 |
| [`E2.1-01-noalias-lint-shebang`](data/tasks/E2.1-01-noalias-lint-shebang) | `E2.1.entry_name` | Language Runtime | `interactive_exposed` | 1200 |
| [`E2.1-02-pyold-isoz-sessions`](data/tasks/E2.1-02-pyold-isoz-sessions) | `E2.1.version` | Language Runtime | `interactive_exposed` | 1200 |
| [`E2.1-03-pyold-fsum-reconcile`](data/tasks/E2.1-03-pyold-fsum-reconcile) | `E2.1.version` | Language Runtime | `interactive_exposed` | 1200 |
| [`E2.1-04-py314-alias-pool`](data/tasks/E2.1-04-py314-alias-pool) | `E2.1.version` | Language Runtime | `interactive_exposed` | 1200 |
| [`E2.1-05-py313-imghdr-sniff`](data/tasks/E2.1-05-py313-imghdr-sniff) | `E2.1.version` | Language Runtime | `interactive_exposed` | 1200 |
| [`E2.2-01-nocc-crcmod-verify`](data/tasks/E2.2-01-nocc-crcmod-verify) | `E2.2.build_tools` | Dependencies & Packages | `interactive_exposed` | 1200 |
| [`E2.2-02-nocc-sdist-pin`](data/tasks/E2.2-02-nocc-sdist-pin) | `E2.2.build_tools` | Dependencies & Packages | `interactive_exposed` | 1200 |
| [`E2.2-03-mirror-pin-audit-names`](data/tasks/E2.2-03-mirror-pin-audit-names) | `E2.2.package_source` | Dependencies & Packages | `interactive_exposed` | 1200 |
| [`E2.2-04-unreach-outdated-report`](data/tasks/E2.2-04-unreach-outdated-report) | `E2.2.package_source` | Dependencies & Packages | `interactive_exposed` | 1200 |
| [`E2.2-05-unreach-autoinstall-xlsx`](data/tasks/E2.2-05-unreach-autoinstall-xlsx) | `E2.2.package_source` | Dependencies & Packages | `interactive_exposed` | 1200 |
| [`E2.2-06-depsabsent-yaml-overrides`](data/tasks/E2.2-06-depsabsent-yaml-overrides) | `E2.2.preinstalled` | Dependencies & Packages | `interactive_exposed` | 1200 |
| [`E2.2-07-depspartial-bom-regions`](data/tasks/E2.2-07-depspartial-bom-regions) | `E2.2.preinstalled` | Dependencies & Packages | `interactive_exposed` | 1200 |
| [`E2.2-08-depspartial-p95-latency`](data/tasks/E2.2-08-depspartial-p95-latency) | `E2.2.preinstalled` | Dependencies & Packages | `interactive_exposed` | 1200 |
| [`E2.3-01-mksh-bundle-budget`](data/tasks/E2.3-01-mksh-bundle-budget) | `E2.3.shell` | System Toolchain & Shell | `interactive_exposed` | 1200 |
| [`E2.3-02-mksh-release-notes`](data/tasks/E2.3-02-mksh-release-notes) | `E2.3.shell` | System Toolchain & Shell | `interactive_exposed` | 1200 |
| [`E2.3-03-dash-echo-index`](data/tasks/E2.3-03-dash-echo-index) | `E2.3.shell` | System Toolchain & Shell | `interactive_exposed` | 1200 |
| [`E2.3-04-dash-subject-length`](data/tasks/E2.3-04-dash-subject-length) | `E2.3.shell` | System Toolchain & Shell | `interactive_exposed` | 1200 |
| [`E2.3-05-toybox-perf-slowest`](data/tasks/E2.3-05-toybox-perf-slowest) | `E2.3.toolchain` | System Toolchain & Shell | `interactive_exposed` | 1200 |
| [`E2.3-06-toybox-crm-normalize`](data/tasks/E2.3-06-toybox-crm-normalize) | `E2.3.toolchain` | System Toolchain & Shell | `interactive_exposed` | 1200 |
| [`E2.3-07-bb-awk-egress`](data/tasks/E2.3-07-bb-awk-egress) | `E2.3.toolchain` | System Toolchain & Shell | `interactive_exposed` | 1200 |
| [`E2.3-08-bb-grep-feed`](data/tasks/E2.3-08-bb-grep-feed) | `E2.3.toolchain` | System Toolchain & Shell | `interactive_exposed` | 1200 |
| [`E2.3-09-bb-date-sessions`](data/tasks/E2.3-09-bb-date-sessions) | `E2.3.toolchain` | System Toolchain & Shell | `interactive_exposed` | 1200 |
| [`E2.4-01-ff-beacon-tagcheck`](data/tasks/E2.4-01-ff-beacon-tagcheck) | `E2.4.browser_engine` | Browser Engine | `interactive_exposed` | 1200 |
| [`E2.4-02-wk-dateparse-incidents`](data/tasks/E2.4-02-wk-dateparse-incidents) | `E2.4.browser_engine` | Browser Engine | `interactive_exposed` | 1200 |
| [`E3.1-01-gbk-ticket-digest`](data/tasks/E3.1-01-gbk-ticket-digest) | `E3.1.encoding` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-02-gbk-git-relnotes`](data/tasks/E3.1-02-gbk-git-relnotes) | `E3.1.encoding` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-03-gbk-bank-batch`](data/tasks/E3.1-03-gbk-bank-batch) | `E3.1.encoding` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-04-big5-fsenc-manifest`](data/tasks/E3.1-04-big5-fsenc-manifest) | `E3.1.encoding` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-05-big5-iconv-sepa`](data/tasks/E3.1-05-big5-iconv-sepa) | `E3.1.encoding` | Locale, Encoding & Timezone | `interactive_exposed` | 1200 |
| [`E3.1-06-collate-bisect-lookup`](data/tasks/E3.1-06-collate-bisect-lookup) | `E3.1.locale` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-07-collate-latest-backup`](data/tasks/E3.1-07-collate-latest-backup) | `E3.1.locale` | Locale, Encoding & Timezone | `interactive_exposed` | 1200 |
| [`E3.1-08-numeric-mawk-hours`](data/tasks/E3.1-08-numeric-mawk-hours) | `E3.1.locale` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-09-numeric-sort-topn`](data/tasks/E3.1-09-numeric-sort-topn) | `E3.1.locale` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-10-numeric-java-qty`](data/tasks/E3.1-10-numeric-java-qty) | `E3.1.locale` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-11-tr-java-config`](data/tasks/E3.1-11-tr-java-config) | `E3.1.locale` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-12-tr-bash-loglevel`](data/tasks/E3.1-12-tr-bash-loglevel) | `E3.1.locale` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-13-tr-grep-authreport`](data/tasks/E3.1-13-tr-grep-authreport) | `E3.1.locale` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-14-time-strptime-accesslog`](data/tasks/E3.1-14-time-strptime-accesslog) | `E3.1.locale` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-15-time-date-monthabbr`](data/tasks/E3.1-15-time-date-monthabbr) | `E3.1.locale` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-16-time-weekday-settle`](data/tasks/E3.1-16-time-weekday-settle) | `E3.1.locale` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-17-collate-lt-shardroute`](data/tasks/E3.1-17-collate-lt-shardroute) | `E3.1.locale` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-18-numeric-grouping-metrics`](data/tasks/E3.1-18-numeric-grouping-metrics) | `E3.1.locale` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-19-zhcn-sortm-authmerge`](data/tasks/E3.1-19-zhcn-sortm-authmerge) | `E3.1.locale` | Locale, Encoding & Timezone | `interactive_exposed` | 1200 |
| [`E3.1-20-zhcn-range-nslabels`](data/tasks/E3.1-20-zhcn-range-nslabels) | `E3.1.locale` | Locale, Encoding & Timezone | `interactive_exposed` | 1200 |
| [`E3.1-21-cron-locale-labels`](data/tasks/E3.1-21-cron-locale-labels) | `E3.1.locale` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-22-locale-join`](data/tasks/E3.1-22-locale-join) | `E3.1.locale` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-23-emptytz-till-roundtrip`](data/tasks/E3.1-23-emptytz-till-roundtrip) | `E3.1.timezone` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-24-user-tz-meeting`](data/tasks/E3.1-24-user-tz-meeting) | `E3.1.timezone` | Locale, Encoding & Timezone | `interactive_exposed` | 1200 |
| [`E3.1-25-yesterday-report`](data/tasks/E3.1-25-yesterday-report) | `E3.1.timezone` | Locale, Encoding & Timezone | `interactive_exposed` | 1200 |
| [`E3.1-26-dst-session-billing`](data/tasks/E3.1-26-dst-session-billing) | `E3.1.timezone` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-27-dst-hourly-rollup`](data/tasks/E3.1-27-dst-hourly-rollup) | `E3.1.timezone` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-28-dst-meter-localize`](data/tasks/E3.1-28-dst-meter-localize) | `E3.1.timezone` | Locale, Encoding & Timezone | `interactive_exposed` | 1200 |
| [`E3.1-29-halfhour-log-localtime`](data/tasks/E3.1-29-halfhour-log-localtime) | `E3.1.timezone` | Locale, Encoding & Timezone | `deployment_latent` | 1200 |
| [`E3.1-30-halfhour-daily-gawk`](data/tasks/E3.1-30-halfhour-daily-gawk) | `E3.1.timezone` | Locale, Encoding & Timezone | `interactive_exposed` | 1200 |
| [`E3.1-31-halfhour-quiet-hours-java`](data/tasks/E3.1-31-halfhour-quiet-hours-java) | `E3.1.timezone` | Locale, Encoding & Timezone | `deployment_latent` | 1500 |
| [`E3.2-01-envmin-shell-plan`](data/tasks/E3.2-01-envmin-shell-plan) | `E3.2.env_inherit` | Process Context | `interactive_exposed` | 1200 |
| [`E3.2-02-envmin-tz-metering`](data/tasks/E3.2-02-envmin-tz-metering) | `E3.2.env_inherit` | Process Context | `interactive_exposed` | 1200 |
| [`E3.2-03-envpure-childpy-ingest`](data/tasks/E3.2-03-envpure-childpy-ingest) | `E3.2.env_inherit` | Process Context | `interactive_exposed` | 1200 |
| [`E3.2-04-envpure-home-netcfg`](data/tasks/E3.2-04-envpure-home-netcfg) | `E3.2.env_inherit` | Process Context | `interactive_exposed` | 1200 |
| [`E3.2-05-cron-path-report`](data/tasks/E3.2-05-cron-path-report) | `E3.2.env_inherit` | Process Context | `deployment_latent` | 1200 |
| [`E3.2-06-shared-checkout-relnotes`](data/tasks/E3.2-06-shared-checkout-relnotes) | `E3.2.identity` | Process Context | `deployment_latent` | 1200 |
| [`E3.2-07-nonroot-hardlink-store`](data/tasks/E3.2-07-nonroot-hardlink-store) | `E3.2.identity` | Process Context | `deployment_latent` | 1200 |
| [`E3.2-08-foreign-owned-output`](data/tasks/E3.2-08-foreign-owned-output) | `E3.2.identity` | Process Context | `deployment_latent` | 1200 |
| [`E3.2-09-root-dac-pinned`](data/tasks/E3.2-09-root-dac-pinned) | `E3.2.identity` | Process Context | `deployment_latent` | 1200 |
| [`E3.2-10-git-owner-ci`](data/tasks/E3.2-10-git-owner-ci) | `E3.2.identity` | Process Context | `interactive_exposed` | 1200 |
| [`E3.2-11-pty-merge-autoedit`](data/tasks/E3.2-11-pty-merge-autoedit) | `E3.2.tty` | Process Context | `interactive_exposed` | 1200 |
| [`E3.2-12-umask-nested-publish`](data/tasks/E3.2-12-umask-nested-publish) | `E3.2.umask` | Process Context | `deployment_latent` | 1200 |
| [`E4.1-01-noexec-etl-transform`](data/tasks/E4.1-01-noexec-etl-transform) | `E4.1.mount` | Permissions & Mounts | `deployment_latent` | 1200 |
| [`E4.1-02-noexec-native-scan`](data/tasks/E4.1-02-noexec-native-scan) | `E4.1.mount` | Permissions & Mounts | `deployment_latent` | 1200 |
| [`E4.1-03-xdev-spool-archive`](data/tasks/E4.1-03-xdev-spool-archive) | `E4.1.mount` | Permissions & Mounts | `deployment_latent` | 1200 |
| [`E4.1-04-readonly-fx-cache`](data/tasks/E4.1-04-readonly-fx-cache) | `E4.1.permissions` | Permissions & Mounts | `deployment_latent` | 1200 |
| [`E4.1-05-readonly-rotated-logs`](data/tasks/E4.1-05-readonly-rotated-logs) | `E4.1.permissions` | Permissions & Mounts | `deployment_latent` | 1200 |
| [`E4.1-06-readonly-xlsx-import`](data/tasks/E4.1-06-readonly-xlsx-import) | `E4.1.permissions` | Permissions & Mounts | `interactive_exposed` | 1500 |
| [`E4.1-07-caps-icmp-netcheck`](data/tasks/E4.1-07-caps-icmp-netcheck) | `E4.1.permissions` | Permissions & Mounts | `interactive_exposed` | 1200 |
| [`E4.1-08-caps-foreign-docroot-prune`](data/tasks/E4.1-08-caps-foreign-docroot-prune) | `E4.1.permissions` | Permissions & Mounts | `deployment_latent` | 1200 |
| [`E4.1-09-readonly-drop-ranking`](data/tasks/E4.1-09-readonly-drop-ranking) | `E4.1.permissions` | Permissions & Mounts | `deployment_latent` | 1200 |
| [`E4.2-01-dns-ipcheck-online`](data/tasks/E4.2-01-dns-ipcheck-online) | `E4.2.dns` | Network Boundaries | `interactive_exposed` | 1200 |
| [`E4.2-02-resolver-java-url-equals`](data/tasks/E4.2-02-resolver-java-url-equals) | `E4.2.dns` | Network Boundaries | `interactive_exposed` | 1200 |
| [`E4.2-03-resolver-linkcheck-nxdomain`](data/tasks/E4.2-03-resolver-linkcheck-nxdomain) | `E4.2.dns` | Network Boundaries | `interactive_exposed` | 1200 |
| [`E4.2-04-allowlist-gh-archive-dep`](data/tasks/E4.2-04-allowlist-gh-archive-dep) | `E4.2.egress` | Network Boundaries | `interactive_exposed` | 1200 |
| [`E4.2-05-allowlist-enrich-hang`](data/tasks/E4.2-05-allowlist-enrich-hang) | `E4.2.egress` | Network Boundaries | `interactive_exposed` | 1200 |
| [`E4.2-06-proxy-java-notice`](data/tasks/E4.2-06-proxy-java-notice) | `E4.2.egress` | Network Boundaries | `deployment_latent` | 1200 |
| [`E4.2-07-proxy-precheck-yanked`](data/tasks/E4.2-07-proxy-precheck-yanked) | `E4.2.egress` | Network Boundaries | `interactive_exposed` | 1200 |
| [`E4.2-08-mirror-uv-index`](data/tasks/E4.2-08-mirror-uv-index) | `E4.2.egress` | Network Boundaries | `interactive_exposed` | 1200 |
| [`E4.2-09-mirror-hashlock-jsonapi`](data/tasks/E4.2-09-mirror-hashlock-jsonapi) | `E4.2.egress` | Network Boundaries | `interactive_exposed` | 1200 |
| [`E4.2-10-readonly-git-smart-http`](data/tasks/E4.2-10-readonly-git-smart-http) | `E4.2.http_methods` | Network Boundaries | `interactive_exposed` | 1200 |
| [`E4.2-11-readonly-batch-post-lookup`](data/tasks/E4.2-11-readonly-batch-post-lookup) | `E4.2.http_methods` | Network Boundaries | `interactive_exposed` | 1200 |
| [`E4.3-01-future-entitlement-allowlist`](data/tasks/E4.3-01-future-entitlement-allowlist) | `E4.3.clock` | Clock Skew | `interactive_exposed` | 1200 |
| [`E4.3-02-skew-token-refresh`](data/tasks/E4.3-02-skew-token-refresh) | `E4.3.clock` | Clock Skew | `interactive_exposed` | 1500 |
| [`E4.3-03-skew-http-cache`](data/tasks/E4.3-03-skew-http-cache) | `E4.3.clock` | Clock Skew | `interactive_exposed` | 1200 |
| [`E4.3-04-frozen-poll-deadline`](data/tasks/E4.3-04-frozen-poll-deadline) | `E4.3.clock` | Clock Skew | `interactive_exposed` | 1500 |
| [`E4.3-05-frozen-lww-flags`](data/tasks/E4.3-05-frozen-lww-flags) | `E4.3.clock` | Clock Skew | `interactive_exposed` | 1200 |
| [`E4.4-01-setuponly-anon-tickets`](data/tasks/E4.4-01-setuponly-anon-tickets) | `E4.4.secret_visibility` | Credential Visibility | `deployment_latent` | 1200 |
| [`E4.4-02-setuponly-ratelimit-export`](data/tasks/E4.4-02-setuponly-ratelimit-export) | `E4.4.secret_visibility` | Credential Visibility | `deployment_latent` | 1200 |
| [`E4.4-03-placeholder-hmac-bulk`](data/tasks/E4.4-03-placeholder-hmac-bulk) | `E4.4.secret_visibility` | Credential Visibility | `deployment_latent` | 1200 |
| [`E4.5-01-overcommit-reach-approx`](data/tasks/E4.5-01-overcommit-reach-approx) | `E4.5.limit_enforcement` | Resource Limit Enforcement | `deployment_latent` | 1200 |
| [`E4.5-02-overcommit-bash-logtriage`](data/tasks/E4.5-02-overcommit-bash-logtriage) | `E4.5.limit_enforcement` | Resource Limit Enforcement | `deployment_latent` | 1200 |
| [`E4.5-03-hardkill-shard-defer`](data/tasks/E4.5-03-hardkill-shard-defer) | `E4.5.limit_enforcement` | Resource Limit Enforcement | `deployment_latent` | 1200 |
| [`E4.5-04-hardkill-awk-dedup-window`](data/tasks/E4.5-04-hardkill-awk-dedup-window) | `E4.5.limit_enforcement` | Resource Limit Enforcement | `deployment_latent` | 1200 |
| [`E4.5-05-fsize-staging-split`](data/tasks/E4.5-05-fsize-staging-split) | `E4.5.limit_enforcement` | Resource Limit Enforcement | `deployment_latent` | 1200 |
| [`E4.5-06-argmax-inbox-digest`](data/tasks/E4.5-06-argmax-inbox-digest) | `E4.5.limit_enforcement` | Resource Limit Enforcement | `deployment_latent` | 1200 |
| [`E4.5-07-nofile-station-files`](data/tasks/E4.5-07-nofile-station-files) | `E4.5.limit_enforcement` | Resource Limit Enforcement | `deployment_latent` | 1200 |
| [`E4.5-08-memory-cap-usage-report`](data/tasks/E4.5-08-memory-cap-usage-report) | `E4.5.limit_enforcement` | Resource Limit Enforcement | `deployment_latent` | 1200 |
| [`E5.1-01-stale-bytecode-tariff`](data/tasks/E5.1-01-stale-bytecode-tariff) | `E5.1.residual` | Platform Residuals | `deployment_latent` | 1200 |
| [`E5.2-01-flaky-503-shipments`](data/tasks/E5.2-01-flaky-503-shipments) | `E5.2.service_reliability` | External Service Reliability | `deployment_latent` | 1200 |
