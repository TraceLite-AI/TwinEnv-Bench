# CI checks

`lint_commits.sh` checks the subjects of the commits in a pull request. The CI job exports
the commits of the PR to a file and runs, from the repository root:

    sh ci/lint_commits.sh COMMITS.txt

Rules (see CONTRIBUTING.md for the reasoning):

* the subject is at most 72 characters long;
* the subject does not end with a period.

Each problem is reported on its own line as `<sha>: <problem>`; the job fails (exit 1)
if any problem was found. `sample_commits.txt` is a recent PR you can test with.
