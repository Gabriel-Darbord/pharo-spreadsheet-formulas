# A first sheet

## Cells

A workbook has sheets, and a sheet has cells. A text that begins with `=` is a
formula.

```smalltalk
book := SFWorkbook new.
sheet := book addSheet: 'Loan'.
sheet
	at: 'A1' put: 200000;
	at: 'A2' put: 0.03;
	at: 'A3' put: '=PMT(A2/12,240,-A1)'.
sheet valueAt: 'A3'. "1109.19..."
sheet at: 'A3'. "=PMT(A2/12,240,-A1)"
```

`at:` answers what somebody put into the cell, and `valueAt:` answers its
value. The value of an area is an array.

```smalltalk
(sheet valueAt: 'A1:A2') asRows. "#(#(200000.0) #(0.03))"
```

`row:column:put:` and `valueAtRow:column:` do the same with numbers.

`valueOf:` computes a formula that is in no cell.

```smalltalk
book valueOf: '=ROUND(Loan!A3,1)'. "1109.2"
```

## When a value is computed

A formula is computed when somebody asks for its value. After a change, only
the cells that depend on it are computed again, and again only when somebody
asks. `compute` computes all that is waiting.

```smalltalk
sheet at: 'A2' put: 0.04.
sheet valueAt: 'A3'. "1211.9..."
```

The depth of a chain of formulas does not matter: the computation does not use
the stack of Pharo for it.

## Other sheets, names and tables

```smalltalk
rates := book addSheet: 'Rates'.
rates at: 'A1' put: 'City'; at: 'B1' put: 'Rate'.
rates at: 'A2' put: 'Lyon'; at: 'B2' put: 0.2.
rates at: 'A3' put: 'Paris'; at: 'B3' put: 0.3.
sheet at: 'B1' put: '=Rates!B2*10'.
sheet valueAt: 'B1'. "2.0"

book define: 'Rate' as: '=Rates!$B$3'.
book valueOf: '=Rate*100'. "30.0"

book defineTable: 'Cities' area: 'Rates!A1:B3'.
book valueOf: '=SUM(Cities[Rate])'. "0.5"
```

## Arrays that spill

When the value of a formula is an array, it fills the cells below and to the
right, as in Excel since 2019. `D1#` is the area that it fills.

```smalltalk
sheet at: 'D1' put: '=SEQUENCE(3)*10'.
sheet valueAt: 'D3'. "30.0"
book valueOf: '=SUM(Loan!D1#)'. "60.0"
```

When a cell in the way has something, the formula gives `#SPILL!`.

`at:putArrayFormula:` is the older kind, which Excel enters with
Ctrl+Shift+Enter: the array fills the area that you choose.

```smalltalk
sheet at: 'F1:G2' putArrayFormula: '={1,2;3,4}*2'.
sheet valueAt: 'G2'. "8.0"
```

## Links to other workbooks

A formula reads another workbook by the name that `link:to:` gives to it.

```smalltalk
prices := SFWorkbook new.
(prices addSheet: 'List') at: 'A1' put: 12.
book link: 'Prices.xlsx' to: prices.
book valueOf: '=[Prices.xlsx]List!A1*2'. "24.0"
```

Two workbooks can also read each other. They are then computed as if their
sheets were in one workbook.

## LET and LAMBDA

```smalltalk
book valueOf: '=LET(x,5,y,x*2,x+y)'. "15.0"
book define: 'TAX' as: '=LAMBDA(price,price*1.2)'.
book valueOf: '=TAX(100)'. "120.0"
```

## Cycles

A formula that depends on itself gives the error `#CIRCULAR!`. This error is
of this library: Excel shows a window and then 0.

```smalltalk
sheet at: 'H1' put: '=H2/2+1'.
sheet at: 'H2' put: '=H1'.
(sheet valueAt: 'H1') code. "'#CIRCULAR!'"
```

A workbook can compute a cycle again and again instead, until the values
change less than `maximumChange`, or `maximumIterations` times.

```smalltalk
book isIterative: true.
(sheet valueAt: 'H1') roundTo: 0.01. "2.0"
```

## The clock and random numbers

`NOW`, `TODAY`, `RAND` and the other volatile functions ask the host of the
workbook. Their cells are computed again after each change, and after
`recalculate`. A test gives the workbook a host whose clock stands still.

```smalltalk
book host: (SFFixedHost now: (DateAndTime fromString: '2024-02-29T12:00:00') seed: 42).
book valueOf: '=TEXT(NOW(),"yyyy-mm-dd hh:mm")'. "'2024-02-29 12:00'"
```
