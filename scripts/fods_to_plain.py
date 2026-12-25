#!/usr/bin/env python3
"""Turn flat OpenDocument spreadsheets (.fods) into plain JSON, one file each.

Usage: fods_to_plain.py SOURCE_DIRECTORY OUTPUT_DIRECTORY

The script only copies what the files hold: the formulas, the values stored
beside them, the names and the settings of the calculation. It computes
nothing. docs/checks.md describes the form.
"""
import json
import pathlib
import sys
from xml.etree import ElementTree

TABLE = '{urn:oasis:names:tc:opendocument:xmlns:table:1.0}'
OFFICE = '{urn:oasis:names:tc:opendocument:xmlns:office:1.0}'
TEXT = '{urn:oasis:names:tc:opendocument:xmlns:text:1.0}'
CALC = '{urn:org:documentfoundation:names:experimental:calc:xmlns:calcext:1.0}'

# A cell repeated more often than this is the empty rest of a sheet.
LARGEST_REPEAT = 2000


def text_of(cell):
    """The paragraphs of a cell, as one text."""
    paragraphs = []
    for paragraph in cell.findall(TEXT + 'p'):
        parts = []

        def walk(node):
            if node.tag == TEXT + 's':
                parts.append(' ' * int(node.get(TEXT + 'c', '1')))
            elif node.tag == TEXT + 'tab':
                parts.append('\t')
            elif node.tag == TEXT + 'line-break':
                parts.append('\n')
            elif node.tag != OFFICE + 'annotation':
                parts.append(node.text or '')
                for child in node:
                    walk(child)
                    parts.append(child.tail or '')

        walk(paragraph)
        paragraphs.append(''.join(parts))
    return '\n'.join(paragraphs)


def value_of(cell):
    """The stored value of a cell, as [type, value]."""
    kind, value = stored_value_of(cell)
    return ['unknown', ''] if value is None else [kind, value]


def stored_value_of(cell):
    kind = cell.get(OFFICE + 'value-type')
    if cell.get(CALC + 'value-type') == 'error':
        # Some files lost the name of the error.
        return ['error', text_of(cell)] if text_of(cell) else ['unknown', '']
    if kind in ('float', 'percentage', 'currency'):
        return ['number', cell.get(OFFICE + 'value')]
    if kind == 'date':
        return ['date', cell.get(OFFICE + 'date-value')]
    if kind == 'time':
        return ['time', cell.get(OFFICE + 'time-value')]
    if kind == 'boolean':
        # A number shown as TRUE or FALSE is a "boolean" too.
        value = cell.get(OFFICE + 'boolean-value')
        return ['logical' if value in ('true', 'false') else 'number', value]
    if kind == 'string':
        stored, shown = cell.get(OFFICE + 'string-value'), text_of(cell)
        if stored == '' and shown.startswith(('#N/A', 'Err:', '#VALUE!')):
            return ['error', shown]
        return ['text', shown if stored is None else stored]
    return ['empty', '']


def cells_of(table):
    """The cells with a value or a formula, and the rows that are hidden."""
    cells, hidden, filtered = [], [], []
    row = 0
    for element in table.iter(TABLE + 'table-row'):
        rows = int(element.get(TABLE + 'number-rows-repeated', '1'))
        visibility = element.get(TABLE + 'visibility')
        if visibility and rows <= LARGEST_REPEAT:
            (filtered if visibility == 'filter' else hidden).extend(
                range(row + 1, row + rows + 1))
        column = 0
        for cell in element:
            if cell.tag not in (TABLE + 'table-cell',
                                TABLE + 'covered-table-cell'):
                continue
            columns = int(cell.get(TABLE + 'number-columns-repeated', '1'))
            formula = cell.get(TABLE + 'formula')
            kind, value = value_of(cell)
            if formula is not None or kind != 'empty':
                plain = {'type': kind, 'value': value}
                if formula is not None:
                    plain['formula'] = formula
                height = cell.get(TABLE + 'number-matrix-rows-spanned')
                if height is not None:
                    width = cell.get(TABLE + 'number-matrix-columns-spanned')
                    plain['matrix'] = [int(height), int(width)]
                if cell.get(CALC + 'spill') is not None:
                    plain['spill'] = True
                for down in range(min(rows, LARGEST_REPEAT)):
                    for right in range(min(columns, LARGEST_REPEAT)):
                        cells.append(dict(plain, row=row + down + 1,
                                          column=column + right + 1))
            column += columns
        row += rows
    return cells, hidden, filtered


def names_of(element, scope):
    names = []
    for expressions in element.findall(TABLE + 'named-expressions'):
        for name in expressions:
            formula = name.get(TABLE + 'expression')
            if formula is None:
                formula = '[' + name.get(TABLE + 'cell-range-address') + ']'
            names.append({'name': name.get(TABLE + 'name'), 'scope': scope,
                          'formula': formula,
                          'base': name.get(TABLE + 'base-cell-address')})
    return names


def workbook_of(path):
    root = ElementTree.parse(path).getroot()
    spreadsheet = root.find('.//' + OFFICE + 'spreadsheet')
    settings = {}
    for element in spreadsheet.findall(TABLE + 'calculation-settings'):
        for key, value in element.items():
            settings[key.split('}')[1]] = value
        for child in element:
            for key, value in child.items():
                settings[child.tag.split('}')[1] + ' ' + key.split('}')[1]] = value
    sheets = []
    names = names_of(spreadsheet, None)
    for table in spreadsheet.findall(TABLE + 'table'):
        name = table.get(TABLE + 'name')
        cells, hidden, filtered = cells_of(table)
        sheets.append({'name': name, 'cells': cells, 'hidden': hidden,
                       'filtered': filtered})
        names.extend(names_of(table, name))
    ranges = [{'name': found.get(TABLE + 'name'),
               'range': found.get(TABLE + 'target-range-address')}
              for found in spreadsheet.iter(TABLE + 'database-range')]
    return {'settings': settings, 'sheets': sheets, 'names': names,
            'databaseRanges': ranges}


def main(source, target):
    source, target = pathlib.Path(source), pathlib.Path(target)
    count = 0
    for path in sorted(source.rglob('*.fods')):
        folder = path.relative_to(source).parts[0]
        written = target / folder / (path.stem + '.json')
        written.parent.mkdir(parents=True, exist_ok=True)
        workbook = workbook_of(path)
        workbook['source'] = str(path.relative_to(source))
        with open(written, 'w', encoding='utf-8') as stream:
            json.dump(workbook, stream, ensure_ascii=False, sort_keys=True)
        count += 1
    print(count, 'workbooks written to', target)


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
