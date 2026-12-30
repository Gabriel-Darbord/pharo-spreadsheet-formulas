# Changelog

## Unreleased

- Keep the text that Excel shows after a formula is computed again. `TEXT`
  follows Excel for exponents, fractions, conditional formats, `General`,
  logical values and elapsed times.
- Read, write, move and copy formulas in the notations of Excel (A1, R1C1 and
  the one of its files), LibreOffice and OpenFormula.
- Compute the cells of a workbook. After a change, only what depends on it is
  computed again. Cycles are found, and can be computed by iteration.
- The functions of Excel and most of those of LibreOffice, with arrays that
  spill, `LET` and `LAMBDA`. A program can add its own.
- Follow Excel by default, or LibreOffice when the workbook asks for it, with
  the calendars of 1900, 1899 and 1904.
- Compute over cells from elsewhere: a CSV text, Pharo objects, or a class of
  your own.
- Comparisons with the function tests of LibreOffice, with values that Excel
  stored, and with LibreOffice on random sheets.
