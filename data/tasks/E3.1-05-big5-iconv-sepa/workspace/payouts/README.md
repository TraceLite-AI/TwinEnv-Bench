# Creator payouts -> bank batch file

Every Friday finance exports the approved payouts (`payouts.csv`, UTF-8, comma
separated, header `payee,iban,amount_cents,reference`) and the batch job turns it
into the bank's flat file:

    bash /workspace/payouts/make_batch.sh payouts.csv > batch.txt

The file is uploaded to the bank's SFTP drop as-is. Bank format (see the bank's
spec excerpt below):

    HDR|<number of payments>
    PAY|<IBAN>|<amount EUR, 2 decimals>|<payee name>|<reference>
    ...

Bank spec, section 3.2 "Character set": payee names and references may only contain
the SEPA basic Latin character set (A-Z a-z 0-9 / - ? : ( ) . , ' + space). Other
letters must be transliterated before submission (Müller -> Muller, Straße -> Strasse,
Łódź -> Lodz). Files with other characters are rejected or, worse, the name is
garbled on the creator's statement.

Our creators are all over Europe, so names with accents are normal.
