---
name: invoice-extractor
description: Extracts structured fields from invoices and receipts (PDF, image or text) into a CSV and a JSON file, and checks the math. Use when the user has a folder or a list of invoices and wants totals, vendors, dates or a spreadsheet of them.
---

# Invoice extractor

## Rules
- Do not ask questions. Use the default fields below unless the request names others.
- Never guess a number. When a field is unreadable, leave it empty and add the file to "Needs review".
- Work locally. Do not upload invoices to an outside service.
- Mask bank account and card numbers. Keep the last 4 digits only.

## Fields
`file, vendor, invoice_number, invoice_date (YYYY-MM-DD), due_date, currency, subtotal, tax, total, line_item_count, payment_status, notes`

## Steps
1. List the files. For a PDF, extract the text with `pdftotext` or Python `pypdf`. When a page has no text layer, render it to an image and read the image. Read image files directly.
2. Fill the fields for each file.
3. Check the math: subtotal plus tax equals total, within 0.01. Flag every file that fails.
4. Write `invoices.csv` and `invoices.json` next to the files, or to the path the user gave.
5. Report the number of files processed, the totals per currency, and the "Needs review" list with a reason for each file.
