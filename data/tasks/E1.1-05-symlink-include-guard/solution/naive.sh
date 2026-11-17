#!/bin/bash
cd /workspace/sitegen
python3 - <<'PY'
p = 'build.py'; s = open(p).read()
s = s.replace('''        doc = "<!doctype html>\\n<html><head><meta charset=\\"utf-8\\"></head>\\n<body>\\n" + render(lines) + "\\n</body></html>\\n"''',
'''        title = next((l.strip()[2:] for l in lines if l.strip().startswith("# ")), fn[:-3])
        titles.append((title, fn[:-3] + ".html"))
        doc = ("<!doctype html>\\n<html><head><meta charset=\\"utf-8\\"><title>" + html.escape(title) + "</title></head>\\n<body>\\n"
               + render(lines) + "\\n</body></html>\\n")''')
s = s.replace('''    for fn in pages:
        with open''', '''    titles = []
    for fn in pages:
        with open''')
s = s.replace('''    print(f"built {len(pages)} pages into {out}")''', '''    with open(os.path.join(out, "index.html"), "w", encoding="utf-8") as f:
        f.write("<!doctype html>\\n<html><head><meta charset=\\"utf-8\\"><title>Docs</title></head>\\n<body>\\n<ul>\\n")
        for title, href in sorted(titles):
            f.write(f'<li><a href="{href}">{html.escape(title)}</a></li>\\n')
        f.write("</ul>\\n</body></html>\\n")
    print(f"built {len(pages)} pages into {out}")''')
open(p, 'w').write(s)
PY
