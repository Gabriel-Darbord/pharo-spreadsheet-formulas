# Your own cells

A sheet asks an `SFCells` for the content of its cells. The default one keeps
them in memory. Give the sheet another one, and the formulas compute over your
data without a copy.

## A CSV text

A field that begins with `=` is a formula, as when Excel opens the file.

```smalltalk
book := SFWorkbook new.
book addSheet: 'Sales' cells: (SFCSVCells fromString: 'Lyon,12
Paris,30
Total,=SUM(B1:B2)').
book valueAt: 'Sales!B3'. "42.0"
```

`fromString:separator:` reads other separators.

## Pharo objects

One row for each object, and one column for each selector or block. The first
row has the names of the columns.

```smalltalk
points := { 1@2. 3@4 }.
book addSheet: 'Points' cells: (SFObjectCells on: points columns: { #x. #y. 'product' -> [ :point | point x * point y ] }).
book valueOf: '=SUM(Points!C2:C3)'. "14.0"
```

The engine does not see when an object changes. Send `changed` to the sheet,
and its cells are read again.

## Your own subclass

A subclass of `SFCells` answers three messages:

| Message | Answer |
| --- | --- |
| `contentAtRow:column:` | a number, a text, `true`, `false`, a date, an `SFError`, an `SFFormula`, or `nil` for an empty cell |
| `rowCount` | the last row that has something |
| `columnCount` | the last column that has something |

It may also answer `row:column:put:` when the cells can change, `contentsDo:`
when there is a faster way to go through them, and `isRowHidden:` and
`isRowFiltered:` for `SUBTOTAL` and `AGGREGATE`.

A formula must be an `SFFormula`, not a text:

```squeak
contentAtRow: row column: column

	| text |
	text := rows at: row column: column.
	^ (text beginsWith: '=')
		  ifTrue: [ SFFormula fromString: text syntax: SFSyntax excelFile row: row column: column ]
		  ifFalse: [ text ]
```

Change a cell through the sheet, by `at:put:`. When the cells changed in
another way, send `changedRow:column:` to the sheet for one cell, or `changed`
for all.

## With a library that reads XLSX

This library does not read files, and depends on no library that does. The two
meet in a subclass of `SFCells` that has a worksheet of the file:

| In the file | For this library |
| --- | --- |
| the value of a cell (`v`), the shared texts | what `contentAtRow:column:` answers |
| a formula (`f`) | `SFFormula fromString:syntax:row:column:` with `SFSyntax excelFile`, which knows the prefix `_xlfn.` |
| a shared formula (`t="shared"`) | the first formula, then `copiedToRow:column:` for the other cells |
| an array formula (`t="array"`) | `at:putArrayFormula:` of the sheet, for its area `ref` |
| defined names | `define:as:` of the workbook |
| tables | `defineTable:area:` of the workbook |
| `date1904` | `SFConventions excel calendar: SFCalendar from1904; yourself` |
| hidden and filtered rows | `isRowHidden:` and `isRowFiltered:` |
| the value stored beside a formula | nothing: it is computed. A test can compare the two. |

To write the file, take `valueAtRow:column:` of the sheet for the stored value,
and `textIn: SFSyntax excelFile` of the formula.
