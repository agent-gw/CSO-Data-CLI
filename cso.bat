@echo off
setlocal EnableDelayedExpansion

if "%~1"=="" (
    echo Usage: cso DATASET_CODE [csv^|px^|xlsx^|json^|meta^|wide] [query_file]
    echo Example: cso NAQ05
    echo Example: cso NAQ05 csv
    echo Example: cso NAQ05 px
    echo Example: cso NAQ05 xlsx
    echo Example: cso NAQ05 json
    echo Example: cso NAQ05 meta
    echo Example: cso NAQ05 wide
    echo Example: cso NAQ05 csv query.json
    exit /b 1
)

if /I "%~1"=="help" (
    echo -----------------------------
    echo CSO Data CLI: v.0.1.0
    echo Last updated: 08/06/2026
    echo Created by: Graeme Walsh
    echo -----------------------------
    echo.
    echo DESCRIPTION
    echo   Downloads CSO datasets via the CSO PxStat API and saves
    echo   them as CSV, PX, XLSX, JSON, or wide-format CSV files in the current directory.
    echo.
    echo USAGE
    echo   cso ^<dataset^> [format] [query_file]
    echo.
    echo ARGUMENTS
    echo   ^<dataset^>     Dataset code, e.g. NAQ05 or NAQ09
    echo   [format]      Output format: csv ^(default^), px, xlsx, json, meta, or wide
    echo                 csv  : CSV 1.0 format
    echo                 px   : PC-Axis 2013 format
    echo                 xlsx : Excel 2007 format
    echo                 json : JSON-stat 2.0 format
    echo                 meta : dataset metadata ^(dimension and value codes^)
    echo                 wide : wide-format CSV with time periods as column headers
    echo   [query_file]  Path to a JSON-RPC query file for a filtered download.
    echo                 When provided, uses the JSON-RPC POST API instead of
    echo                 the RESTful GET API. The query file must be a complete
    echo                 JSON-RPC request body ^(see 'cso help --api' for an example^).
    echo                 Supported with csv, px, and json formats only.
    echo.
    echo EXAMPLES
    echo   cso NAQ05
    echo   cso NAQ05 csv
    echo   cso NAQ05 px
    echo   cso NAQ05 xlsx
    echo   cso NAQ05 json
    echo   cso NAQ05 meta
    echo   cso NAQ05 wide
    echo   cso NAQ05 csv query.json
    echo.
    echo OUTPUT FILES
    echo   ^<dataset^>.csv              csv, no query file
    echo   ^<dataset^>.px               px, no query file
    echo   ^<dataset^>.xlsx             xlsx, no query file
    echo   ^<dataset^>.json             json, no query file
    echo   ^<dataset^>_metadata.json    meta
    echo   ^<dataset^>_wide.csv         wide
    echo   ^<dataset^>_filtered.csv     csv, with query file
    echo   ^<dataset^>_filtered.px      px, with query file
    echo   ^<dataset^>_filtered.json    json, with query file
    echo.
    echo NOTES
    echo   - Full-table downloads use the CSO PxStat RESTful GET API
    echo   - Filtered downloads use the CSO PxStat JSON-RPC POST API
    echo   - The query file must contain the complete JSON-RPC request body,
    echo     including the dataset matrix code and format specification
    echo   - Run 'cso ^<dataset^> meta' first to get dimension and value codes
    echo     needed to construct a query file
    echo   - XLSX format does not support filtered ^(query file^) downloads
    echo   - Wide format downloads CSV then pivots client-side; requires PowerShell
    echo     Time periods ^(quarters, years, months^) become column headers
    echo     All other dimensions form the row headers
    echo.
    if /I "%~2"=="--api" goto :show_api
    if /I "%~2"=="api" goto :show_api
    echo   Run 'cso help --api' for API details and curl examples.
    exit /b
)
goto :download_logic

:show_api
    echo API DETAILS
    echo -----------------------------
    echo.
    echo   Base URL: https://ws.cso.ie/public/api.restful/
    echo   JSON-RPC: https://ws.cso.ie/public/api.jsonrpc
    echo.
    echo   --- CSV ^(RESTful GET^) ---
    echo.
    echo   [Example 1] cso NAQ05
    echo   ^>  curl -L "https://ws.cso.ie/public/api.restful/PxStat.Data.Cube_API.ReadDataset/NAQ05/CSV/1.0/en" -o "NAQ05.csv"
    echo.
    echo   --- PX ^(RESTful GET^) ---
    echo.
    echo   [Example 2] cso NAQ05 px
    echo   ^>  curl -L "https://ws.cso.ie/public/api.restful/PxStat.Data.Cube_API.ReadDataset/NAQ05/PX/2013/en" -o "NAQ05.px"
    echo.
    echo   --- XLSX ^(RESTful GET^) ---
    echo.
    echo   [Example 3] cso NAQ05 xlsx
    echo   ^>  curl -L "https://ws.cso.ie/public/api.restful/PxStat.Data.Cube_API.ReadDataset/NAQ05/XLSX/2007/en" -o "NAQ05.xlsx"
    echo.
    echo   --- JSON-stat ^(RESTful GET^) ---
    echo.
    echo   [Example 4] cso NAQ05 json
    echo   ^>  curl -L "https://ws.cso.ie/public/api.restful/PxStat.Data.Cube_API.ReadDataset/NAQ05/JSON-stat/2.0/en" -o "NAQ05.json"
    echo.
    echo   --- Metadata ^(RESTful GET^) ---
    echo.
    echo   [Example 5] cso NAQ05 meta
    echo   ^>  curl -L "https://ws.cso.ie/public/api.restful/PxStat.Data.Cube_API.ReadMetadata/NAQ05/en" -o "NAQ05_metadata.json"
    echo.
    echo   --- Filtered ^(JSON-RPC POST^) ---
    echo.
    echo   [Example 6] cso NAQ05 csv query.json
    echo   ^>  curl -s -X POST -H "Content-Type: application/json" -d @query.json
    echo       "https://ws.cso.ie/public/api.jsonrpc" -o _cso_response.json
    echo   ^>  powershell -Command "(Get-Content '_cso_response.json' -Raw ^| ConvertFrom-Json).result ^| Set-Content 'NAQ05_filtered.csv' -Encoding UTF8"
    echo.
    echo   Example query.json for a filtered download:
    echo   {
    echo     "jsonrpc": "2.0",
    echo     "method": "PxStat.Data.Cube_API.ReadDataset",
    echo     "params": {
    echo       "class": "query",
    echo       "id": ["STATISTIC", "TLIST(Q1)", "C03331V04018"],
    echo       "dimension": {
    echo         "STATISTIC": {
    echo           "category": { "index": ["NAQ05C02"] }
    echo         },
    echo         "TLIST(Q1)": {
    echo           "category": { "index": ["20241","20242","20243","20244"] }
    echo         },
    echo         "C03331V04018": {
    echo           "category": { "index": ["0155"] }
    echo         }
    echo       },
    echo       "extension": {
    echo         "matrix": "NAQ05",
    echo         "language": { "code": "en" },
    echo         "format": { "type": "CSV", "version": "1.0" },
    echo         "codes": true
    echo       },
    echo       "version": "2.0"
    echo     },
    echo     "id": "1"
    echo   }
    echo.
    echo   Use 'cso ^<dataset^> meta' first to discover the dimension codes
    echo   ^(e.g. TLIST^(Q1^), C03331V04018^) needed to build a query file.
    echo.
    echo   --- Wide ^(RESTful GET + PowerShell pivot^) ---
    echo.
    echo   [Example 7] cso NAQ05 wide
    echo   Step 1: curl -L "https://ws.cso.ie/public/api.restful/PxStat.Data.Cube_API.ReadDataset/NAQ05/CSV/1.0/en" -o "_cso_raw.csv"
    echo   Step 2: PowerShell pivots _cso_raw.csv, making time periods column headers
    echo   Output: NAQ05_wide.csv
    echo.
    echo   The time dimension ^(any column starting with TLIST^) is detected automatically.
    echo   Supports quarterly ^(TLIST^(Q1^)^), annual ^(TLIST^(A1^)^), and monthly ^(TLIST^(M1^)^) data.
    exit /b

:download_logic
set "DATASET=%~1"
set "FORMAT=%~2"
set "QUERY_FILE=%~3"

echo -----------------------------
echo CSO Data CLI: v.0.1.0
echo Last updated: 08/06/2026
echo -----------------------------
echo Dataset: !DATASET!

if "!FORMAT!"=="" set "FORMAT=csv"

set "BASE_URL=https://ws.cso.ie/public/api.restful/PxStat.Data.Cube_API.ReadDataset"
set "META_URL=https://ws.cso.ie/public/api.restful/PxStat.Data.Cube_API.ReadMetadata"
set "RPC_URL=https://ws.cso.ie/public/api.jsonrpc"

if /I "!FORMAT!"=="meta" (
    echo API: PxStat RESTful
    echo Method: curl
    echo Output: Metadata
    echo -----------------------------
    set "OUT=!DATASET!_metadata.json"
    curl -L "!META_URL!/!DATASET!/en" -o "!OUT!"
    if errorlevel 1 (
        echo ERROR: Download failed. Check the dataset code and your internet connection.
        exit /b 1
    )
    exit /b
)

if /I "!FORMAT!"=="wide" goto :do_wide

set "TYPE="
if /I "!FORMAT!"=="csv"  ( set "TYPE=CSV"       & set "VER=1.0"  & set "EXT=csv"  )
if /I "!FORMAT!"=="px"   ( set "TYPE=PX"        & set "VER=2013" & set "EXT=px"   )
if /I "!FORMAT!"=="xlsx" ( set "TYPE=XLSX"      & set "VER=2007" & set "EXT=xlsx" )
if /I "!FORMAT!"=="json" ( set "TYPE=JSON-stat" & set "VER=2.0"  & set "EXT=json" )

if "!TYPE!"=="" (
    echo Unknown format: !FORMAT!
    echo Valid formats are: csv, px, xlsx, json, meta, or wide
    exit /b 1
)

echo API: PxStat RESTful
echo Method: curl
echo Output: !FORMAT!
echo -----------------------------

if not "!QUERY_FILE!"=="" (
    if /I "!FORMAT!"=="xlsx" (
        echo Error: XLSX format does not support filtered downloads.
        exit /b 1
    )
    if not exist "!QUERY_FILE!" (
        echo Error: Query file not found: !QUERY_FILE!
        exit /b 1
    )
    set "OUT=!DATASET!_filtered.!EXT!"
    curl -s -X POST -H "Content-Type: application/json" -d @"!QUERY_FILE!" ^
      "!RPC_URL!" -o _cso_response.json
    if errorlevel 1 (
        echo ERROR: Request failed. Check your query file and internet connection.
        if exist _cso_response.json del _cso_response.json
        exit /b 1
    )
    powershell -Command "$r=(Get-Content '_cso_response.json' -Raw -Encoding UTF8 | ConvertFrom-Json).result.TrimStart([char]0xFEFF); [System.IO.File]::WriteAllText('!OUT!', $r, (New-Object System.Text.UTF8Encoding($false)))"
    del _cso_response.json
    exit /b
)

set "URL=!BASE_URL!/!DATASET!/!TYPE!/!VER!/en"
set "OUT=!DATASET!.!EXT!"
curl -L "!URL!" -o "!OUT!"
if errorlevel 1 (
    echo ERROR: Download failed. Check the dataset code and your internet connection.
    exit /b 1
)
exit /b

:do_wide
echo API: PxStat RESTful + PowerShell pivot
echo Method: curl + PowerShell
echo Output: wide CSV
echo -----------------------------
set "TEMP_CSV=_cso_raw.csv"
set "OUT=!DATASET!_wide.csv"
set "URL=!BASE_URL!/!DATASET!/CSV/1.0/en"
curl -L "!URL!" -o "!TEMP_CSV!"
if errorlevel 1 (
    echo ERROR: Download failed. Check the dataset code and your internet connection.
    exit /b 1
)
powershell -Command "$csv=Import-Csv '_cso_raw.csv';$tc=($csv[0].PSObject.Properties.Name | Where-Object {$_ -like 'TLIST*'});$tlIdx=[array]::IndexOf(($csv[0].PSObject.Properties.Name),$tc)+1;$tl=$csv[0].PSObject.Properties.Name[$tlIdx];$rc=$csv[0].PSObject.Properties.Name | Where-Object {$_ -ne $tc -and $_ -ne $tl -and $_ -ne 'VALUE'};$tp=($csv.$tl | Sort-Object -Unique);$q=[char]34;$hdr=(($rc | ForEach-Object {$q+$_+$q})+$tp) -join ',';$rows=@($hdr);$grp=$csv | Group-Object -Property $rc;foreach($g in $grp){$r=@();foreach($c in $rc){$r+=$q+$g.Group[0].$c+$q};$ht=@{};foreach($o in $g.Group){$ht[$o.$tl]=$o.VALUE};foreach($t in $tp){$r+=if($ht.ContainsKey($t)){$ht[$t]}else{''}};$rows+=$r -join ','};[System.IO.File]::WriteAllLines('!OUT!',$rows,(New-Object System.Text.UTF8Encoding($false)))"
del "!TEMP_CSV!"
exit /b
