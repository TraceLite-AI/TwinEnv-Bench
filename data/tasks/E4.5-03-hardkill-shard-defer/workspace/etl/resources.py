"""Resource view of the batch job (cgroup v2)."""

SMALLEST_SLOT = 256 * 2**20


def reserved_memory():
    """Memory the scheduler reserved for this job.

    We size work from the reservation (memory.low), not from the limit: memory above the
    reservation is only borrowed and can be reclaimed from us at any time. A job started
    without a reservation is treated like the smallest scheduler slot.
    """
    try:
        with open("/sys/fs/cgroup/memory.low") as f:
            v = f.read().strip()
    except OSError:
        return SMALLEST_SLOT
    if v == "max":
        return 1 << 62
    return int(v) or SMALLEST_SLOT
