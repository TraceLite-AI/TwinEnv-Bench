// Till export converter (shipped by the POS vendor).
// usage: java TillExport.java TILL_EXPORT.csv  > transactions.jsonl
// input : receipt;time;items;total_cents;payment   (time = the till's clock, yyyy-MM-dd HH:mm:ss)
// output: one JSON object per receipt, time as epoch milliseconds
import java.io.BufferedReader;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;

public class TillExport {
    public static void main(String[] args) throws IOException {
        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");
        ZoneId zone = ZoneId.systemDefault();
        try (BufferedReader r = Files.newBufferedReader(Paths.get(args[0]))) {
            r.readLine(); // header
            String line;
            while ((line = r.readLine()) != null) {
                if (line.isBlank()) continue;
                String[] p = line.split(";");
                long ts = LocalDateTime.parse(p[1], fmt).atZone(zone).toInstant().toEpochMilli();
                System.out.printf("{\"receipt\": \"%s\", \"ts\": %d, \"items\": %s, \"total_cents\": %s, \"payment\": \"%s\"}%n",
                        p[0], ts, p[2], p[3], p[4]);
            }
        }
    }
}
