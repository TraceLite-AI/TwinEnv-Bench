# Host-to-host payout batch file — interface specification v3.0

Issued by: Corporate Banking, Cash Management Services. Supersedes v2.4.

## 1. Transmission

| item               | value                                                      |
|--------------------|------------------------------------------------------------|
| channel            | SFTP drop folder `/inbound/payouts` (credentials via RM)    |
| file name          | `PAYOUT_<run id>.txt`                                       |
| max. file size     | 20 MB, max. 50 000 detail records                           |
| code page          | 936                                                         |
| record separator   | CR LF                                                       |
| field separator    | `|` (vertical bar); fields must not contain `|`             |
| cut-off            | files received after 16:30 CST are value-dated next day     |
| acknowledgement    | `.ack` file in `/outbound/acks` within 15 minutes           |

## 2. Field formats

* Account number: 16–19 digits, no spaces.
* Payee name: as registered with the beneficiary bank, max. 40 characters.
* Amount: decimal, exactly two fractional digits, `.` as decimal point, no thousands separators (`1234.50`).
* Memo: free text, max. 60 characters, shown on the payee's statement.

## 3. Records (in this order)

| record  | layout                                          | occurs |
|---------|-------------------------------------------------|--------|
| header  | `H|<run id>|<number of D records>`              | 1      |
| detail  | `D|<account no>|<payee name>|<amount>|<memo>`   | 1..n   |
| trailer | `T|<number of D records>|<sum of all amounts>`  | 1      |

## 4. Changes from v2.4

* The trailer record is now **mandatory**; files without a trailer, or whose trailer count/sum do not
  match the detail records, are rejected as a whole (reason code `R17`).
