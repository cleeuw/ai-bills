# Frontier AI bills compared

A table comparing recently proposed U.S. federal AI bills with each other and with proposals from organizations and researchers.

**View the table: https://cleeuw.github.io/ai-bills/**

This is a work in progress. Select a filled cell to see details and sources, or the title of a row to see what it covers. Cells with a dashed outline are first drafts without details. At first the table shows only the first four bills. Use "Show everything" or "Show or hide rows and columns" above the table to see the others; your browser remembers the choice. The page follows the light or dark setting of your system; the button at the top right switches between the two.

## Files

- `table.yml`: the order of the bills and rows, and the text around the table
- `bills/`: one folder per bill or proposal, with `bill.md` for its name and link and one file per filled cell
- `rows/`: one file per row, with an explanation of what the row covers
- `preview.bat`: shows the table on your own computer (Windows)
- `build.ps1`: combines the files above into `comparison-table/content.js`, which the page reads
- `comparison-table/`: the page itself, with the layout and code in `index.html` and [marked](https://github.com/markedjs/marked) (`marked.js`) for reading Markdown

## Editing

1. Double-click `preview.bat`. The table opens in your browser. Nothing needs to be installed.
2. Edit a file in any text editor and save it.
3. Refresh the page in the browser. If there is a mistake in a file, the preview window names the file and says what is wrong.

Keep the preview window open while you edit, and close it when you are done. Don't edit `content.js`: it is overwritten by each preview.

Changes on `main` are published automatically. If a file has a mistake, the site stays as it was, and the failed run under Actions shows the same message as the preview.

### Cells

`bills/safe-ai/status.md` is the Status cell of the SAFE AI Act:

```
---
title: Discussion draft
---
- **December 2, 2026:** [Discussion draft published](https://example.com)
- **November 19, 2026:** [Outline published](https://example.com)
```

Between the `---` lines:

- `title`: the text in the table, and the heading of the panel that opens when you select the cell
- `short` (optional): a short description below the title
- `party` (optional, for the Support row): `one` or `both`, which sets the color
- `level` (optional): our rating of how well the bill handles the topic of the row, which sets the color: `weak`, `limited`, `good`, `strong` or `not addressed`. Explain it under `## Assessment` in the panel text. Without this line the cell is not rated and stays neutral

A cell without any text below the second `---` is shown with a dashed outline and doesn't open a panel.

Below the second `---` comes the text of the panel, in [Markdown](https://www.markdownguide.org/cheat-sheet/). Some parts get their own look:

- A list in which every item starts with a bold date is shown as a timeline, in the order of the file.
- A paragraph that starts with `Source:`, `Sources:` or an asterisk is small and grey. Write an asterisk as `\*`, because Markdown uses a plain one for formatting.
- `## Sponsors` and `## Supporting organizations` show the number of names in the list below them. The second also gets the line "This overview may not be exhaustive."

To link to another cell, use the path to its file: `[FRONTIER Act 2.0](../frontier/penalties.md)`, or just `penalties.md` for a cell of the same bill. On the page the link opens that cell's panel, with a way back, even if its column or row is hidden. It also works for a cell without panel text. If the cell doesn't exist, the preview says so. In a row explanation, the path is `../bills/frontier/penalties.md`.

### Row explanations

`rows/status.md` is the text that opens when you select the title of the Status row. It contains only Markdown, without `---` lines: one or two sentences on what the row covers, then a list of questions. The page puts the heading "Questions this row looks at, where relevant" above the list. The row's name and the question below it come from `table.yml`.

### Adding and removing

- **Cell:** add or delete its file. A missing file is an empty cell.
- **Bill:** add or delete its folder and its line in `table.yml`. A new folder needs a `bill.md`; copy one from another folder. If the number of bills changes, update the `intro` line too.
- **Row:** add or delete its line in `table.yml`. An empty line between two rows gives some extra space there on the page. A row called "Some other row" reads `some-other-row.md` in each folder, and its explanation is `rows/some-other-row.md`, so if you rename a row, rename its files as well. A row without an explanation has a title that can't be selected. The preview lists files that don't belong to any row.
