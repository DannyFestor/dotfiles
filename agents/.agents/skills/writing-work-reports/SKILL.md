---
name: writing-work-reports
description: Use when turning a monthly timesheet or work-log spreadsheet (Excel/xlsx, often one sheet per month such as "202610") that lists only dates, hours and ticket numbers or links (Jira, GitHub, Backlog, other trackers) into a client-facing 作業報告書 or English work report PDF, e.g. for a freelance or 業務委託 contract with a purchase order (発注書).
---

# Writing Work Reports

## Overview

The deliverable is a fixed-format A4 PDF: page 1 holds the header and the day-by-day hours table, page 2 explains the work in 2–4 topic sections. The format lives in this skill's `scripts/` and `assets/`; you supply correct inputs and well-written topic texts. Never hand-write the HTML.

## Ask, don't guess

A client document must not contain guessed names, numbers or labels. Ask the user for whatever this table's sources don't give you:

| Input | Source |
|---|---|
| Workbook path and **sheet name** | User (one workbook usually holds every month as a sheet) |
| Language: `ja` (作業報告書) or `en` | User; default to the language they wrote in |
| Header: client, contact, reporter, subject, period, PO number, hour cap | The month's purchase order (発注書); else last month's spec; else ask |
| Label for each day note that has no hours and is not a public holiday (e.g. 「移動時間調整」) | Ask: these are usually private notes |
| Reporter name for the file name | Last month's spec; else ask |
| Topic grouping and names | Propose (by epic, parent or feature), then confirm |

Last month's spec (`<output_name>.spec.json` next to its PDF) is the best start: copy it, then update it.

## Workflow

Run scripts with `uv run --with openpyxl python3 -I <skill>/scripts/...`.

1. `read_worklog.py BOOK.xlsx --sheet NAME --preview` shows the layout; then add `--date-col A --content-col C --hours-col D` (your letters) and save the JSON. Check `total_hours` against the hour cap.
2. Fetch every ticket in `refs`: description, **comments and subtasks**. Plans change after the description is written; when comments contradict the description or a design doc, describe what was built and tell the user about the difference.
   - Jira: Atlassian MCP (`getJiraIssue`, `listJiraIssueComments`).
   - GitHub (`owner/repo#N`): `gh pr view N -R owner/repo --json title,body,state,comments` (or `gh issue view`).
   - Backlog and others: their MCP, else WebFetch, else ask the user to paste the text. A bare `#N` needs its repository: ask.
3. Confirm the topics, then write the spec, shaped like `examples/2026-10.ja.json`:
   - `tickets.<key>.label`: a few words, distinct per ticket, short enough that two fit on one daily-table row.
   - `tickets.<key>.status`: the tracker state in plain words (完了 / STG反映済 / 対応中; Done / Merged / In progress).
   - Per topic: `summary` gives one or two sentences of background; each `items` entry is one concrete piece of work, stated only as far as tickets, comments and design docs support it.
   - `output_name`: `【2026年10月】作業報告書_<ReporterName>` (ja) or `2026-10_WorkReport_<ReporterName>` (en).
4. `build_report.py SPEC.json WORKLOG.json --out-dir DIR`. It refuses tickets the spec doesn't describe and prints the page count.
5. Look at every page. The daily table must fit on page 1 with one line per row. Two pages is the target; a longer page 2 is acceptable when the topics need it.
6. Save the spec as `<output_name>.spec.json` next to the PDF.

## Common mistakes

| Mistake | Fix |
|---|---|
| Private note (「移動時間調整」) printed for the client | Map it in `note_labels` to the label the user chose |
| Summary taken from the description only | Read comments; the design may have changed during the work |
| One section per ticket | Group into topics; the daily table already lists each ticket |
| Hours split per ticket, or money amounts added | Report hours per day only; amounts belong on the invoice |
