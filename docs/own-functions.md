# Your own functions

## With a block

Copy the library, add the function, and give the library to a workbook.

```smalltalk
library := SFLibrary default copy.
library add: (SFFunction signature: 'HYPOTENUSE(a:number, b:number)' do: [ :a :b | (a * a + (b * b)) sqrt ]).
book := SFWorkbook new.
book addSheet: 'Sheet1'.
book library: library.
book valueOf: '=HYPOTENUSE(3,4)'. "5.0"
```

## With a class

For more functions, make a subclass of `SFFunctions`. Each method with the
pragma `formula:` is a function, and the comment of the method is its
documentation.

```squeak
SFFunctions << #MyFunctions
	package: 'MyPackage'

twice: number
	"Twice the number."

	<formula: 'TWICE(number:number)'>
	^ number * 2
```

`SFLibrary default` has the functions of all these subclasses. It keeps what it
found, so send `SFLibrary reset` after you add a method.

A method stops with an error by `self failNumber`, `self failValue`,
`self failNotAvailable`, `self failDivision` or `self failReference`. A Pharo
error of arithmetic becomes `#DIV/0!` or `#NUM!`.

## The signature

After the name of each argument comes its type. The library converts the value
before the call, as a spreadsheet does, and an error in an argument is the
answer of the function.

| Type | What the method receives |
| --- | --- |
| `number`, `integer`, `text`, `logical`, `date` | One converted value. When the formula has an array there, the function is called for each value, and the answer is an array. |
| `value` | One value of any type. |
| `numbers`, `values` | All the numbers or values of the arguments, in one collection. |
| `matrix`, `numberMatrix` | An `SFArray`, or an area, which answers the same messages. |
| `reference`, `areas` | The reference itself. |
| `any` | The value as it is, errors too. |
| `function` | A `LAMBDA`. |

After the type may come:

- `...`: the argument can be repeated, and the method receives a collection;
- `=5`: the value when the argument is left out;
- `?`: the argument can be left out, and is `nil` then;
- `-> array` after the closing parenthesis: the function answers an array.

A method with the pragma `<volatile>` is computed again after each change.

The functions of the library are written in the same way, so any method of a
subclass of `SFFunctions` is an example.
