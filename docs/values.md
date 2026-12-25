# Values and errors

| Value | In Pharo |
| --- | --- |
| number | a `Float` |
| text | a `String` |
| logical value | `true` or `false` |
| empty cell | `nil` |
| error | an `SFError` |
| array | an `SFArray` |
| a date or a time | a number |

A program may put an integer, a `Date`, a `Time` or a `DateAndTime` into a cell.
The formulas read it as a number.

## Dates

A date is the number of a day, and a time is a part of a day. The calendar of
the workbook says what day 1 is.

| Calendar | Day 1 | Who uses it |
| --- | --- | --- |
| `SFCalendar from1900` | 1 January 1900 | Excel; it has a 29 February 1900, which never was |
| `SFCalendar from1899` | 31 December 1899 | LibreOffice |
| `SFCalendar from1904` | 2 January 1904 | old workbooks of Excel for the Macintosh |

From 1 March 1900 the first two agree. Excel is the default.

```smalltalk
book := SFWorkbook new.
sheet := book addSheet: 'Sheet1'.
book valueOf: '=DATE(2024,2,29)'. "45351.0"
book valueOf: '=TEXT(60,"d mmmm yyyy")'. "'29 February 1900'"
book conventions: (SFConventions excel calendar: SFCalendar from1904; yourself).
book valueOf: '=DATE(2024,2,29)'. "43889.0"
```

## Conversion

An operator that needs a number converts a text such as `"12"`, `"1,234.5"`,
`"5%"` or `"2024-02-29"`, and `TRUE` is 1. In the cells of an area, `SUM` and the
functions like it read only the numbers.

In a comparison, a number is less than any text, and a text is less than any
logical value. Upper and lower case letters are equal.

```smalltalk
book valueOf: '="12"+1'. "13.0"
book valueOf: '="a">1000'. "true"
book valueOf: '="Lyon"="LYON"'. "true"
```

## Errors

An error is a value: a cell can have it, and a function that receives it
answers it. When there are several, the first one wins, from the left to the
right, and in an area along the rows.

```smalltalk
sheet at: 'A1' put: '=1/0'.
sheet at: 'A2' put: '=NA()'.
(book valueOf: '=A1+A2') code. "'#DIV/0!'"
(book valueOf: '=A2+A1') code. "'#N/A'"
book valueOf: '=IFERROR(A1,0)'. "0.0"
```

The `detail` of an error says what happened, when the library knows it. A
function that is missing has its name there, and never gives a wrong value.

```smalltalk
(book valueOf: '=WEBSERVICE("x")') detail. "'WEBSERVICE is not a function of this library'"
```

The errors are `#NULL!`, `#DIV/0!`, `#VALUE!`, `#REF!`, `#NAME?`, `#NUM!`,
`#N/A`, `#SPILL!` and `#CALC!` as in Excel, and `#CIRCULAR!` for a formula that
depends on itself.

## Limits

- An array larger than a sheet of Excel is `#VALUE!`, and one of more than
  20,000,000 values is `#CALC!`.
- The precision of a number is that of a `Float`, about 15 digits, as in Excel.
