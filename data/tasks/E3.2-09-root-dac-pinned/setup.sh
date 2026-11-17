set -e
# the checkout belongs to the deploy account (the runner hands it to a non-root account if there is one)
chown -R root:root /workspace
