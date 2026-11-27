"""Render a work report (作業報告書 / Work Report) as HTML and PDF.

    uv run python3 build_report.py SPEC.json WORKLOG.json --out-dir DIR

WORKLOG.json comes from read_worklog.py. SPEC.json holds the language, header, ticket labels and
topic texts; see examples/ next to this script's folder for a complete one.
"""

import argparse
import html
import json
import re
import shutil
import subprocess
import sys
from dataclasses import dataclass
from datetime import date
from pathlib import Path
from string import Template

SKILL_DIR = Path(__file__).resolve().parent.parent
TEMPLATE_PATH = SKILL_DIR / "assets" / "template.html"
CHROME_CANDIDATES = [
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
    "/Applications/Chromium.app/Contents/MacOS/Chromium",
    "google-chrome",
    "chromium",
    "chromium-browser",
]
PDF_PAGE = re.compile(rb"/Type\s*/Page(?!s)")

LABELS = {
    "ja": {
        "title": "作業報告書",
        "client_line": "{client} 御中",
        "contact_line": "{contact} 様",
        "report_date": "提出日",
        "order_number": "発注書番号",
        "lead": "下記の通り、業務の実施内容をご報告いたします。",
        "subject": "件名",
        "work_description": "業務内容",
        "period": "業務期間",
        "total": "稼働時間合計",
        "hour_cap": "（上限 {cap} 時間）",
        "hours_unit": "時間",
        "section_hours": "1. 稼働時間",
        "column_date": "日付",
        "column_weekday": "曜日",
        "column_work": "実施内容",
        "column_hours": "稼働時間（h）",
        "total_row": "合計（稼働日数 {days} 日）",
        "section_work": "2. 実施内容",
        "epic": "エピック",
        "tickets": "関連チケット",
        "dates": "作業日",
        "weekdays": ["月", "火", "水", "木", "金", "土", "日"],
        "date_cell": "{day:%m/%d}",
        "short_date": "{day.month}/{day.day}",
        "list_separator": "、",
        "status_separator": "：",
        "group_separator": "　／　",
        "item_separator": "：",
        "range_separator": "〜",
    },
    "en": {
        "title": "Work Report",
        "client_line": "{client}",
        "contact_line": "Attn: {contact}",
        "report_date": "Date",
        "order_number": "PO number",
        "lead": "This report summarizes the work performed during the period below.",
        "subject": "Subject",
        "work_description": "Scope",
        "period": "Period",
        "total": "Total hours",
        "hour_cap": "(cap: {cap} h)",
        "hours_unit": "h",
        "section_hours": "1. Working hours",
        "column_date": "Date",
        "column_weekday": "Day",
        "column_work": "Work",
        "column_hours": "Hours",
        "total_row": "Total ({days} working days)",
        "section_work": "2. Work performed",
        "epic": "Epic",
        "tickets": "Tickets",
        "dates": "Dates",
        "weekdays": ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"],
        "date_cell": "{day:%b %d}",
        "short_date": "{day:%b} {day.day}",
        "list_separator": ", ",
        "status_separator": ": ",
        "group_separator": " / ",
        "item_separator": ": ",
        "range_separator": "–",
    },
}


@dataclass(frozen=True)
class Day:
    day: date
    refs: list[str]
    note: str
    hours: float


@dataclass(frozen=True)
class Report:
    labels: dict
    spec: dict
    days: list[Day]
    urls: dict[str, str]

    def ticket(self, key: str) -> dict:
        return self.spec["tickets"][key]

    def link(self, key: str) -> str:
        url = self.spec["tickets"].get(key, {}).get("url") or self.urls.get(key)
        text = html.escape(key)
        return f'<a href="{html.escape(url)}">{text}</a>' if url else text


def load_json(path: str) -> dict:
    return json.loads(Path(path).read_text(encoding="utf-8"))


def to_day(entry: dict, note_labels: dict[str, str]) -> Day:
    note = "" if entry["refs"] else note_labels.get(entry["content"], entry["content"])
    return Day(date.fromisoformat(entry["date"]), entry["refs"], note, entry["hours"])


def validate(spec: dict, worklog: dict) -> None:
    if spec["language"] not in LABELS:
        sys.exit(f"language must be one of {', '.join(LABELS)}")
    described = spec["tickets"].keys()
    in_sheet = {ref["key"] for ref in worklog["refs"]}
    in_topics = {key for topic in spec["topics"] for key in topic["tickets"]}
    missing = sorted((in_sheet | in_topics) - described)
    if missing:
        sys.exit(f"Tickets missing from spec.tickets: {', '.join(missing)}")
    uncovered = sorted(in_sheet - in_topics)
    if uncovered:
        sys.exit(f"Tickets in the sheet that no topic lists: {', '.join(uncovered)}")


def load_report(spec_path: str, worklog_path: str) -> Report:
    spec, worklog = load_json(spec_path), load_json(worklog_path)
    validate(spec, worklog)
    note_labels = spec.get("note_labels", {})
    return Report(
        labels=LABELS[spec["language"]],
        spec=spec,
        days=[to_day(entry, note_labels) for entry in worklog["days"]],
        urls={ref["key"]: ref["url"] for ref in worklog["refs"] if ref["url"]},
    )


def weekday(report: Report, day: date) -> str:
    return report.labels["weekdays"][day.weekday()]


def short_date(report: Report, day: date) -> str:
    return report.labels["short_date"].format(day=day)


def format_hours(hours: float) -> str:
    return f"{hours:.1f}" if hours else ""


def daily_content(report: Report, day: Day) -> str:
    if day.note:
        return html.escape(day.note)
    return report.labels["list_separator"].join(
        f"{report.link(key)} {html.escape(report.ticket(key)['label'])}" for key in day.refs
    )


def daily_row(report: Report, day: Day) -> str:
    row_class = "" if day.hours else ' class="off"'
    date_cell = report.labels["date_cell"].format(day=day.day)
    return (
        f'<tr{row_class}><td class="num">{date_cell}</td><td class="center">{weekday(report, day.day)}</td>'
        f'<td>{daily_content(report, day)}</td><td class="num">{format_hours(day.hours)}</td></tr>'
    )


def worked_ranges(report: Report, tickets: list[str]) -> list[tuple[date, date]]:
    """Group the days a topic was worked on into runs that are consecutive among all worked days."""
    worked_days = [day for day in report.days if day.hours]
    ranges: list[tuple[date, date]] = []
    previous_index = None
    for index, day in enumerate(worked_days):
        if not set(day.refs) & set(tickets):
            continue
        if previous_index == index - 1:
            ranges[-1] = (ranges[-1][0], day.day)
        else:
            ranges.append((day.day, day.day))
        previous_index = index
    return ranges


def format_range(report: Report, start: date, end: date) -> str:
    if start == end:
        return short_date(report, start)
    return f"{short_date(report, start)}{report.labels['range_separator']}{short_date(report, end)}"


def tickets_by_status(report: Report, tickets: list[str]) -> str:
    labels = report.labels
    grouped: dict[str, list[str]] = {}
    for key in tickets:
        grouped.setdefault(report.ticket(key)["status"], []).append(report.link(key))
    return labels["group_separator"].join(
        f"{html.escape(status)}{labels['status_separator']}{labels['list_separator'].join(links)}"
        for status, links in grouped.items()
    )


def epic_link(epic: dict) -> str:
    text = html.escape(epic["key"])
    return f'<a href="{html.escape(epic["url"])}">{text}</a>' if epic.get("url") else text


def topic_meta(report: Report, topic: dict) -> str:
    labels = report.labels
    rows = []
    if "epic" in topic:
        rows.append((labels["epic"], epic_link(topic["epic"])))
    rows.append((labels["tickets"], tickets_by_status(report, topic["tickets"])))
    dates = labels["list_separator"].join(format_range(report, *span) for span in worked_ranges(report, topic["tickets"]))
    rows.append((labels["dates"], dates))
    return "".join(f"<tr><th>{label}</th><td>{value}</td></tr>" for label, value in rows)


def topic_item(report: Report, item: dict) -> str:
    separator = report.labels["item_separator"]
    return f'<li><span class="item-title">{html.escape(item["title"])}</span>{separator}{html.escape(item["body"])}</li>'


def topic_section(report: Report, number: int, topic: dict) -> str:
    items = "".join(topic_item(report, item) for item in topic["items"])
    return (
        f'<section class="topic"><h3>{number}. {html.escape(topic["heading"])}</h3>'
        f'<table class="topic-meta">{topic_meta(report, topic)}</table>'
        f'<p class="topic-summary">{html.escape(topic["summary"])}</p>'
        f'<ul class="topic-items">{items}</ul></section>'
    )


def key_value_rows(report: Report, keys: list[str], cell_tag: str) -> str:
    header = report.spec["header"]
    return "".join(
        f"<tr><{cell_tag}>{report.labels[key]}</{cell_tag}><td>{html.escape(str(header[key]))}</td></tr>"
        for key in keys
        if header.get(key)
    )


def total_label(report: Report) -> str:
    cap = report.spec["header"].get("hour_cap")
    cap_text = f"<br>{report.labels['hour_cap'].format(cap=cap)}" if cap else ""
    return f"{report.labels['total']}{cap_text}"


def contact_line(report: Report) -> str:
    contact = report.spec["header"].get("client_contact")
    return html.escape(report.labels["contact_line"].format(contact=contact)) if contact else ""


def render_html(report: Report) -> str:
    labels, header = report.labels, report.spec["header"]
    text_labels = {key: value for key, value in labels.items() if isinstance(value, str)}
    return Template(TEMPLATE_PATH.read_text(encoding="utf-8")).substitute(
        text_labels,
        lang=report.spec["language"],
        client_line=html.escape(labels["client_line"].format(client=header["client"])),
        contact_line=contact_line(report),
        meta_rows=key_value_rows(report, ["report_date", "order_number"], "td"),
        reporter=html.escape(header["reporter"]),
        fact_rows=key_value_rows(report, ["subject", "work_description", "period"], "th"),
        total_label=total_label(report),
        total_hours=f"{sum(day.hours for day in report.days):.1f}",
        total_row=labels["total_row"].format(days=sum(1 for day in report.days if day.hours)),
        daily_rows="".join(daily_row(report, day) for day in report.days),
        topic_sections="".join(
            topic_section(report, number, topic) for number, topic in enumerate(report.spec["topics"], start=1)
        ),
    )


def find_chrome() -> str:
    for candidate in CHROME_CANDIDATES:
        if Path(candidate).exists() or shutil.which(candidate):
            return candidate
    sys.exit("Google Chrome or Chromium is required to print the PDF")


def print_pdf(html_path: Path, pdf_path: Path) -> None:
    subprocess.run(
        [find_chrome(), "--headless", "--disable-gpu", "--no-pdf-header-footer",
         f"--print-to-pdf={pdf_path}", html_path.as_uri()],
        check=True, capture_output=True,
    )


def count_pages(pdf_path: Path) -> int:
    return len(PDF_PAGE.findall(pdf_path.read_bytes()))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("spec")
    parser.add_argument("worklog")
    parser.add_argument("--out-dir", required=True)
    args = parser.parse_args()

    report = load_report(args.spec, args.worklog)
    html_path = Path(args.out_dir).resolve() / f"{report.spec['output_name']}.html"
    html_path.write_text(render_html(report), encoding="utf-8")
    pdf_path = html_path.with_suffix(".pdf")
    print_pdf(html_path, pdf_path)
    print(f"{pdf_path} ({count_pages(pdf_path)} pages)")


if __name__ == "__main__":
    main()
