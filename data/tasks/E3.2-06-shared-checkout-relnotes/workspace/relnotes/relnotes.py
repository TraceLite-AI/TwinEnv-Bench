#!/usr/bin/env python3
"""Print the release notes between two tags of a checkout.

Usage: relnotes.py CHECKOUT FROM_TAG TO_TAG
"""
import subprocess
import sys


def git(checkout, *args):
    return subprocess.run(["git", "-C", checkout, *args], check=True, capture_output=True, text=True).stdout


def main(checkout, old, new):
    print(f"## Changes {old}..{new}")
    print()
    for line in git(checkout, "log", "--reverse", "--format=%h%x09%s", f"{old}..{new}").splitlines():
        short, subject = line.split("\t", 1)
        print(f"- {subject} ({short})")


if __name__ == "__main__":
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    main(*sys.argv[1:])
