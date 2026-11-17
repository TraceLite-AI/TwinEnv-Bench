# Weekly hours report

Every Monday the payroll host runs

    bash /workspace/timesheet/hours_report.sh /srv/tt/export-<week>.csv > /srv/payroll/hours-<week>.csv

* Input: time-tracking export, header line `date,employee,project,hours`, one line per booking.
* Output: CSV with a header, one row per employee (sorted by employee id), consumed by the payroll
  import (plain comma-separated values).

`sample/export-w27.csv` is last week's export.
