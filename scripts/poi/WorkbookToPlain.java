import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.PathMatcher;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Stream;
import org.apache.poi.hssf.usermodel.HSSFWorkbook;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellType;
import org.apache.poi.ss.usermodel.FormulaError;
import org.apache.poi.ss.usermodel.Name;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.util.CellRangeAddress;

/**
 * Turns Excel workbooks (.xls) into plain JSON, one file each.
 *
 * Arguments: SOURCE_DIRECTORY OUTPUT_DIRECTORY PATTERN...
 *
 * The program only copies what the files hold: the formulas, the values that
 * Excel stored beside them, and the names. It computes nothing.
 * docs/checks.md describes the form.
 */
public class WorkbookToPlain {

    private final StringBuilder out = new StringBuilder();

    public static void main(String[] arguments) throws IOException {
        Path source = Path.of(arguments[0]);
        Path output = Path.of(arguments[1]);
        Files.createDirectories(output);
        List<Path> files = new ArrayList<>();
        for (int i = 2; i < arguments.length; i++) {
            PathMatcher matcher = source.getFileSystem().getPathMatcher("glob:" + arguments[i]);
            try (Stream<Path> all = Files.list(source)) {
                all.filter(file -> matcher.matches(file.getFileName()) && !files.contains(file)).sorted().forEach(files::add);
            }
        }
        for (Path file : files) {
            String name = file.getFileName().toString().replace(".xls", "");
            try (HSSFWorkbook workbook = new HSSFWorkbook(Files.newInputStream(file))) {
                WorkbookToPlain plain = new WorkbookToPlain();
                plain.write(workbook);
                Files.write(output.resolve(name + ".json"), plain.out.toString().getBytes(StandardCharsets.UTF_8));
            }
        }
        System.out.println(files.size() + " workbooks written");
    }

    private void write(HSSFWorkbook workbook) {
        out.append("{\"syntax\": \"Excel\", \"settings\": {\"dates from 1904\": \"").append(workbook.getInternalWorkbook().isUsing1904DateWindowing()).append("\"}, \"names\": [");
        String separator = "";
        for (Name name : workbook.getAllNames()) {
            if (name.isFunctionName() || name.getRefersToFormula() == null) {
                continue;
            }
            out.append(separator).append("{\"name\": ");
            text(name.getNameName());
            out.append(", \"formula\": ");
            text(name.getRefersToFormula());
            out.append(", \"base\": null, \"scope\": ");
            if (name.getSheetIndex() < 0) {
                out.append("null");
            } else {
                text(workbook.getSheetName(name.getSheetIndex()));
            }
            out.append('}');
            separator = ", ";
        }
        out.append("], \"sheets\": [");
        separator = "";
        for (Sheet sheet : workbook) {
            out.append(separator).append("{\"name\": ");
            text(sheet.getSheetName());
            out.append(", \"cells\": [");
            String comma = "";
            StringBuilder hidden = new StringBuilder();
            for (Row row : sheet) {
                if (row.getZeroHeight()) {
                    hidden.append(hidden.isEmpty() ? "" : ", ").append(row.getRowNum() + 1);
                }
                for (Cell cell : row) {
                    if (cell.getCellType() != CellType.BLANK) {
                        out.append(comma);
                        write(cell);
                        comma = ",\n";
                    }
                }
            }
            out.append("], \"hidden\": [").append(hidden).append("]}");
            separator = ", ";
        }
        out.append("]}\n");
    }

    private void write(Cell cell) {
        CellType type = cell.getCellType();
        out.append("{\"row\": ").append(cell.getRowIndex() + 1).append(", \"column\": ").append(cell.getColumnIndex() + 1);
        if (type == CellType.FORMULA) {
            type = cell.getCachedFormulaResultType();
            CellRangeAddress area = cell.isPartOfArrayFormulaGroup() ? cell.getArrayFormulaRange() : null;
            boolean isFirst = area == null || area.getFirstRow() == cell.getRowIndex() && area.getFirstColumn() == cell.getColumnIndex();
            if (isFirst) {
                out.append(", \"formula\": ");
                text(formula(cell));
            }
            if (area != null && isFirst) {
                int rows = area.getLastRow() - area.getFirstRow() + 1;
                int columns = area.getLastColumn() - area.getFirstColumn() + 1;
                out.append(", \"matrix\": [").append(rows).append(", ").append(columns).append(']');
            }
        }
        switch (type) {
            case NUMERIC -> value("number", Double.toString(cell.getNumericCellValue()));
            case BOOLEAN -> value("logical", Boolean.toString(cell.getBooleanCellValue()));
            case ERROR -> value("error", FormulaError.forInt(cell.getErrorCellValue()).getString());
            default -> value("text", cell.getStringCellValue());
        }
        out.append('}');
    }

    /** Some formulas are of a kind that POI cannot write. */
    private static String formula(Cell cell) {
        try {
            return "=" + cell.getCellFormula();
        } catch (RuntimeException error) {
            return "=?";
        }
    }

    private void value(String type, String value) {
        out.append(", \"type\": \"").append(type).append("\", \"value\": ");
        text(value);
    }

    private void text(String string) {
        out.append('"');
        for (char character : string.toCharArray()) {
            if (character == '"' || character == '\\') {
                out.append('\\').append(character);
            } else if (character < ' ') {
                out.append(String.format("\\u%04x", (int) character));
            } else {
                out.append(character);
            }
        }
        out.append('"');
    }
}
