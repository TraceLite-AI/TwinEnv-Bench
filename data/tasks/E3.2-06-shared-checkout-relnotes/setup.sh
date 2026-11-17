set -e
# who owns the shared checkouts on this host (the only difference between the cells): the job
# account itself, or the deploy account that publishes them read-only for everybody
if [ "$CELL" = target ]; then echo root > /etc/checkout-owner; else echo agent > /etc/checkout-owner; fi
python3 /opt/stage/setup_files/make_repo.py /workspace/relnotes/sample-repo 1 9
chown -R agent /workspace/relnotes/sample-repo
