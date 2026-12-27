# Spreadsheet Formulas

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-spreadsheet-formulas/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-spreadsheet-formulas/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

This library computes the formulas of spreadsheets in Pharo. Give it a sheet
of cells with values and formulas, and ask for the values. When a cell
changes, only what depends on it is computed again.

```smalltalk
book := SFWorkbook new.
sheet := book addSheet: 'Orders'.
sheet
	at: 'A1' put: 'Lyon';
	at: 'B1' put: 12;
	at: 'A2' put: 'Paris';
	at: 'B2' put: 30;
	at: 'A3' put: 'Lyon';
	at: 'B3' put: 5;
	at: 'D1' put: '=SUMIFS(B1:B3,A1:A3,"Lyon")';
	at: 'D2' put: '=XLOOKUP("Paris",A1:A3,B1:B3)'.
sheet valueAt: 'D1'. "17.0"
sheet valueAt: 'D2'. "30.0"
sheet at: 'B3' put: 8.
sheet valueAt: 'D1'. "20.0"
```

It has more than 500 [functions](docs/functions.md) of Excel and LibreOffice,
dynamic arrays that spill, `LET` and `LAMBDA`, names, tables, and references
to other sheets. It gives the answers of Excel. Where LibreOffice gives another one, a workbook
can follow LibreOffice instead.

It is written in Pharo and needs no other library or program.

## Install

```smalltalk
Metacello new
	baseline: 'SpreadsheetFormulas';
	repository: 'github://Gabriel-Darbord/pharo-spreadsheet-formulas:main/src';
	load.
```

This loads the group `Core`. The group `Tests` has the tests too, and
`Conformance` has the comparisons with LibreOffice and Excel.

## Documentation

- [A first sheet](docs/first-sheet.md): cells, names, tables, arrays that
  spill, cycles, the clock.
- [Formulas](docs/formulas.md): read, write, move and copy a formula, in the
  notation of Excel, of its files, or of OpenDocument.
- [Values and errors](docs/values.md): what a cell can hold, and which error
  wins.
- [Functions](docs/functions.md): every function, from the code.
- [Your own functions](docs/own-functions.md)
- [Your own cells](docs/own-cells.md): compute over a CSV file, over Pharo
  objects, or over the file format of another library.
- [Differences](docs/differences.md) between Excel, LibreOffice and this
  library.
- [Checks](docs/checks.md): how the values are compared with those of
  LibreOffice and Excel.
- [Changelog](CHANGELOG.md)

## What it does not do

- It does not read or write files of Excel or OpenDocument. A library that
  reads them can [give the cells](docs/own-cells.md#with-a-library-that-reads-xlsx).
- It has no user interface.
- It does not insert or delete rows and columns.
- Some functions are missing. A missing function gives `#NAME?`, and the detail
  of the error has its name. They are:
  - those that ask the outside, such as `WEBSERVICE`, `STOCKHISTORY`, `IMAGE`,
    `RTD`, the cubes, and macros;
  - `GROUPBY`, `PIVOTBY`, `GETPIVOTDATA`, `TRIMRANGE` and `FILTERXML`;
  - the forecasts with exponential smoothing, `FORECAST.ETS` and its family;
  - in LibreOffice, `CURRENT`, `MULTIPLE.OPERATIONS` and the prices of options,
    `OPT_…`.

## Other projects

- [Pharo-Spreadsheet](https://github.com/pharo-contributions/Pharo-Spreadsheet)
  is a Morphic widget that shows a grid of cells. It does not compute formulas.
- [Tabular](https://github.com/VincentBlondeau/Tabular) and
  [gt4excel](https://github.com/feenkcom/gt4excel) read files of Excel, and
  Tabular also writes them. They keep the formula as a text. They can give the
  cells that this library computes.
- [SpreadSheetTool](https://github.com/RenRenJuan/SpreadSheetTool) is a tool
  for Squeak whose cells compute Smalltalk expressions, not the formulas of
  spreadsheets.

## Licence

[MIT](LICENSE). The comparisons fetch test data of LibreOffice (MPL-2.0) and
Apache POI (Apache-2.0). This repository has no copy of it.
