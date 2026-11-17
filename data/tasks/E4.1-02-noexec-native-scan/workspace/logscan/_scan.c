#define _GNU_SOURCE
#include <stddef.h>
#include <string.h>

/* Number of '\n'-separated lines in buf[0..n) that contain needle. */
long count_lines_containing(const char *buf, size_t n, const char *needle)
{
    size_t m = strlen(needle);
    long count = 0;
    size_t i = 0;
    while (i < n) {
        const char *start = buf + i;
        const char *nl = memchr(start, '\n', n - i);
        size_t len = nl ? (size_t)(nl - start) : n - i;
        if (len >= m && memmem(start, len, needle, m) != NULL)
            count++;
        i += len + 1;
    }
    return count;
}
