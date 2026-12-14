# Power Query Cleaning: 3 Messy Sales Files

## Problems fixed
Title rows, different column names, blank rows, extra spaces, mixed capital letters, three date formats, currency text in amounts, one duplicate order, one missing region and one missing amount.

## How to use
1. Put the `raw` folder on your computer.
2. In Excel: Data > Get Data > From Other Sources > Blank Query. In Power BI: Get data > Blank query.
3. Open Advanced Editor, paste `CleanSales.pq`, and set `FolderPath`.
4. Close & Load.

## Refresh
Add another CSV with one of these layouts to the folder and press **Refresh All**. To refresh on opening, in Excel open the query properties and tick "Refresh data when opening the file". In Power BI Service, use scheduled refresh (a local folder needs a gateway).

## Check
`check.py` applies the same rules in pandas and writes `expected_clean.csv`: 11 rows.

## Choices
- Folder connection, so new files are picked up.
- A missing region becomes "Unknown", so the sale is not lost.
- A row with no amount is removed, because it cannot be totalled.
- Duplicates are removed by Order ID.

## What I would do differently next time
Keep rejected rows in a separate query so someone can correct them.
