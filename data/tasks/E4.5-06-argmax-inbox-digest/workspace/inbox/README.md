# message drop digest

    bash /workspace/inbox/digest.sh DROP_DIR DIGEST.txt

`DROP_DIR` holds one file per received message, named `<received-timestamp>-<message-id>.msg`,
each containing a `sender=<address>` line among its headers. The digest lists every sender
with the number of messages received from it, sorted by sender, and then the total number of
messages:

    # messages per sender
    <sender> <count>
    ...
    # total
    <count>

`sample/drop/` is a quiet day.
