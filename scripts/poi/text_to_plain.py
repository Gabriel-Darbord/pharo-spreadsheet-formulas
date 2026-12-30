"""Copy the TEXT tests of Apache POI into the plain form used by SFChecks.

Only for these workbooks. Tests is sheet2. A has TEXT, B has its format
and C has its value, sometimes an arithmetic formula. See docs/checks.md.
"""

import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from zipfile import ZipFile


BOOKS = ("DateFormat", "ElapsedFormat", "FormatChoice", "FormatCondition",
         "GeneralFormat", "NumberFormatApprox", "NumberFormat", "TextFormat")


def formula(element, row, shared):
    """Shared groups run down one column. All references are relative."""
    if element.get("t") != "shared":
        return element.text
    group = element.attrib["si"]
    if element.text:
        shared[group] = row, element.text
    first, source = shared[group]

    def move(match):
        return match[1] + str(int(match[2]) + row - first)

    return re.sub(r"([BC])(\d+)", move, source)


def tests(book):
    strings = ["".join(item.itertext()) for item in
               ET.fromstring(book.read("xl/sharedStrings.xml"))]
    sheet = ET.fromstring(book.read("xl/worksheets/sheet2.xml"))
    shared = {}
    for cell in sheet.findall(".//{*}c"):
        address = cell.attrib["r"]
        column, row = address[0], int(address[1:])
        if column not in "ABC" or row == 1:
            continue
        entry = dict(row=row, column="ABC".index(column) + 1)
        value = cell.findtext("{*}v")
        expression = cell.find("{*}f")
        if expression is not None:
            entry["formula"] = "=" + formula(expression, row, shared)
        if column == "A":
            if expression is None:
                continue
            if not entry["formula"].startswith("=TEXT(") or cell.get("t") != "str" or value is None:
                raise ValueError(f"{book.filename} {address} needs TEXT with a stored string")
            yield dict(entry, type="text", value=value)
        elif expression is not None:
            # Compute the input. Its stored value is not a test.
            yield dict(entry, type="unknown", value=None)
        elif cell.get("t") == "s":
            yield dict(entry, type="text", value=strings[int(value)])
        elif cell.get("t") == "b":
            yield dict(entry, type="logical", value="true" if value == "1" else "false")
        elif value:
            yield dict(entry, type="number", value=value)


def main(source, output):
    output.mkdir(parents=True, exist_ok=True)
    total = 0
    for name in BOOKS:
        path = source / (name + "Tests.xlsx")
        with ZipFile(path) as book:
            workbook = ET.fromstring(book.read("xl/workbook.xml"))
            dates = workbook.find("{*}workbookPr").get("date1904") == "1"
            cells = list(tests(book))
        total += sum(cell["column"] == 1 for cell in cells)
        plain = dict(syntax="Excel", settings={"dates from 1904": str(dates).lower()},
                     sheets=[dict(name="Tests", cells=cells)])
        (output / (path.stem + ".json")).write_text(json.dumps(plain), encoding="utf-8")
    if total != 1021:
        raise ValueError(f"Expected 1021 TEXT formulas, found {total}")
    print(f"{total} TEXT formulas in {len(BOOKS)} workbooks written")


if __name__ == "__main__":
    main(*map(Path, sys.argv[1:]))
