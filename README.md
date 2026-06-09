# CSO Data CLI

A Windows command-line (CLI) tool for downloading CSO datasets via the PxStat API, saving them as CSV, PX, XLSX, JSON, or wide-format CSV files.

**Version:** 0.1.0  
**Author:** Graeme Walsh

---

## Requirements

- Windows (CMD or PowerShell)
- `curl` — bundled with Windows 10 version 1803 and later / Windows 11. If unavailable, download from [curl.se](https://curl.se/windows/).
- `powershell` — required for filtered (query file) and wide-format downloads; available on all modern Windows systems.

---

## Installation

### Option A — Run from the current directory

Copy `cso.bat` into your working folder. You can then call it directly from CMD:

```cmd
cso NAQ05 csv
```

### Option B — Add to PATH (run from anywhere)

1. Copy `cso.bat` to a permanent folder, for example `C:\Scripts`.
2. Open **Start** and search for **"Edit the system environment variables"**.
3. Click **Environment Variables**.
4. Under **User variables**, select **Path** and click **Edit**.
5. Click **New** and enter the path to your folder, e.g. `C:\Scripts`.
6. Click **OK** on all dialogs to save.
7. Open a **new** CMD or PowerShell window — the change takes effect immediately in new windows.

You can now run `cso` from any directory.

---

## Usage

```
cso <dataset> [format] [query_file]
```

| Argument | Description |
|---|---|
| `<dataset>` | Dataset code, e.g. `NAQ05` or `NAQ09` |
| `[format]` | Output format: `csv` (default), `px`, `xlsx`, `json`, `meta`, or `wide` |
| `[query_file]` | Path to a JSON-RPC query file for a filtered download |

### Formats

| Format | Description | Output |
|---|---|---|
| `csv` | CSV 1.0 (default) | `<dataset>.csv` |
| `px` | PC-Axis 2013 | `<dataset>.px` |
| `xlsx` | Excel 2007 | `<dataset>.xlsx` |
| `json` | JSON-stat 2.0 | `<dataset>.json` |
| `meta` | Dataset metadata (dimension and value codes) | `<dataset>_metadata.json` |
| `wide` | Wide-format CSV, time periods as column headers | `<dataset>_wide.csv` |

---

## Examples

```cmd
:: Download a dataset as CSV (default)
cso NAQ05

:: Download as CSV explicitly
cso NAQ05 csv

:: Download as PC-Axis
cso NAQ05 px

:: Download as Excel
cso NAQ05 xlsx

:: Download as JSON-stat
cso NAQ05 json

:: Download dataset metadata (dimension and value codes)
cso NAQ05 meta

:: Download as wide-format CSV (time periods as column headers)
cso NAQ05 wide

:: Download a filtered subset using a query file
cso NAQ05 csv query.json
```

---

## Output files

Files are saved in the **current working directory**.

| Arguments | Output filename |
|---|---|
| `csv` (or no format) | `<dataset>.csv` |
| `px` | `<dataset>.px` |
| `xlsx` | `<dataset>.xlsx` |
| `json` | `<dataset>.json` |
| `meta` | `<dataset>_metadata.json` |
| `wide` | `<dataset>_wide.csv` |
| `csv query.json` | `<dataset>_filtered.csv` |
| `px query.json` | `<dataset>_filtered.px` |
| `json query.json` | `<dataset>_filtered.json` |

---

## Filtered downloads

Filtered downloads retrieve a subset of a dataset — specific statistics, time periods, or sectors — using the CSO JSON-RPC POST API.

### Step 1 — Get dimension codes

Download the dataset metadata to see the available dimensions and their value codes:

```cmd
cso NAQ05 meta
```

Open `NAQ05_metadata.json` to find the dimension identifiers (e.g. `TLIST(Q1)`, `C03331V04018`) and their valid value codes.

### Step 2 — Write a query file

Create a JSON file containing the full JSON-RPC request body. The `dimension` block specifies which values to include for each dimension. Omitting a dimension returns all its values.

```json
{
  "jsonrpc": "2.0",
  "method": "PxStat.Data.Cube_API.ReadDataset",
  "params": {
    "class": "query",
    "id": ["STATISTIC", "TLIST(Q1)", "C03331V04018"],
    "dimension": {
      "STATISTIC": {
        "category": { "index": ["NAQ05C02"] }
      },
      "TLIST(Q1)": {
        "category": { "index": ["20241", "20242", "20243", "20244"] }
      },
      "C03331V04018": {
        "category": { "index": ["0155"] }
      }
    },
    "extension": {
      "matrix": "NAQ05",
      "language": { "code": "en" },
      "format": { "type": "CSV", "version": "1.0" },
      "codes": true
    },
    "version": "2.0"
  },
  "id": "1"
}
```

Key fields:
- `id` — list all dimension identifiers you are filtering on
- `dimension` — for each dimension, list the `index` values to include
- `extension.matrix` — must match the dataset code (e.g. `NAQ05`)
- `extension.format` — set `type` to `CSV`, `PX`, or `JSON-stat` and the appropriate `version`

### Step 3 — Run the download

```cmd
cso NAQ05 csv query.json
```

The filtered result is saved as `NAQ05_filtered.csv`. The format argument (`csv`, `px`, `json`) must match the `extension.format.type` in your query file.

---

## Wide format

The `wide` format pivots the data so that time periods become column headers — one row per series, one column per time period. This is analogous to Eurostat's TSV format.

```
"STATISTIC","Statistic Label","Sector Code","Sector","UNIT",1995Q1,1995Q2,...,2026Q1
"NAQ05C01","Modified Total...",001,"Personal Expenditure...",Euro Million,6788,7123,...
```

The time dimension is detected automatically from the column name (any column starting with `TLIST`), so it works for quarterly (`TLIST(Q1)`), annual (`TLIST(A1)`), and monthly (`TLIST(M1)`) datasets. All non-time, non-value columns become row headers.

---

## Notes

- Full-table downloads use the CSO PxStat RESTful GET API.
- Filtered downloads use the CSO PxStat JSON-RPC POST API. The query file must be a complete JSON-RPC request body.
- XLSX format does not support filtered (query file) downloads.
- The `meta` format is useful for discovering the dimension codes and value codes needed to build a query file.
- The `wide` format downloads CSV 1.0 first, then pivots client-side using PowerShell.

---

## Built-in help

```cmd
:: Show usage summary and argument reference
cso help

:: Show API details and equivalent curl commands
cso help --api
```

---

## License

MIT License — see [LICENSE](LICENSE) for details.

Copyright (c) 2026 Graeme Walsh
