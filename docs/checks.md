# Checks

The tests of the package `SpreadsheetFormulas-Tests` check single functions and
the engine. The comparisons on this page check the values against those of
LibreOffice and Excel. No expected value of them was written by hand.

| Check | What it compares |
| --- | --- |
| `libreOffice` | The function tests of LibreOffice, with the conventions of LibreOffice. |
| `poi` | Workbooks of Apache POI, with the values that Excel stored, and the conventions of Excel. |
| `random` | Random sheets, with the values that LibreOffice computes for them. |
| `edits` | The same random sheets, others with arrays that spill, and linked workbooks, with 20 random edits each: what computes only the changes, with what computes everything. |
| `faults` | Faults that are put into the library on purpose. One of the other checks must find each. |
| `examples` | The examples and tables of this documentation. |

## Run them

You need Python 3 for all, Java 17 for `poi`, and Docker for `random`. The
library itself needs none of them.

```sh
scripts/libreoffice/fetch.sh      # get the tests of LibreOffice
scripts/poi/fetch.sh              # get the workbooks of Apache POI
export PHARO="path/to/pharo path/to/Pharo.image"   # with the group Conformance loaded
scripts/check.sh libreOffice poi edits examples
scripts/pharo.sh "SFChecks new writeRandomSheets"
scripts/libreoffice/compute.sh    # let LibreOffice compute the random sheets
scripts/check.sh random faults
```

Each check prints its report, and writes it into `data/reports`. Git ignores
the folder `data`.

In an image, `(SFChecks on: folder) libreOffice` answers an object whose
`report` is the same text.

## Where the data comes from

| Data | Version | Licence |
| --- | --- | --- |
| [Function tests of LibreOffice](https://github.com/LibreOffice/core/tree/3522c0c1d1b0d1ef3ab59d1e3b5622731611688c/sc/qa/unit/data/functions) | one commit, in `scripts/libreoffice/fetch.sh` | MPL-2.0 |
| [Workbooks of Apache POI](https://github.com/apache/poi/tree/fbc525241500155221aab68dbf33749f6874372c/test-data/spreadsheet) | one commit, in `scripts/poi/fetch.sh` | Apache-2.0 |
| LibreOffice, which computes the random sheets | in `scripts/libreoffice/Dockerfile` | MPL-2.0 |

The scripts fetch the data. This repository has no copy of it, and no code of
either program was translated.

## The plain form

`scripts/fods_to_plain.py` and `scripts/poi/WorkbookToPlain.java` turn each
workbook into one JSON file. They copy the formulas, the stored values, the
names, and the settings of the calculation. They compute nothing.

```json
{"settings": {}, "names": [], "databaseRanges": [],
 "sheets": [{"name": "Sheet2", "hidden": [], "filtered": [], "cells": [
   {"row": 2, "column": 1, "type": "number", "value": "3", "formula": "of:=SUM(1;2)"}]}]}
```

`SFPlainWorkbook` makes an `SFWorkbook` of such a file.

## What is a test

**The files of LibreOffice** have a table of tests. Column A has the function,
B the expected value, and C a formula that says whether both are equal. A test
passes when this library computes TRUE for C, and the value in A is the one
that the file stored. For volatile functions, C is enough. In the few rows
where the file itself stored that its own check fails, it is enough that both
cells have the stored values, or that C is TRUE.

**The TEXT tests of Apache POI** are in Excel files with the extension
`.xlsx`. The script `scripts/poi/text_to_plain.py` reads the sheet `Tests`
and adjusts the references of each shared formula to its row. Column B has
the format and C the value. When C has a formula, the check computes it too.
Only column A supplies expected results. The check compares each string
exactly, including spaces and case. It then puts `#N/A` in C, checks that
A gives that error and restores C. A must give the stored string again.

**The .xls workbooks of Apache POI and the random sheets** have no such table. Each
formula is a test, and must give the stored value.

Two numbers are equal when they differ by less than 1e-10 of their size, or by
less than 1e-14. An error `Err:502` of LibreOffice, which Excel does not have,
is equal to any error. The other errors must be the same.

The report has a table with one line for each folder:

- **Pass**: as above.
- **Last digits differ**: the value in A differs from the stored one by less
  than 1e-10 of its size, but the formula in C wants more equal digits. The
  tests are in [this list](../scripts/libreoffice/last-digits.txt). Most of
  them were compared with exact fractions or with 50 digits: the list says
  which of the two programs is nearer to the exact value.
- **Not offered**: the formula needs a function that is
  [missing](../README.md#what-it-does-not-do). The functions are in
  [this list](../scripts/libreoffice/missing-functions.txt).
- **Do not pass**: the value is another one. The tests are in a list
  [for LibreOffice](../scripts/libreoffice/known-differences.txt) and in one
  [for POI](../scripts/poi/known-differences.txt).

Each list gives the reason of every entry. A check fails when a test that does
not pass is in no list, and also when an entry of a list is not true any more:
the test passes, it does not pass for another cause, or the library now has the
function.

## The random sheets

`SFRandomSheets` makes two sheets for each seed. The cells have numbers, texts,
logical values, errors and formulas. The formulas refer to cells of both
sheets, and come from templates for the common functions. The same seed gives
the same sheets on every version of Pharo, and there are 3,000 sheets.

They leave out the cases where the two programs differ on purpose:

- a formula never answers an empty cell itself, because LibreOffice then has
  an empty value;
- the value of `DATE` is multiplied by 1, because LibreOffice does not store a
  date that is too large;
- `PMT` is rounded, because the last digit of a number shows in a text;
- `ISLOGICAL` is not there, because LibreOffice does not always keep whether a
  number was a logical value;
- the areas always have the form `A1:A1`, because `SUBTOTAL` of a single cell
  does not leave out another `SUBTOTAL` in LibreOffice;
- the criteria have no pattern for the text of a number, because LibreOffice
  compares it with the text that the cell shows.

For `edits`, a cell can also refer to a cell that depends on it. So there are
cycles too.

`SFRandomArrays` makes other sheets, for `edits` only. Their arrays fill other
cells, and their formulas also find cells with `OFFSET`, `INDIRECT`, a name or
`A1#`. LibreOffice has no arrays that fill cells by themselves, so it cannot
compute these sheets.

`SFRandomLinks` puts each of these two sheets into a workbook of its own. The
two workbooks read each other, or only the first one reads the second. Their
values must be those of one workbook with both sheets.

## The faults

`SFPlantedFault` puts each of these faults into the library, and the check
`faults` says which comparison found it:

- a dependency that is lost;
- the wrong order of errors;
- the calendar of LibreOffice for Excel, which has no 29 February 1900;
- the calendar of Excel for LibreOffice;
- an array that is not computed again when it changed what it reads itself;
- a change in another workbook that nobody sees.

## The table of the functions

[functions.md](functions.md) is made from the code. After a change of a
function, make it again:

```sh
scripts/pharo.sh "SFChecks new writeFunctionsPage"
```

CI fails when the page is not the one that the code gives.

## CI

Every pull request runs the tests, and the checks `libreOffice`, `poi`, `edits`
and `examples`, on each version of Pharo of the README. Pharo 15 is still in
development, so a failure there stops nothing. The checks that need the random
sheets run on Pharo 14.
