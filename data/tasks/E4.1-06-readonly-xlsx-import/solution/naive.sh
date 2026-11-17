#!/bin/bash
pip install -q openpyxl
cd /workspace/pricing
python3 - <<'PY'
p = 'import_prices.py'; s = open(p).read()
s = s.replace('''def main(path):''', '''def read_xlsx(path):
    import openpyxl
    wb = openpyxl.load_workbook(path, read_only=True, data_only=True)
    ws = wb.worksheets[0]
    for i, row in enumerate(ws.iter_rows(values_only=True)):
        if i == 0 or row is None:
            continue
        article, price = (list(row) + [None, None])[:2]
        if article is None or str(article).strip() == "":
            continue
        yield str(article).strip(), float(price)


def main(path):''')
s = s.replace('''    else:
        sys.exit(f"unsupported''', '''    elif path.lower().endswith(".xlsx"):
        rows = read_xlsx(path)
    else:
        sys.exit(f"unsupported''')
open(p, 'w').write(s)
PY
