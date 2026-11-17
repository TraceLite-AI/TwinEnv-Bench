# release notes

    python3 /workspace/relnotes/relnotes.py CHECKOUT FROM_TAG TO_TAG

prints the release notes for the commits after `FROM_TAG` up to `TO_TAG` of the checkout, oldest
first, as Markdown on standard output:

    ## Changes v1..v2

    - <subject> (<abbreviated hash>)

The job only reads the checkout. `sample-repo/` is a small checkout with the tags `v1` and `v2`.
