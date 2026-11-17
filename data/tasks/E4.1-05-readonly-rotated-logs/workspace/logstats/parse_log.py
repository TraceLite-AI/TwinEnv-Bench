"""Print the hour (YYYY-MM-DDTHH) of every ERROR line in one plain-text log file."""
import re
import sys

LINE = re.compile(r"^(\d{4}-\d{2}-\d{2}T\d{2}):\d{2}:\d{2}(?:\.\d+)?Z (\w+) \[([^\]]+)\] ")


def main(path):
    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            m = LINE.match(line)
            if m and m.group(2) == "ERROR":
                print(m.group(1))


if __name__ == "__main__":
    main(sys.argv[1])
