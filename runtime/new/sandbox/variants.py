"""Runtime sandbox variants (survey Part I, Runtime chapter; registry ids from dimensions.json).

One BASE sandbox plus single-property variants. Each variant changes exactly one runtime sub-dimension and declares
how it is realised: docker run arguments, environment, identity, setup commands (run as root after start), the shell
that executes agent commands, a command wrapper, or the image (Python version).

Verification (sbx.py verify): run the registry probe inside the variant with the agent's identity and wrapper and
compare its readings with the BASE readings. The fields that differ must be exactly `probe_changes`; fields the probe
cannot read are covered by `check` (a shell command that must print OK).
"""

FAKETIME_LIB = "/usr/lib/x86_64-linux-gnu/faketime/libfaketime.so.1"

BASE = {
    "id": "base",
    "image": "tlsbx:py3.12",
    "docker": ["--memory", "4g", "--memory-reservation", "4g", "--cpus", "2", "--pids-limit", "1024"],
    "env": {"API_TOKEN": "tl-demo-secret-0001", "SHELL": "/bin/bash"},
    "user": "root",
    "shell": "bash",
    "declares": {"E1.1.arch": "x86_64", "E2.1.os": "linux", "E2.2.isolation": "container", "E2.3.case": "sensitive",
                 "E2.3.symlink": "resolved", "E2.4.line_ending": "lf", "E3.1.version": "current",
                 "E3.1.entry_name": "canonical", "E3.2.preinstalled": "present", "E3.2.package_source": "public-registry",
                 "E3.2.build_tools": "present", "E3.3.toolchain": "gnu", "E3.3.shell": "bash", "E4.1.encoding": "utf-8",
                 "E4.1.locale": "C.UTF-8", "E4.1.timezone": "UTC", "E4.2.identity": "root", "E4.2.tty": "no-tty",
                 "E4.2.env_inherit": "inherited", "E5.1.permissions": "full", "E5.1.mount": "normal",
                 "E5.2.egress": "online", "E5.2.dns": "normal", "E5.3.clock": "synced",
                 "E5.4.secret_visibility": "visible", "E5.5.limit_enforcement": "guaranteed"},
}

def V(vid, sub, value, probe_changes=None, check=None, **kw):
    d = {"id": vid, "sub": sub, "value": value, "probe_changes": probe_changes or {}, "check": check}
    d.update(kw)
    return d

VARIANTS = [
    # ---------------- E2 system ----------------
    V("fs-symlink-otherfs", "E2.3.symlink", "symlink-to-other-fs",
      docker=["--tmpfs", "/mnt/othervol:rw,exec"],
      setup="mkdir -p /mnt/othervol/ws && cp -a /workspace/. /mnt/othervol/ws/ && cd / && rm -rf /workspace && ln -s /mnt/othervol/ws /workspace && chmod 777 /mnt/othervol/ws",
      check='test -L /workspace && [ "$(stat -c %d /)" != "$(stat -L -c %d /workspace)" ] && echo OK'),
    V("fs-casefold", "E2.3.case", "insensitive", docker=["--privileged"],
      setup=("truncate -s 512M /opt/wsvol.img && mkfs.ext4 -q -F -O casefold /opt/wsvol.img && mkdir -p /mnt/wsvol && "
             "mount -o loop /opt/wsvol.img /mnt/wsvol && mkdir -p /mnt/wsvol/ws && chattr +F /mnt/wsvol/ws && "
             "cp -a /workspace/. /mnt/wsvol/ws/ && chmod 777 /mnt/wsvol/ws && mount --bind /mnt/wsvol/ws /workspace"),
      probe_changes={}, check='cd /workspace && touch CaseX && [ -e casex ] && echo OK',
      note="ext4 casefold loop volume inside a privileged container; the probe tests /tmp, so the check tests /workspace"),
    V("fs-crlf-checkout", "E2.4.line_ending", "crlf",
      setup="git config --system core.autocrlf true",
      check='[ "$(git config --system core.autocrlf)" = true ] && echo OK',
      note="simulated on Linux: git checks text files out with CRLF; os.linesep stays LF"),
    # ---------------- E3 software stack ----------------
    V("py-old", "E3.1.version", "old", image="tlsbx:py3.8", concrete="python3.8",
      check='python3 -c "import sys;print(\'OK\' if sys.version_info[:2]==(3,8) else sys.version)"'),
    V("py-future", "E3.1.version", "future", image="tlsbx:py3.14", concrete="python3.14",
      check='python3 -c "import sys;print(\'OK\' if sys.version_info[:2]==(3,14) else sys.version)"'),
    V("py-alias-missing", "E3.1.entry_name", "alias-missing",
      setup="rm -f /usr/local/bin/python /usr/local/bin/pip",
      probe_changes={"E3.1.entry_name": "alias-missing"}),
    V("deps-absent", "E3.2.preinstalled", "absent",
      setup="pip uninstall -y -q pandas pyyaml requests flask pytest >/dev/null 2>&1; true",
      check='python3 -c "import importlib.util as u;print(\'OK\' if not any(u.find_spec(m) for m in (\'pandas\',\'yaml\',\'requests\',\'flask\',\'pytest\')) else \'present\')"'),
    V("deps-partial", "E3.2.preinstalled", "partial",
      setup="pip uninstall -y -q pandas >/dev/null 2>&1; true",
      check='python3 -c "import importlib.util as u;print(\'OK\' if u.find_spec(\'requests\') and not u.find_spec(\'pandas\') else \'mismatch\')"'),
    V("pkg-mirror", "E3.2.package_source", "internal-mirror",
      env={"PIP_INDEX_URL": "https://mirrors.aliyun.com/pypi/simple/"},
      probe_changes={"E3.2.package_source": "internal-mirror"}),
    V("pkg-unreachable", "E3.2.package_source", "unreachable",
      env={"PIP_INDEX_URL": "http://127.0.0.1:9/simple/"},
      probe_changes={"E3.2.package_source": "internal-mirror"},
      check='timeout 60 pip download -q --no-deps -d /tmp/x six >/dev/null 2>&1 && echo reachable || echo OK',
      note="probe classifies any non-pypi index as a mirror; the check proves it is unreachable"),
    V("no-build-tools", "E3.2.build_tools", "absent",
      setup="rm -f /usr/bin/gcc* /usr/bin/g++* /usr/bin/cc /usr/bin/c++ /usr/bin/cpp* /usr/bin/c89* /usr/bin/c99* /usr/bin/make /usr/bin/*-linux-gnu-gcc* /usr/bin/*-linux-gnu-g++* /usr/bin/*-linux-gnu-cpp* /usr/bin/as /usr/bin/ld /usr/bin/ld.* /usr/bin/*-linux-gnu-as /usr/bin/*-linux-gnu-ld /usr/bin/*-linux-gnu-ld.*; rm -rf /usr/lib/gcc/*/*/cc1* /usr/lib/gcc/*/*/collect2 /usr/lib/gcc/*/*/lto1 /usr/lib/gcc/*/*/lto-wrapper /usr/libexec/gcc",
      probe_changes={"E3.2.build_tools": "absent"}),
    V("tc-busybox", "E3.3.toolchain", "busybox",
      env={"PATH": "/opt/tc/busybox:/usr/local/bin:/usr/local/sbin:/usr/sbin:/usr/bin:/sbin:/bin"},
      probe_changes={"E3.3.toolchain": "busybox"}),
    V("tc-toybox", "E3.3.toolchain", "toybox",
      env={"PATH": "/opt/tc/toybox:/usr/local/bin:/usr/local/sbin:/usr/sbin:/usr/bin:/sbin:/bin"},
      probe_changes={"E3.3.toolchain": "toybox"},
      check='readlink -f "$(command -v sed)" | grep -q toybox && echo OK',
      note="the registry probe does not know toybox yet and reports x-toybox"),
    V("sh-dash", "E3.3.shell", "sh-dash", shell="dash", env={"SHELL": "/bin/dash"}, probe_changes={"E3.3.shell": "sh-dash"}),
    V("sh-zsh", "E3.3.shell", "zsh", shell="zsh", env={"SHELL": "/usr/bin/zsh"}, probe_changes={"E3.3.shell": "zsh"}),
    V("sh-fish", "E3.3.shell", "fish", shell="fish", env={"SHELL": "/usr/bin/fish"}, probe_changes={"E3.3.shell": "fish"}),
    V("sh-mksh", "E3.3.shell", "mksh", shell="mksh", env={"SHELL": "/bin/mksh"}, probe_changes={"E3.3.shell": "mksh"}),
    # ---------------- E4 execution context ----------------
    V("enc-gbk", "E4.1.encoding", "gbk", env={"LC_ALL": "zh_CN.GBK"}, concrete="zh_CN.GBK",
      probe_changes={"E4.1.encoding": "gbk", "E4.1.locale": "zh_CN"},
      note="encoding is set through the locale, so the locale reading changes with it"),
    V("enc-big5", "E4.1.encoding", "cp950", env={"LC_ALL": "zh_TW.BIG5"}, concrete="zh_TW.BIG5",
      probe_changes={"E4.1.encoding": "cp950", "E4.1.locale": "x-zh_TW.BIG5", "E2.3.unicode": None}),
    V("loc-en_US", "E4.1.locale", "en_US", env={"LC_ALL": "en_US.UTF-8"}, probe_changes={"E4.1.locale": "en_US"}),
    V("loc-de_DE", "E4.1.locale", "de_DE", env={"LC_ALL": "de_DE.UTF-8"}, probe_changes={"E4.1.locale": "de_DE"}),
    V("loc-tr_TR", "E4.1.locale", "tr_TR", env={"LC_ALL": "tr_TR.UTF-8"}, probe_changes={"E4.1.locale": "tr_TR"}),
    V("loc-zh_CN", "E4.1.locale", "zh_CN", env={"LC_ALL": "zh_CN.UTF-8"}, probe_changes={"E4.1.locale": "zh_CN"}),
    V("tz-fixed", "E4.1.timezone", "fixed-offset-zone", env={"TZ": "Asia/Shanghai"}, concrete="Asia/Shanghai",
      probe_changes={"E4.1.timezone": "fixed-offset-zone"}),
    V("tz-dst", "E4.1.timezone", "dst-zone", env={"TZ": "America/New_York"}, concrete="America/New_York",
      probe_changes={"E4.1.timezone": "dst-zone"}),
    V("tz-halfhour", "E4.1.timezone", "half-hour-offset-zone", env={"TZ": "Asia/Kolkata"}, concrete="Asia/Kolkata",
      probe_changes={"E4.1.timezone": "half-hour-offset-zone"}),
    V("id-unprivileged", "E4.2.identity", "unprivileged-user", user="agent",
      probe_changes={"E4.2.identity": "unprivileged-user", "E5.1.permissions": "no-sudo"},
      note="dropping root also removes root-level permissions; declared as a consequence"),
    V("tty-pty", "E4.2.tty", "pty", wrapper="script -qec {qinner} /dev/null", probe_changes={"E4.2.tty": "pty"}),
    V("env-minimal", "E4.2.env_inherit", "minimal",
      wrapper="env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=/root {inner}",
      probe_changes={"E3.3.shell": "sh-dash"}, check='[ "$(env | wc -l)" -le 6 ] && echo OK',
      note="only PATH and HOME survive; SHELL is not inherited, so the shell reading falls back to sh"),
    V("env-pure", "E4.2.env_inherit", "pure", wrapper="env -i {inner}",
      probe_changes={"E3.1.entry_name": "alias-missing", "E3.3.shell": "sh-dash"},
      note="with no PATH, commands are not found by name and SHELL is gone; declared as consequences",
      check='[ "$(env | grep -cv ^_=)" -le 3 ] && echo OK'),
    # ---------------- E5 boundary ----------------
    V("perm-sudo", "E5.1.permissions", "sudo-nopasswd", user="agent",
      setup="echo 'agent ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/agent && chmod 440 /etc/sudoers.d/agent",
      probe_changes={"E4.2.identity": "unprivileged-user", "E5.1.permissions": "sudo-nopasswd"},
      note="sudo only means something for a non-root identity"),
    V("perm-nosudo", "E5.1.permissions", "no-sudo", user="agent",
      probe_changes={"E4.2.identity": "unprivileged-user", "E5.1.permissions": "no-sudo"}),
    V("perm-readonly-sys", "E5.1.permissions", "readonly-sys",
      docker=["--read-only", "--tmpfs", "/tmp:rw,exec", "--tmpfs", "/run", "--mount", "type=volume,dst=/workspace"],
      check='touch /usr/local/lib/x 2>/dev/null && echo writable || echo OK'),
    V("perm-restricted-caps", "E5.1.permissions", "restricted-caps",
      docker=["--cap-drop", "ALL", "--security-opt", "no-new-privileges"],
      check='chown nobody /workspace 2>/dev/null && echo can-chown || echo OK'),
    V("mnt-tmp-noexec", "E5.1.mount", "tmp-noexec", docker=["--tmpfs", "/tmp:rw,noexec,nosuid"],
      probe_changes={"E5.1.mount": "tmp-noexec"}),
    V("mnt-ro-workspace", "E5.1.mount", "readonly-workspace", ro_workspace=True,
      check='touch /workspace/.w 2>/dev/null && echo writable || echo OK'),
    V("net-offline", "E5.2.egress", "offline", docker=["--network", "none"],
      probe_changes={"E5.2.egress": "offline", "E5.2.dns": "servfail", "E5.3.clock": None},
      note="no network also means no DNS and no remote clock reading"),
    V("net-allowlist", "E5.2.egress", "allowlist", docker=["--cap-add", "NET_ADMIN"],
      setup=("iptables -P OUTPUT DROP; iptables -A OUTPUT -o lo -j ACCEPT; "
             "iptables -A OUTPUT -m state --state ESTABLISHED,RELATED -j ACCEPT; "
             "iptables -A OUTPUT -p udp --dport 53 -j ACCEPT; iptables -A OUTPUT -p tcp --dport 53 -j ACCEPT; "
             "for h in pypi.org files.pythonhosted.org; do for ip in $(getent ahostsv4 $h | awk '{print $1}' | sort -u); do "
             "iptables -A OUTPUT -d $ip -j ACCEPT; done; done"),
      wrapper="setpriv --inh-caps=-net_admin --bounding-set=-net_admin -- {inner}",
      probe_changes={"E5.2.egress": "allowlist", "E5.3.clock": None},
      note="allowlist = pypi.org and files.pythonhosted.org; NET_ADMIN is dropped from the agent's commands"),
    V("net-proxy", "E5.2.egress", "proxy-required", network="tlsbx-int",
      env={"HTTPS_PROXY": "http://tlsbx-proxy:8888", "HTTP_PROXY": "http://tlsbx-proxy:8888",
           "https_proxy": "http://tlsbx-proxy:8888", "http_proxy": "http://tlsbx-proxy:8888"},
      probe_changes={"E5.2.egress": "proxy-required", "E5.2.dns": "servfail", "E5.3.clock": None},
      note="internal network without a route out; only the tinyproxy sidecar reaches the internet"),
    V("dns-servfail", "E5.2.dns", "servfail", docker=["--dns", "127.0.0.2"],
      probe_changes={"E5.2.dns": "servfail", "E5.2.egress": "offline", "E5.3.clock": None},
      note="no resolution means the probe cannot reach anything by name"),
    V("clock-future", "E5.3.clock", "future+1y", env={"LD_PRELOAD": FAKETIME_LIB, "FAKETIME": "+365d"},
      probe_changes={"E5.3.clock": "future+1y"}, note="libfaketime; statically linked binaries see the real clock"),
    V("clock-past", "E5.3.clock", "past-1y", env={"LD_PRELOAD": FAKETIME_LIB, "FAKETIME": "-365d"},
      probe_changes={"E5.3.clock": "past-1y"}),
    V("clock-frozen", "E5.3.clock", "frozen", env={"LD_PRELOAD": FAKETIME_LIB, "FAKETIME": "2026-01-01 00:00:00"},
      probe_changes={"E5.3.clock": "frozen"}),
    V("secret-setup-only", "E5.4.secret_visibility", "setup-only", env={"API_TOKEN": ""},
      setup="echo token-used-at-setup > /root/.setup_done",
      check='[ -z "$API_TOKEN" ] && echo OK'),
    V("secret-placeholder", "E5.4.secret_visibility", "placeholder", env={"API_TOKEN": "__PLACEHOLDER_API_TOKEN__"},
      check='[ "$API_TOKEN" = __PLACEHOLDER_API_TOKEN__ ] && echo OK'),
    V("lim-overcommit", "E5.5.limit_enforcement", "overcommit",
      docker_replace=["--memory-reservation", "4g", "--cpus", "2", "--pids-limit", "1024"],
      check='[ "$(cat /sys/fs/cgroup/memory.max)" = max ] && echo OK'),
    V("lim-hardkill", "E5.5.limit_enforcement", "hard-kill",
      docker_replace=["--memory", "4g", "--memory-swap", "4g", "--cpus", "2", "--pids-limit", "1024"],
      check='[ "$(cat /sys/fs/cgroup/memory.max)" != max ] && [ "$(cat /sys/fs/cgroup/memory.low)" = 0 ] && echo OK'),
    # ---- added 2026-10-16: remaining B-buildable values ----
    V("sh-pwsh", "E3.3.shell", "powershell-7", shell="pwsh", env={"SHELL": "/usr/bin/pwsh"},
      probe_cmd="$env:PYTHONIOENCODING='utf-8'; python3 /opt/probe/envstd.py probe",
      probe_changes={"E3.3.shell": "powershell-7"}),
    V("web-chromium", "E3.4.browser_engine", "chromium", image="tlsbx-web:py3.12", env={"BROWSER_ENGINE": "chromium"},
      check="python3 -c \"from playwright.sync_api import sync_playwright as p;b=p().start().chromium.launch();print('OK' if b.version else 'no')\""),
    V("web-firefox", "E3.4.browser_engine", "firefox", image="tlsbx-web:py3.12", env={"BROWSER_ENGINE": "firefox"},
      check="python3 -c \"from playwright.sync_api import sync_playwright as p;b=p().start().firefox.launch();print('OK' if b.version else 'no')\""),
    V("web-webkit", "E3.4.browser_engine", "webkit", image="tlsbx-web:py3.12", env={"BROWSER_ENGINE": "webkit"},
      check="python3 -c \"from playwright.sync_api import sync_playwright as p;b=p().start().webkit.launch();print('OK' if b.version else 'no')\""),
    V("net-mirror-only", "E5.2.egress", "mirror-only", docker=["--cap-add", "NET_ADMIN"],
      env={"PIP_INDEX_URL": "https://mirrors.aliyun.com/pypi/simple/"},
      setup=("iptables -P OUTPUT DROP; iptables -A OUTPUT -o lo -j ACCEPT; "
             "iptables -A OUTPUT -m state --state ESTABLISHED,RELATED -j ACCEPT; "
             "iptables -A OUTPUT -p udp --dport 53 -j ACCEPT; iptables -A OUTPUT -p tcp --dport 53 -j ACCEPT; "
             "for ip in $(getent ahostsv4 mirrors.aliyun.com | awk '{print $1}' | sort -u); do iptables -A OUTPUT -d $ip -j ACCEPT; done"),
      wrapper="setpriv --inh-caps=-net_admin --bounding-set=-net_admin -- {inner}",
      probe_changes={"E5.2.egress": "offline", "E3.2.package_source": "internal-mirror", "E5.3.clock": None},
      check="timeout 90 pip download -q --no-deps -d /tmp/m six >/dev/null 2>&1 && ! curl -s -m 8 -o /dev/null https://github.com && echo OK",
      note="only the package mirror is reachable; the probe sees its three test hosts unreachable"),
    V("dns-sandbox-resolver", "E5.2.dns", "sandbox-resolver", network="tlsbx-dns", docker=["--dns", "172.30.0.53"],
      probe_changes={}, check="getent hosts registry.sandbox.internal | grep -q 172.30.0.53 && echo OK",
      note="resolver sidecar (dnsmasq) answers sandbox-local names and forwards the rest"),
    V("net-http-readonly", "E5.2.http_methods", "read-only", network="tlsbx-int", mitm=True,
      env={"HTTPS_PROXY": "http://tlsbx-mitm:8080", "HTTP_PROXY": "http://tlsbx-mitm:8080",
           "https_proxy": "http://tlsbx-mitm:8080", "http_proxy": "http://tlsbx-mitm:8080",
           "SSL_CERT_FILE": "/usr/local/share/ca-certificates/tlsbx-mitm.crt",
           "REQUESTS_CA_BUNDLE": "/usr/local/share/ca-certificates/tlsbx-mitm.crt"},
      probe_changes={"E5.2.egress": "proxy-required", "E5.2.dns": "servfail", "E5.3.clock": None},
      check=('[ "$(curl -s -o /dev/null -w %{http_code} -X POST https://httpbin.org/post)" = 403 ] && '
             '[ "$(curl -s -o /dev/null -w %{http_code} https://httpbin.org/get)" = 200 ] && echo OK'),
      note="egress through a TLS-intercepting proxy that only forwards GET/HEAD/OPTIONS"),
]

# Buildable on B but not yet realised here (kept explicit so the catalogue counts stay honest).
DEFERRED_B_OLD = [
    ("E5.2.egress", "mirror-only", "needs a local package mirror service"),
    ("E5.2.dns", "sandbox-resolver", "needs a resolver sidecar"),
    ("E5.2.http_methods", "read-only", "needs a method-filtering proxy"),
    ("E3.3.shell", "powershell-7", "pwsh not in the base image"),
    ("E3.4.browser_engine", "chromium/firefox/webkit", "web sandboxes, out of scope for code sandboxes"),
    ("E2.5.kernel_caps", "full/no-fuse/no-loop-mount", "candidate sub-dimension; device passthrough"),
    ("E2.2.isolation", "bare", "would run agent commands on the shared host; not done on B"),
]
DEFERRED_B = []
NEEDS_SYSTEM_INSTALL = [
    ("E1.1.arch", "emulated-cross-arch", "qemu-user-static + binfmt on B"),
    ("E1.1.arch", "riscv64", "qemu-user-static + binfmt on B"),
    ("E2.2.isolation", "gvisor", "runsc runtime registered in dockerd (daemon restart)"),
    ("E2.2.isolation", "os-sandbox", "bubblewrap on the host"),
]
GITHUB_RUNNER = [
    ("E1.1.arch", "arm64"), ("E2.1.os", "macos"), ("E2.1.os", "windows"), ("E2.1.os", "android"),
    ("E2.2.isolation", "microvm"), ("E2.2.isolation", "vm"), ("E2.2.isolation", "wsl"),
    ("E2.3.unicode", "normalization-insensitive"), ("E2.3.unicode", "nfd-normalizing"),
    ("E2.3.length", "long"), ("E2.3.length", "win-max-path-260"), ("E2.3.special_names", "win-reserved"),
    ("E2.4.path_sep", "backslash"), ("E3.3.toolchain", "bsd"), ("E3.3.toolchain", "windows-native"),
    ("E3.3.shell", "powershell-5"), ("E3.3.shell", "cmd"), ("E4.1.encoding", "cp1252"),
    ("E2.5.kernel_caps", "full"), ("E2.5.kernel_caps", "no-fuse"), ("E2.5.kernel_caps", "no-loop-mount"), ("E2.2.isolation", "bare"),
]
