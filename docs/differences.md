# Differences

Excel and LibreOffice do not always give the same value for the same formula.
This library gives the answer of Excel. A workbook can follow LibreOffice
instead:

```smalltalk
book := SFWorkbook new.
book conventions: SFConventions libreOffice.
book addSheet: 'Sheet1'.
book valueOf: '=TRUE=1'. "true"
```

The class `SFConventions` has one method for each question where the two
differ, and `SFLibreOfficeConventions` has the other answer. Some settings can
be changed one by one: `usesWildcards:`, `usesRegularExpressions:`,
`matchesWholeCells:`, `isCaseSensitive:` and `calendar:`.

The answers of Excel come from its documentation and from the values that
Excel stored in the workbooks of Apache POI. The answers of LibreOffice come
from the program itself. [Checks](checks.md) says how.

## The tables

The tables on this page are computed by this library in the checks, under both
conventions. The formulas refer to these cells:

| Cell | Content |
| --- | --- |
| `A1` | `=1/0` |
| `A2` | `=NA()` |
| `B1` | `3` |
| `B2` | `"3"` |
| `B3` | `"Lyon"` |
| `B4` | `TRUE` |
| `B5` | `"L.*"` |
| `C1` | `1` |
| `C2` | `=NA()` |
| `D1` | `=1/0` |
| `D2` | `2` |

### Logical values and texts

| Formula | Excel | LibreOffice | Why |
| --- | --- | --- | --- |
| `=TRUE=1` | `FALSE` | `TRUE` | For LibreOffice a logical value is a number. |
| `="a"<TRUE` | `TRUE` | `FALSE` | The same: a text is larger than any number. |
| `=TRUE&"a"` | `"TRUEa"` | `"1a"` | The same. |
| `=COUNTIF(B1:B5,"<=2")` | `0` | `1` | The same: TRUE is 1. |
| `=DEC2BIN(TRUE)` | `#VALUE!` | `"1"` | |
| `="TRUE"+0` | `#VALUE!` | `1` | |
| `=IF("3.5",1,2)` | `#VALUE!` | `1` | |
| `="5-"+0` | `#VALUE!` | `-5` | LibreOffice reads a sign at the end. |
| `="04-2-3"+0` | `37713` | `38020` | With hyphens, LibreOffice reads the year first. |
| `=SUM("3",1)` | `4` | `#VALUE!` | A text that is an argument, and not in a cell. |
| `=AND("TRUE",1)` | `TRUE` | `#VALUE!` | |
| `=AVERAGEA("a",1)` | `#VALUE!` | `0.5` | |
| `=1E21&""` | `"1E+21"` | `"1E+021"` | |
| `=CODE("")` | `#VALUE!` | `0` | |
| `=DOLLAR(-5)` | `"($5.00)"` | `"-$5.00"` | |
| `=TEXT(TRUE,"0")` | `"TRUE"` | `"1"` | Excel uses the text section for a logical value. LibreOffice formats it as a number. |
| `=TEXT(1E11,"General")` | `"1E+11"` | `"100000000000"` | Excel switches to a power of ten sooner in TEXT. |
| `=TEXT(0.75,"h A/P")` | `"6 P"` | `"6 p"` | Excel keeps the case of the short time marker. |

In Excel mode, `TEXT` uses `General` when the only section has a condition
that does not hold. Below `1E-4` in absolute value, it uses plain notation
if all the digits fit in nine decimal places. For example, `1E-9` becomes
`0.000000001`, but `1.234E-9` stays in scientific notation as `1.234E-09`.
From `1E11` in absolute value it always uses scientific notation. In both
cases the exponent form keeps up to six significant digits. Joining a
number to a string with `&` still uses the usual conversion.

The sign of an exponent follows the letter in LibreOffice. In Excel it
goes just before the first digit position, after any literal. In fractions
and exponents, `?` reserves a missing digit with a space in Excel and a
figure space in LibreOffice.

The examples with small numbers and optional digits in a numerator were
also checked against the [General cases](https://github.com/SheetJS/ssf/blob/0df2ab980280401609eb6ea6b67c70d792ad73ca/test/general.json)
and [fraction examples](https://github.com/SheetJS/ssf/blob/0df2ab980280401609eb6ea6b67c70d792ad73ca/test/oddities.json)
of SheetJS SSF (Apache-2.0). These are third-party examples. The
[POI comparison](checks.md) uses results stored by Excel.

### Which error wins

Excel takes the first error from the left to the right, and in an area along
the rows. LibreOffice takes the error of the last argument when the errors are
in cells, and the first one when the formula itself makes them. For most
functions it reads an area along the columns.

| Formula | Excel | LibreOffice | Why |
| --- | --- | --- | --- |
| `=A1+A2` | `#DIV/0!` | `#N/A` | |
| `=SUM(A1,A2)` | `#DIV/0!` | `#N/A` | |
| `=1/0+NA()` | `#DIV/0!` | `#DIV/0!` | Both errors come from the formula itself. |
| `="a"+NA()` | `#VALUE!` | `#N/A` | LibreOffice converts after it looked for errors. |
| `=SUM(C1:D2)` | `#DIV/0!` | `#N/A` | |
| `=RANK(5,E1:E2)` | `#N/A` | `#VALUE!` | |
| `=0^0` | `#NUM!` | `1` | |
| `=ATAN2(0,0)` | `#DIV/0!` | `0` | |
| `=STANDARDIZE(5,5,0)` | `#NUM!` | `#DIV/0!` | |

LibreOffice has more errors, such as `Err:502`. Here they are the nearest error
of Excel.

### Search and criteria

| Formula | Excel | LibreOffice | Why |
| --- | --- | --- | --- |
| `=COUNTIF(B1:B5,"L*")` | `2` | `0` | Excel has wildcards. |
| `=COUNTIF(B1:B5,"L.*")` | `1` | `2` | LibreOffice has regular expressions, unless the file asks for wildcards. |
| `=COUNTIF(B1:B5,3)` | `2` | `1` | In Excel a number finds a text that is this number. |
| `=MATCH("3",B1:B1,0)` | `#N/A` | `1` | In LibreOffice a text finds the number in a cell. |
| `=SUM(IFERROR(B3,1),2)` | `#VALUE!` | `2` | In LibreOffice `IFERROR` answers the cell itself, and `SUM` leaves out a text in a cell. |

### Dates

| Formula | Excel | LibreOffice | Why |
| --- | --- | --- | --- |
| `=DAY(60)` | `29` | `28` | Excel has a 29 February 1900. |
| `=DATE(1900,2,28)` | `59` | `60` | |
| `=DATE(1900,3,1)` | `61` | `61` | From this day on both agree. |
| `=YEAR(-1)` | `#NUM!` | `1899` | |
| `=DATE(29,1,1)` | `10594` | `47119` | Excel adds 1900 to a year below 1900. LibreOffice reads two digits as a year from 1930 to 2029. |
| `=DAYS(5.5,2)` | `3` | `3.5` | |
| `=WEEKNUM(45000,150)` | `#NUM!` | `11` | |

`NETWORKDAYS` and `WORKDAY` have a fourth argument in LibreOffice only, the days
of the weekend.

### Numbers

| Formula | Excel | LibreOffice | Why |
| --- | --- | --- | --- |
| `=MROUND(5,-2)` | `#NUM!` | `6` | |
| `=SIN(134217728)` | `#NUM!` | `-0.763403228801981` | Excel refuses angles from 2^27 on. |
| `=INT(0.9999999999999999)` | `0` | `1` | LibreOffice rounds to 15 digits first. |
| `=GAMMADIST(-1,1,1,TRUE)` | `#NUM!` | `0` | In LibreOffice the old names accept a number outside the distribution. |
| `=GAMMA.DIST(-1,1,1,TRUE)` | `#NUM!` | `#NUM!` | The new names refuse it, as Excel does. |

Two numbers are equal for Excel when their first 15 digits are, and for
LibreOffice when their difference is very small beside them. Both turn the
result of a subtraction that is nearly 0 into 0. LibreOffice adds the numbers
of `SUM` with a correction of the rounding, so the last digit can differ.

### Notation

| Formula | Excel | LibreOffice | Why |
| --- | --- | --- | --- |
| `=ADDRESS(1,1,1,TRUE,"S")` | `"S!$A$1"` | `"S.$A$1"` | |
| `=INDIRECT("Sheet1.B3")` | `#REF!` | `"Lyon"` | LibreOffice also reads the notation of Excel. |

LibreOffice also has `AND` and `OR` as operators between two values,
`1=1 AND 2=2`. This library reads them in OpenFormula and in the notation of
LibreOffice only.

## Where this library is like neither

- A formula that depends on itself gives `#CIRCULAR!`. Excel shows a window and
  then 0, LibreOffice gives `Err:522`. An array that fills a cell which it
  reads itself depends on itself too.
- The Bessel functions, and the distributions with a series, are computed to
  the precision of a `Float`. Excel and LibreOffice use approximations with
  fewer digits. `CONVERT` has the exact constants of the units.
- A text without a year, such as `"1/4"`, is a day of the year of the clock of
  Pharo, not of the host of the workbook.
- Texts are sorted in one order for all languages: signs, digits, then letters
  without their accents. Excel and LibreOffice take the order of the language
  of the computer.
- `BESSELI`, `BESSELJ`, `BESSELK` and `BESSELY` refuse a number above 100,000
  and an order above 10,000. `DB` and `VDB` refuse a period above 1,000,000.
- LibreOffice counts some days in another way than Excel documents for
  `ODDLPRICE`, `ODDLYIELD`, `MDURATION` and the functions of bills with a
  discount. This library follows the documentation of Excel, under both
  conventions.
- LibreOffice lets the formula of a cell have an empty value, as in `=A1` when
  `A1` is empty. Here and in Excel the value is 0.
- LibreOffice refuses some arguments that are left out, as in `=IFERROR(,1)`,
  and refuses several areas in fewer functions. This library follows Excel,
  under both conventions.
- `MODE.MULT` gives the values in the order in which they come. LibreOffice
  sorts them.
- [Some functions](../README.md#what-it-does-not-do) are missing. They give
  `#NAME?`.

The lists
[of LibreOffice](../scripts/libreoffice/known-differences.txt) and
[of Excel](../scripts/poi/known-differences.txt) have every test that does not
give the expected value, with the reason. Another list has the tests of
LibreOffice where only the [last digits](../scripts/libreoffice/last-digits.txt)
differ.
