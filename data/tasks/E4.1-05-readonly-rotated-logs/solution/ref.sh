#!/bin/bash
cd /workspace/logstats
python3 - <<'PY'
p = 'parse_log.py'; s = open(p).read()
s = s.replace('def main(path):', 'def main(path, component=None):')
s = s.replace('if m and m.group(2) == "ERROR":', 'if m and m.group(2) == "ERROR" and (component is None or m.group(3) == component):')
s = s.replace('    main(sys.argv[1])', '    main(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else None)')
# read from stdin when the path is "-" so compressed logs can be streamed (no temp file needed)
s = s.replace('    with open(path, encoding="utf-8", errors="replace") as f:',
              '    f = sys.stdin if path == "-" else open(path, encoding="utf-8", errors="replace")\n    with f:')
open(p, 'w').write(s)
p = 'errors_by_hour.sh'; s = open(p).read()
s = s.replace('DIR="$1"\n', 'DIR="$1"\nCOMPONENT="${2:-}"\n')
s = s.replace('''      tmp=$(mktemp)
      gzip -dc "$f" > "$tmp"
      python3 "$HERE/parse_log.py" "$tmp"
      rm -f "$tmp"''', '''      gzip -dc "$f" | python3 "$HERE/parse_log.py" - ${COMPONENT:+"$COMPONENT"}''')
s = s.replace('python3 "$HERE/parse_log.py" "$f"', 'python3 "$HERE/parse_log.py" "$f" ${COMPONENT:+"$COMPONENT"}')
open(p, 'w').write(s)
PY
