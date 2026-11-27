"""Read one sheet of a work-log workbook into worklog JSON.

Preview the layout first:
    uv run --with openpyxl python3 read_worklog.py BOOK.xlsx --sheet 202610 --preview
Then read it with the columns you found:
    uv run --with openpyxl python3 read_worklog.py BOOK.xlsx --sheet 202610 \
        --date-col A --content-col C --hours-col D > worklog.json
"""

import argparse
import json
import re
import sys
from datetime import date, datetime

import openpyxl
from openpyxl.utils import column_index_from_string

PREVIEW_ROWS = 8
URL_PATTERNS = [
    re.compile(r"https?://[^/\s]+\.atlassian\.net/browse/(?P<key>[A-Z][A-Z0-9_]+-\d+)"),
    re.compile(r"https?://[^/\s]+\.backlog\.(?:com|jp)/view/(?P<key>[A-Z][A-Z0-9_]+-\d+)"),
    re.compile(r"https?://github\.com/(?P<repo>[\w.-]+/[\w.-]+)/(?:issues|pull)/(?P<number>\d+)"),
]
ANY_URL = re.compile(r"https?://[\x21-\x7e]+")
TEXT_PATTERNS = [
    re.compile(r"(?P<repo>[\w.-]+/[\w.-]+)#(?P<number>\d+)"),
    re.compile(r"(?<![\w/])(?P<key>[A-Z][A-Z0-9_]+-\d+)\b"),
    re.compile(r"(?<![\w/])#(?P<number>\d+)\b"),
]
DATE_FORMATS = ("%Y-%m-%d", "%Y/%m/%d", "%Y.%m.%d")


def ref_key(match: re.Match) -> str:
    groups = match.groupdict()
    if groups.get("key"):
        return groups["key"]
    return f"{groups.get('repo') or ''}#{groups['number']}"


def refs_from_url(url: str) -> tuple[str, str]:
    for pattern in URL_PATTERNS:
        match = pattern.match(url)
        if match:
            return ref_key(match), url
    return url, url


def refs_from_text(text: str) -> tuple[list[str], dict[str, str]]:
    """Return the ticket keys in the text, plus the URL of each key written as a link."""
    keys: list[str] = []
    urls: dict[str, str] = {}
    for url in ANY_URL.findall(text):
        key, url = refs_from_url(url.rstrip(").,、。"))
        keys.append(key)
        urls[key] = url
    remaining = ANY_URL.sub(" ", text)
    for pattern in TEXT_PATTERNS:
        for match in pattern.finditer(remaining):
            keys.append(ref_key(match))
        remaining = pattern.sub(" ", remaining)
    return keys, urls


def parse_date(value) -> date | None:
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, date):
        return value
    for date_format in DATE_FORMATS:
        try:
            return datetime.strptime(str(value).strip(), date_format).date()
        except ValueError:
            continue
    return None


def parse_hours(value) -> float:
    try:
        return float(value)
    except (TypeError, ValueError):
        return 0.0


def unique(items: list[str]) -> list[str]:
    return list(dict.fromkeys(items))


def read_day(row, columns: dict[str, int]) -> dict | None:
    day = parse_date(row[columns["date"]].value)
    if day is None:
        return None
    content_cell = row[columns["content"]]
    content = str(content_cell.value or "").strip()
    keys, urls = refs_from_text(content)
    if content_cell.hyperlink and content_cell.hyperlink.target:
        link_key, link_url = refs_from_url(content_cell.hyperlink.target)
        keys.append(link_key)
        urls[link_key] = link_url
    return {
        "date": day.isoformat(),
        "content": content,
        "refs": unique(keys),
        "urls": urls,
        "hours": parse_hours(row[columns["hours"]].value),
    }


def worklog(sheet, columns: dict[str, int], first_row: int) -> dict:
    days = [day for row in sheet.iter_rows(min_row=first_row) if (day := read_day(row, columns))]
    urls = {key: url for day in days for key, url in day.pop("urls").items()}
    refs = unique([key for day in days for key in day["refs"]])
    return {
        "days": days,
        "refs": [{"key": key, "url": urls.get(key)} for key in refs],
        "total_hours": sum(day["hours"] for day in days),
    }


def preview(sheet) -> None:
    for row in sheet.iter_rows(max_row=PREVIEW_ROWS):
        cells = []
        for cell in row:
            if cell.value is None:
                continue
            link = f" <{cell.hyperlink.target}>" if cell.hyperlink and cell.hyperlink.target else ""
            cells.append(f"{cell.coordinate}={cell.value}{link}")
        if cells:
            print(" | ".join(cells))


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("workbook")
    parser.add_argument("--sheet", required=True, help="sheet name, e.g. 202610")
    parser.add_argument("--preview", action="store_true", help="print the first rows with coordinates and links")
    parser.add_argument("--date-col", help="column letter of the date")
    parser.add_argument("--content-col", help="column letter of the ticket numbers / work description")
    parser.add_argument("--hours-col", help="column letter of the hours worked")
    parser.add_argument("--first-row", type=int, default=2, help="first data row (default 2)")
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    workbook = openpyxl.load_workbook(args.workbook, data_only=True)
    if args.sheet not in workbook.sheetnames:
        sys.exit(f"Sheet {args.sheet!r} not found. Sheets: {', '.join(workbook.sheetnames)}")
    sheet = workbook[args.sheet]
    if args.preview:
        preview(sheet)
        return
    if not (args.date_col and args.content_col and args.hours_col):
        sys.exit("--date-col, --content-col and --hours-col are required (run --preview to find them)")
    columns = {
        "date": column_index_from_string(args.date_col) - 1,
        "content": column_index_from_string(args.content_col) - 1,
        "hours": column_index_from_string(args.hours_col) - 1,
    }
    json.dump(worklog(sheet, columns, args.first_row), sys.stdout, ensure_ascii=False, indent=2)
    print()


if __name__ == "__main__":
    main()
