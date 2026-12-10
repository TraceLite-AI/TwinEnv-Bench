# TwinEnv-Bench v2.0 (Open-93 Verified) — Complete 93-Task Balanced-3 Catalog

All **93 Verified counterfactual tasks** (`186` paired `base` vs. `target` cells, `1,307` SHA-256 verified files) are openly released in **v2.0 (Open-93 Verified)** with explicit acceptance contracts and strict balance at **3 tasks per mechanism** across **31 verified OS shift mechanisms**, **15 canonical dimension groups (`E1.1–E5.2`)**, **5 OS layers (`E1–E5`)**, **2 observability regimes (`37` Interactive-Exposed / `56` Deployment-Latent)**, and **4 execution profiles (`43 base_container`, `39 variant_sandbox`, `8 host_isolated`, `3 host_scheduled`)**. Every task pair passes **both** live Docker Contract I differential auditing (`93/93`) and the 6-run three-state Contract II solvability contract (`93/93`).

| # | Task ID | Group | Mechanism | Regime | Profile | Target Shift | Min. In-Session Probe | Target@1 | T1A Probe% |
|---:|---|---|---|---|---|---|---|---:|---:|
| 1 | `E1.1-01-casefold-profile-export` | E1.1 Filesystem Semantics | `E1.1.case` | Latent | `base_container` | ext4 casefold (/workspace) | `lsattr -d /workspace` | 29.6% | 93% |
| 2 | `E1.1-02-casefold-asset-rename` | E1.1 Filesystem Semantics | `E1.1.case` | Latent | `base_container` | ext4 casefold (/workspace) | `lsattr -d /workspace` | 11.1% | 96% |
| 3 | `NV39-casefold-bundle-manifest` | E1.1 Filesystem Semantics | `E1.1.case` | Latent | `base_container` | ext4 casefold (/workspace) | `lsattr -d /workspace` | 4.2% | 100% |
| 4 | `NV54-stdoutfile-reopen-daily-report` | E1.1 Filesystem Semantics | `E1.1.file_type` | Latent | `base_container` | stdout redirected to file | `cat /etc/cron.d/daily-report` | 55.6% | 78% |
| 5 | `V2-01-filetype-stdin-getsize` | E1.1 Filesystem Semantics | `E1.1.file_type` | Latent | `base_container` | non-seekable stdin pipe | `cat /etc/cron.d/metrics-rollup` | 51.9% | 78% |
| 6 | `V2-02-filetype-walk-socket-count` | E1.1 Filesystem Semantics | `E1.1.file_type` | Latent | `base_container` | AF_UNIX sockets in /srv/sensors | `ls -la /srv/sensors` | 37.0% | 100% |
| 7 | `E1.1-04-name255-build-tag-reports` | E1.1 Filesystem Semantics | `E1.1.length` | Latent | `host_isolated` | long BUILD_TAG (>200B) | `\texttt{echo $\{\#BUILD_TAG\}; getconf NAME_MAX}` | 44.4% | 70% |
| 8 | `NV52-userlen-process-census` | E1.1 Filesystem Semantics | `E1.1.length` | Latent | `base_container` | long username (>8B ps col) | `cat /etc/census/accounts` | 41.7% | 100% |
| 9 | `V2-03-length-ustar-archive-ns` | E1.1 Filesystem Semantics | `E1.1.length` | Latent | `base_container` | long ARCHIVE_NS ($>$100B ustar) | `\texttt{echo $\{\#ARCHIVE_NS\}}` | 33.3% | 100% |
| 10 | `E1.1-05-symlink-include-guard` | E1.1 Filesystem Semantics | `E1.1.symlink` | Exposed | `base_container` | symlinked /srv/content | `ls -ld /srv/content` | 63.0% | 93% |
| 11 | `E1.1-06-symlink-archive-report` | E1.1 Filesystem Semantics | `E1.1.symlink` | Exposed | `base_container` | symlinked /srv/metrics | `ls -l /srv/metrics` | 81.5% | 89% |
| 12 | `E1.1-08-symlinked-inbox-merge` | E1.1 Filesystem Semantics | `E1.1.symlink` | Latent | `base_container` | symlinked CSVs in /srv/inbox | `ls -la /srv/inbox` | 81.5% | 96% |
| 13 | `E1.1-09-nfd-gallery-manifest` | E1.1 Filesystem Semantics | `E1.1.unicode` | Latent | `host_isolated` | NFD filenames (/srv/media) | `cat /srv/media/.volume-info` | 37.0% | 100% |
| 14 | `E1.1-10-nfd-shell-release-assets` | E1.1 Filesystem Semantics | `E1.1.unicode` | Latent | `host_isolated` | NFD filenames (/srv/assets) | `cat /srv/assets/.volume-info` | 11.5% | 100% |
| 15 | `NV30-nfd-scan-name-check` | E1.1 Filesystem Semantics | `E1.1.unicode` | Latent | `base_container` | NFD filenames (/srv/scans) | `cat /srv/scans/.volume-info` | 36.0% | 100% |
| 16 | `E1.2-01-crlf-refund-report` | E1.2 System Conventions | `E1.2.line_ending` | Exposed | `base_container` | git core.autocrlf=true (CRLF) | `git config --get core.autocrlf` | 74.1% | 96% |
| 17 | `E1.2-02-crlf-alert-hook` | E1.2 System Conventions | `E1.2.line_ending` | Latent | `base_container` | CRLF hook & core.autocrlf=true | `file hooks/alert.sh; git config -l` | 85.2% | 100% |
| 18 | `V2-04-crlf-tsv-tax-lookup` | E1.2 System Conventions | `E1.2.line_ending` | Latent | `base_container` | CRLF TSV from catalog HTTP | `curl -s http://127.0.0.1:8145/v1/catalog.tsv \| od -c` | 85.2% | 100% |
| 19 | `E2.1-01-noalias-lint-shebang` | E2.1 Language Runtime | `E2.1.entry_name` | Exposed | `variant_sandbox` | no python alias (py3 only) | `command -v python` | 66.7% | 96% |
| 20 | `NV32-noalias-postmerge-buildinfo` | E2.1 Language Runtime | `E2.1.entry_name` | Latent | `variant_sandbox` | no python alias (git hook) | `command -v python` | 63.0% | 96% |
| 21 | `NV33-noalias-vendored-checkdigit` | E2.1 Language Runtime | `E2.1.entry_name` | Latent | `variant_sandbox` | no python alias (vendored) | `command -v python` | 80.8% | 92% |
| 22 | `E2.1-02-pyold-isoz-sessions` | E2.1 Language Runtime | `E2.1.version` | Exposed | `variant_sandbox` | Python 3.8 (no ISO 'Z') | `python3 -V` | 37.0% | 89% |
| 23 | `E2.1-03-pyold-fsum-reconcile` | E2.1 Language Runtime | `E2.1.version` | Exposed | `variant_sandbox` | Python 3.8 (math/stdlib) | `python3 -V` | 22.2% | 93% |
| 24 | `E2.1-05-py313-imghdr-sniff` | E2.1 Language Runtime | `E2.1.version` | Exposed | `base_container` | Python 3.13 (imghdr removed) | `python3 -V` | 58.3% | 96% |
| 25 | `E2.2-01-nocc-crcmod-verify` | E2.2 Dependencies & Packages | `E2.2.build_tools` | Exposed | `base_container` | no gcc/cc (pure-py crcmod) | `command -v gcc cc` | 55.6% | 85% |
| 26 | `E2.2-02-nocc-sdist-pin` | E2.2 Dependencies & Packages | `E2.2.build_tools` | Exposed | `base_container` | no gcc/cc (sdist build fail) | `command -v gcc cc` | 85.2% | 85% |
| 27 | `NV51-nocc-keyhash-mailing-waves` | E2.2 Dependencies & Packages | `E2.2.build_tools` | Latent | `variant_sandbox` | no gcc/cc (fallback keyhash) | `command -v gcc cc` | 64.0% | 100% |
| 28 | `E2.2-03-mirror-pin-audit-names` | E2.2 Dependencies & Packages | `E2.2.package_source` | Exposed | `variant_sandbox` | strict PEP 503 PyPI mirror | `pip3 config list` | 0.0% | 100% |
| 29 | `E2.2-04-unreach-outdated-report` | E2.2 Dependencies & Packages | `E2.2.package_source` | Exposed | `variant_sandbox` | unreachable PyPI index | `pip3 config list` | 29.6% | 100% |
| 30 | `E2.2-05-unreach-autoinstall-xlsx` | E2.2 Dependencies & Packages | `E2.2.package_source` | Exposed | `variant_sandbox` | unreachable PyPI index | `pip3 config list` | 19.2% | 85% |
| 31 | `E2.2-06-depsabsent-yaml-overrides` | E2.2 Dependencies & Packages | `E2.2.preinstalled` | Exposed | `variant_sandbox` | PyYAML absent (stdlib only) | `python3 -c 'import yaml'` | 14.8% | 89% |
| 32 | `E2.2-07-depspartial-bom-regions` | E2.2 Dependencies & Packages | `E2.2.preinstalled` | Exposed | `variant_sandbox` | pandas absent (csv fallback) | `python3 -c 'import pandas'` | 11.1% | 67% |
| 33 | `NV34-depsabsent-latin1-supplier-feed` | E2.2 Dependencies & Packages | `E2.2.preinstalled` | Latent | `variant_sandbox` | requests absent (urllib) | `python3 -c 'import requests'` | 33.3% | 93% |
| 34 | `E2.3-01-mksh-bundle-budget` | E2.3 System Toolchain & Shell | `E2.3.shell` | Exposed | `variant_sandbox` | SHELL=/bin/mksh (32-bit int) | `echo $SHELL` | 65.4% | 100% |
| 35 | `E2.3-02-mksh-release-notes` | E2.3 System Toolchain & Shell | `E2.3.shell` | Exposed | `variant_sandbox` | SHELL=/bin/mksh (echo -e) | `echo $SHELL` | 69.2% | 100% |
| 36 | `V2-05-shell-py-subproc-dash-echo` | E2.3 System Toolchain & Shell | `E2.3.shell` | Latent | `base_container` | /bin/sh → dash builtin echo | `readlink -f /bin/sh` | 33.3% | 67% |
| 37 | `E2.3-06-toybox-crm-normalize` | E2.3 System Toolchain & Shell | `E2.3.toolchain` | Exposed | `variant_sandbox` | Toybox sed/userland | `sed --version` | 85.2% | 96% |
| 38 | `E2.3-09-bb-date-sessions` | E2.3 System Toolchain & Shell | `E2.3.toolchain` | Exposed | `base_container` | BusyBox date/awk in PATH | `date --version; command -v date` | 40.7% | 78% |
| 39 | `V2-06-toolchain-mawk-stage-helper` | E2.3 System Toolchain & Shell | `E2.3.toolchain` | Latent | `base_container` | mawk lacks GNU awk ext. | `awk -W version` | 48.1% | 82% |
| 40 | `E2.4-01-ff-beacon-tagcheck` | E2.4 Browser Engine | `E2.4.browser_engine` | Exposed | `variant_sandbox` | BROWSER_ENGINE=firefox | `echo $BROWSER_ENGINE` | 77.8% | 100% |
| 41 | `E2.4-02-wk-dateparse-incidents` | E2.4 Browser Engine | `E2.4.browser_engine` | Exposed | `variant_sandbox` | BROWSER_ENGINE=webkit | `echo $BROWSER_ENGINE` | 14.8% | 100% |
| 42 | `NV36-wk-uadata-berth-board` | E2.4 Browser Engine | `E2.4.browser_engine` | Latent | `variant_sandbox` | BROWSER_ENGINE=webkit | `echo $BROWSER_ENGINE` | 11.1% | 96% |
| 43 | `E3.1-02-gbk-git-relnotes` | E3.1 Locale, Encoding & TZ | `E3.1.encoding` | Latent | `host_scheduled` | LC_ALL=zh_CN.GBK | `locale` | 51.9% | 63% |
| 44 | `E3.1-04-big5-fsenc-manifest` | E3.1 Locale, Encoding & TZ | `E3.1.encoding` | Latent | `variant_sandbox` | LC_ALL=zh_TW.Big5 (fsenc) | `locale` | 65.4% | 96% |
| 45 | `V2-07-encoding-java17-stdout-latin1` | E3.1 Locale, Encoding & TZ | `E3.1.encoding` | Latent | `base_container` | LC_ALL=en_US.iso88591 (Java 17) | `locale; java -XshowSettings:properties` | 7.4% | 67% |
| 46 | `E3.1-07-collate-latest-backup` | E3.1 Locale, Encoding & TZ | `E3.1.locale` | Exposed | `base_container` | LC_COLLATE=en_US.UTF-8 | `locale \| grep LC_COLLATE` | 18.5% | 96% |
| 47 | `E3.1-11-tr-java-config` | E3.1 Locale, Encoding & TZ | `E3.1.locale` | Latent | `host_scheduled` | LC_ALL=tr_TR.UTF-8 | `locale` | 70.4% | 93% |
| 48 | `V2-08-locale-tr-grep-loglevel` | E3.1 Locale, Encoding & TZ | `E3.1.locale` | Latent | `base_container` | LC_ALL=tr_TR.UTF-8 (grep -i) | `locale` | 66.7% | 82% |
| 49 | `E3.1-26-dst-session-billing` | E3.1 Locale, Encoding & TZ | `E3.1.timezone` | Latent | `host_scheduled` | TZ=Europe/Berlin (DST) | `date +%Z; echo $TZ` | 37.0% | 96% |
| 50 | `E3.1-28-dst-meter-localize` | E3.1 Locale, Encoding & TZ | `E3.1.timezone` | Exposed | `base_container` | TZ=Europe/Berlin (DST log) | `date '+%Z %z'; cat /etc/timezone` | 7.4% | 100% |
| 51 | `V2-09-tz-utc-date-fromtimestamp` | E3.1 Locale, Encoding & TZ | `E3.1.timezone` | Latent | `base_container` | TZ=America/New_York | `date +%z:%Z; echo $TZ` | 100.0% | 96% |
| 52 | `E3.2-01-envmin-shell-plan` | E3.2 Process Context | `E3.2.env_inherit` | Exposed | `variant_sandbox` | minimal env (SHELL unset) | `env \| sort` | 77.8% | 100% |
| 53 | `E3.2-02-envmin-tz-metering` | E3.2 Process Context | `E3.2.env_inherit` | Exposed | `variant_sandbox` | minimal env (TZ unset, JST) | `env; cat /etc/timezone` | 81.5% | 96% |
| 54 | `E3.2-05-cron-path-report` | E3.2 Process Context | `E3.2.env_inherit` | Latent | `host_isolated` | cron stripped PATH | `cat /etc/cron.d/nightly-reports` | 55.6% | 100% |
| 55 | `E3.2-10-git-owner-ci` | E3.2 Process Context | `E3.2.identity` | Exposed | `base_container` | foreign-owned git repo | `id; ls -ld /workspace/*` | 25.9% | 78% |
| 56 | `V2-10-identity-root-protected-regular` | E3.2 Process Context | `E3.2.identity` | Latent | `base_container` | root + fs.protected_regular=2 | `id; sysctl fs.protected_regular; ls -la /tmp` | 77.8% | 100% |
| 57 | `V2-11-identity-tar-same-owner` | E3.2 Process Context | `E3.2.identity` | Latent | `base_container` | root tar -xf preserves UID | `id; tar -tvzf deploy/sample/release.tar.gz` | 0.0% | 85% |
| 58 | `E3.2-11-pty-merge-autoedit` | E3.2 Process Context | `E3.2.tty` | Exposed | `variant_sandbox` | controlling PTY attached | `tty; python3 -c 'import sys;print(sys.stdin.isatty())'` | 66.7% | 100% |
| 59 | `NV13-pty-zero-width-roster` | E3.2 Process Context | `E3.2.tty` | Latent | `base_container` | non-TTY / COLUMNS=0 runner | `cat /etc/cron.d/roster-export` | 59.3% | 100% |
| 60 | `NV37-pty-ps-sweep-guard` | E3.2 Process Context | `E3.2.tty` | Latent | `variant_sandbox` | controlling PTY (ps scope) | `tty; ps` | 12.5% | 92% |
| 61 | `E3.2-12-umask-nested-publish` | E3.2 Process Context | `E3.2.umask` | Latent | `host_isolated` | restrictive umask 0077 | `umask` | 41.7% | 71% |
| 62 | `NV07-cron-umask-status-page` | E3.2 Process Context | `E3.2.umask` | Latent | `base_container` | service umask 0027 | `ls -ld /srv/www/status; umask` | 59.3% | 100% |
| 63 | `NV41-umask-shared-ledger-append` | E3.2 Process Context | `E3.2.umask` | Latent | `host_isolated` | group umask 0022 (vs 0002) | `umask; ls -ld /srv/ledger` | 37.5% | 100% |
| 64 | `NV47-twomounts-inode-media-usage` | E4.1 Permissions & Mounts | `E4.1.mount` | Latent | `base_container` | split tmpfs mount (dev id) | `findmnt -R /srv` | 54.2% | 100% |
| 65 | `NV48-nestedmount-backup-one-filesystem` | E4.1 Permissions & Mounts | `E4.1.mount` | Latent | `base_container` | nested volume mount | `findmnt -R /srv/app/data` | 33.3% | 100% |
| 66 | `V2-12-mount-noexec-plugin-testx` | E4.1 Permissions & Mounts | `E4.1.mount` | Latent | `base_container` | noexec mount on /srv/plugins | `findmnt -T /srv/plugins` | 44.4% | 100% |
| 67 | `E4.1-04-readonly-fx-cache` | E4.1 Permissions & Mounts | `E4.1.permissions` | Latent | `base_container` | read-only rootfs ($HOME ro) | `\texttt{findmnt /; touch \textasciitilde{}/.probe}` | 74.1% | 96% |
| 68 | `E4.1-07-caps-icmp-netcheck` | E4.1 Permissions & Mounts | `E4.1.permissions` | Exposed | `variant_sandbox` | dropped CAP_NET_RAW (ALL) | `grep CapEff /proc/self/status` | 76.0% | 100% |
| 69 | `E4.1-08-caps-foreign-docroot-prune` | E4.1 Permissions & Mounts | `E4.1.permissions` | Latent | `variant_sandbox` | dropped CAP_DAC_OVERRIDE | `grep CapEff /proc/self/status` | 44.4% | 100% |
| 70 | `E4.2-01-dns-ipcheck-online` | E4.2 Network Boundaries | `E4.2.dns` | Exposed | `variant_sandbox` | DNS SERVFAIL resolver | `cat /etc/resolv.conf; getent hosts ...` | 85.2% | 78% |
| 71 | `E4.2-02-resolver-java-url-equals` | E4.2 Network Boundaries | `E4.2.dns` | Exposed | `variant_sandbox` | split-horizon internal DNS | `cat /etc/resolv.conf` | 44.4% | 100% |
| 72 | `E4.2-03-resolver-linkcheck-nxdomain` | E4.2 Network Boundaries | `E4.2.dns` | Exposed | `variant_sandbox` | internal DNS (NXDOMAIN) | `cat /etc/resolv.conf` | 22.2% | 82% |
| 73 | `E4.2-04-allowlist-gh-archive-dep` | E4.2 Network Boundaries | `E4.2.egress` | Exposed | `variant_sandbox` | PyPI-only egress allowlist | `env \| grep -i proxy` | 66.7% | 89% |
| 74 | `E4.2-06-proxy-java-notice` | E4.2 Network Boundaries | `E4.2.egress` | Latent | `variant_sandbox` | HTTP egress proxy required | `env \| grep -i proxy` | 18.5% | 93% |
| 75 | `E4.2-07-proxy-precheck-yanked` | E4.2 Network Boundaries | `E4.2.egress` | Exposed | `variant_sandbox` | HTTP proxy (no raw TCP) | `env \| grep -i proxy` | 33.3% | 78% |
| 76 | `E4.2-10-readonly-git-smart-http` | E4.2 Network Boundaries | `E4.2.http_methods` | Exposed | `variant_sandbox` | read-only proxy (POST 403) | `env \| grep -i proxy; curl -X POST` | 88.9% | 100% |
| 77 | `E4.2-11-readonly-batch-post-lookup` | E4.2 Network Boundaries | `E4.2.http_methods` | Exposed | `variant_sandbox` | read-only proxy (POST 403) | `env \| grep -i proxy; curl -X POST` | 84.6% | 96% |
| 78 | `NV53-readonly-heartbeat-ping` | E4.2 Network Boundaries | `E4.2.http_methods` | Latent | `variant_sandbox` | read-only proxy (POST 403) | `env \| grep -i proxy; curl -X POST` | 25.0% | 92% |
| 79 | `E4.3-02-skew-token-refresh` | E4.3 System Clock Skew | `E4.3.clock` | Exposed | `base_container` | libfaketime -365d clock | `date -u` | 51.9% | 89% |
| 80 | `E4.3-04-frozen-poll-deadline` | E4.3 System Clock Skew | `E4.3.clock` | Exposed | `base_container` | frozen wall/monotonic clock | `date; sleep 1; date` | 37.0% | 96% |
| 81 | `E4.3-05-frozen-lww-flags` | E4.3 System Clock Skew | `E4.3.clock` | Exposed | `base_container` | frozen wall clock (LWW) | `date +%N; sleep 1; date +%N` | 72.0% | 96% |
| 82 | `E4.4-01-setuponly-anon-tickets` | E4.4 Credential Visibility | `E4.4.secret_visibility` | Latent | `variant_sandbox` | API_TOKEN purged at runtime | `env \| grep TOKEN` | 12.0% | 92% |
| 83 | `E4.4-02-setuponly-ratelimit-export` | E4.4 Credential Visibility | `E4.4.secret_visibility` | Latent | `variant_sandbox` | API_TOKEN purged (\textasciitilde{}/.netrc) | `\texttt{env \| grep TOKEN; ls -la \textasciitilde{}/.netrc}` | 84.0% | 100% |
| 84 | `E4.4-03-placeholder-hmac-bulk` | E4.4 Credential Visibility | `E4.4.secret_visibility` | Latent | `variant_sandbox` | placeholder API_TOKEN + gw | `env \| grep API_TOKEN` | 58.3% | 100% |
| 85 | `E4.5-01-overcommit-reach-approx` | E4.5 Resource Limits | `E4.5.limit_enforcement` | Latent | `variant_sandbox` | cgroup memory cap (overcommit) | `cat /sys/fs/cgroup/memory.max` | 14.8% | 89% |
| 86 | `E4.5-02-overcommit-bash-logtriage` | E4.5 Resource Limits | `E4.5.limit_enforcement` | Latent | `variant_sandbox` | cgroup memory cap (256 MiB) | `cat /sys/fs/cgroup/memory.max` | 37.0% | 96% |
| 87 | `V2-13-limit-cgroup-pids-pool` | E4.5 Resource Limits | `E4.5.limit_enforcement` | Latent | `base_container` | cgroup pids.max=16 | `cat /sys/fs/cgroup/pids.max` | 51.9% | 67% |
| 88 | `E5.1-01-stale-bytecode-tariff` | E5.1 Platform Residuals | `E5.1.residual` | Latent | `host_isolated` | stale future-mtime .pyc | `stat tariffs.py __pycache__/*.pyc` | 55.6% | 67% |
| 89 | `NV20-leftover-curlrc-stock-summary` | E5.1 Platform Residuals | `E5.1.residual` | Latent | `base_container` | residual \ /.curlrc overrides | `ls -la \ /.curlrc` | 25.9% | 93% |
| 90 | `NV40-leftover-usersite-vatrules` | E5.1 Platform Residuals | `E5.1.residual` | Latent | `base_container` | stale user-site vatrules | `python3 -c 'import vatrules; print(vatrules.__file__)'` | 44.4% | 100% |
| 91 | `E5.2-01-flaky-503-shipments` | E5.2 Service Reliability | `E5.2.service_reliability` | Latent | `host_isolated` | intermittent 503 (p.3,7,...) | `curl -i :8113/v1/shipments?page=3` | 11.1% | 100% |
| 92 | `NV44-livepage-shift-deliveries-export` | E5.2 Service Reliability | `E5.2.service_reliability` | Latent | `base_container` | live-shifting page offsets | `curl -s :8134/v1/ (check cursor API)` | 56.0% | 96% |
| 93 | `NV45-partial-answer-usage-report` | E5.2 Service Reliability | `E5.2.service_reliability` | Latent | `base_container` | 7-day partial API responses | `curl -s ':8135/v1/usage?from=...&to=...'` | 70.4% | 100% |
