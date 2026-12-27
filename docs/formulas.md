# Formulas

An `SFFormula` is a formula that was read, and the cell for which it was read.
The library can read, write, move and copy formulas without a workbook.

```smalltalk
formula := SFFormula fromString: '=SUM( A1:B2 ,$C$3)*10%' at: 'D4'.
formula text. "'=SUM( A1:B2 ,$C$3)*10%'"
```

A formula that is written back is the same formula, with its spaces.

## Copy and move

A copy changes the relative references, as when you copy a cell. A move does
not change them, as when you cut a cell.

```smalltalk
(formula copiedTo: 'E5') text. "'=SUM( B2:C3 ,$C$3)*10%'"
(formula movedTo: 'E5') text. "'=SUM( A1:B2 ,$C$3)*10%'"
```

A reference that leaves the sheet becomes `#REF!`.

```smalltalk
((SFFormula fromString: '=A1' at: 'B2') copiedTo: 'B1') text. "'=#REF!'"
```

## Notations

The same formula has several ways to be written. `SFSyntax` has one for each.

| Syntax | Where it is used | Example |
| --- | --- | --- |
| `SFSyntax excel` | What a person types into Excel. This is the default. | `=XLOOKUP(A1,Data!B:B,C:C)` |
| `SFSyntax excelFile` | In the files of Excel, where newer functions have a prefix. | `=_xlfn.XLOOKUP(A1,Data!B:B,C:C)` |
| `SFSyntax excelR1C1` | Excel with the notation R1C1. | `=RC[-1]*2` |
| `SFSyntax calc` | What a person types into LibreOffice with English settings. | `=SUM(A1,$Data.B1)` |
| `SFSyntax openFormula` | In OpenDocument files (OpenFormula, part 4 of ODF 1.3). | `of:=SUM([.A1];[$Data.B1])` |

`textIn:` writes a formula in another notation.

```smalltalk
formula := SFFormula fromString: '=SUM(A1,Data!$B$1:$B$9)' at: 'C1'.
formula textIn: SFSyntax excelR1C1. "'=SUM(RC[-2],Data!R1C2:R9C2)'"
formula textIn: SFSyntax calc. "'=SUM(A1,$Data.$B$1:$B$9)'"
formula textIn: SFSyntax openFormula. "'of:=SUM([.A1];[$Data.$B$1:.$B$9])'"
(SFFormula fromString: 'of:=[.A1]*2' syntax: SFSyntax openFormula) textIn: SFSyntax excel. "'=A1*2'"
```

The words of the functions are always English, the decimal separator is a
point, and the arguments have a comma between them, or a semicolon in
OpenFormula.

## What can be in a formula

- numbers, texts, `TRUE`, `FALSE`, errors such as `#N/A`, arrays such as
  `{1,2;3,4}`;
- references: `A1`, `$A$1`, `A1:B9`, `B:B`, `3:5`, `Sheet2!A1`,
  `'My sheet'!A1`, `Sheet1:Sheet3!A1`, `[Prices.xlsx]Data!A1`, `D1#`;
- tables: `Sales[Amount]`, `Sales[[#Totals],[Amount]]`, `[@Amount]`;
- names, and calls of functions, also of the value of a `LAMBDA`:
  `LAMBDA(x,x+1)(2)`;
- the operators `:`, the space (intersection), `,` (union), `%`, `^`, `*`, `/`,
  `+`, `-`, `&`, `=`, `<>`, `<`, `>`, `<=`, `>=`, and `@` for one value of
  an array.

As in Excel, `-2^2` is 4 and `2^3^2` is 64.

A text that is no formula signals an `SFSyntaxError`, which knows the position
of the mistake.
