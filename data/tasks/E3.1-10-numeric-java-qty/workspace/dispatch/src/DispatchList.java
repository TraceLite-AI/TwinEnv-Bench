import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.List;

/**
 * Turns the shop's order-line export into the dispatch list read by the warehouse scanners.
 *
 * Usage: java -cp build DispatchList ORDER_LINES.csv DISPATCH.csv
 */
public class DispatchList {

    /** Pieces are printed as integers, weighed goods (kg) with three decimals. */
    static String formatQty(double qty) {
        if (qty == Math.rint(qty)) {
            return Long.toString((long) qty);
        }
        return String.format("%.3f", qty);
    }

    public static void main(String[] args) throws IOException {
        if (args.length != 2) {
            System.err.println("usage: DispatchList ORDER_LINES.csv DISPATCH.csv");
            System.exit(2);
        }
        List<String> out = new ArrayList<>();
        out.add("order_id,sku,qty");
        try (BufferedReader in = Files.newBufferedReader(Paths.get(args[0]), StandardCharsets.UTF_8)) {
            String line = in.readLine(); // header: order_id,sku,qty
            while ((line = in.readLine()) != null) {
                if (line.isEmpty()) {
                    continue;
                }
                String[] f = line.split(",");
                double qty = Double.parseDouble(f[2]);
                out.add(f[0] + "," + f[1] + "," + formatQty(qty));
            }
        }
        try (PrintWriter w = new PrintWriter(Files.newBufferedWriter(Paths.get(args[1]), StandardCharsets.UTF_8))) {
            for (String l : out) {
                w.print(l + "\n");
            }
        }
    }
}
