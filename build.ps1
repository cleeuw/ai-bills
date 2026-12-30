# Combines table.yml and the files in bills/ and rows/ into comparison-table/content.js, which the page reads.
# preview.bat runs this on Windows and the workflows run it on GitHub, so both give the same page.
# It has to work in Windows PowerShell 5.1, which reads this file as ANSI: use plain ASCII here.
param([switch]$Preview)

Set-StrictMode -Version 2
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$page = Join-Path $root 'comparison-table/index.html'
$output = Join-Path $root 'comparison-table/content.js'
$utf8 = New-Object Text.UTF8Encoding($false, $true)

$textKeys = 'title', 'intro', 'progress', 'status-note'
$listKeys = 'bills', 'proposals', 'rows'
# comparison-table/index.html has the same list
$levels = 'weak', 'limited', 'good', 'strong', 'not addressed'

function Add-Problem([string]$file, [string]$message) { $script:problems += , @($file, $message) }

# Returns the lines of a file, or $null after reporting a problem
function Read-Lines([string]$file) {
  $path = Join-Path $root $file
  for ($try = 1; ; $try++) {
    try { return , ([IO.File]::ReadAllText($path, $utf8) -split '\r\n|\n|\r') }
    catch {
      $cause = $_.Exception.GetBaseException()
      if ($cause -is [Text.DecoderFallbackException]) { Add-Problem $file 'is not saved as UTF-8. Save it again with the encoding set to UTF-8.'; return $null }
      if ($cause -is [IO.FileNotFoundException] -or $cause -is [IO.DirectoryNotFoundException]) { Add-Problem $file 'does not exist.'; return $null }
      # An editor may still be saving the file
      if ($try -ge 5) { Add-Problem $file "could not be read: $($cause.Message)"; return $null }
      Start-Sleep -Milliseconds 200
    }
  }
}

function Remove-Quotes([string]$value) {
  $value = $value.Trim()
  if ($value -match '^"([^"]*)"$' -or $value -match "^'([^']*)'$") { return $Matches[1] }
  return $value
}

function Get-Slug([string]$name) { return ($name.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-') }

# Reads a Markdown file: "key: value" lines between two --- lines, then the text
function Read-Markdown([string]$file, [string[]]$required, [string[]]$optional) {
  $lines = Read-Lines $file
  if ($null -eq $lines) { return $null }
  $start = 0
  while ($start -lt $lines.Count -and -not $lines[$start].Trim()) { $start++ }
  if ($start -eq $lines.Count) { Add-Problem $file 'is empty. Delete it if the cell should be empty.'; return $null }
  if ($lines[$start].Trim() -ne '---') { Add-Problem $file 'must start with a line that contains only ---'; return $null }
  $end = $start + 1
  while ($end -lt $lines.Count -and $lines[$end].Trim() -ne '---') { $end++ }
  if ($end -eq $lines.Count) { Add-Problem $file 'needs a second line that contains only --- after the title and other fields.'; return $null }

  $known = $required + $optional
  $fields = @{}
  foreach ($key in $known) { $fields[$key] = '' }
  for ($i = $start + 1; $i -lt $end; $i++) {
    $line = $lines[$i].Trim()
    if (-not $line -or $line.StartsWith('#')) { continue }
    if ($line -notmatch '^([\w-]+)\s*:(.*)$') { Add-Problem $file "line $($i + 1) should look like `"title: Some text`", but is: $line"; continue }
    $key = $Matches[1].ToLowerInvariant()
    $value = Remove-Quotes $Matches[2]
    if ($known -notcontains $key) { Add-Problem $file "line $($i + 1) has an unknown field `"$key`". Possible fields: $($known -join ', ')."; continue }
    if ($fields[$key]) { Add-Problem $file "line $($i + 1) gives `"$key`" a second time."; continue }
    $fields[$key] = $value
  }
  foreach ($key in $required) { if (-not $fields[$key]) { Add-Problem $file "needs a line `"$($key): ...`" between the --- lines." } }

  $fields['text'] = Get-Text $file $lines ($end + 1)
  return $fields
}

# Turns the address of a link to another cell's file, such as ../frontier/penalties.md, into its path from the main folder
function Resolve-Link([string]$file, [string]$address) {
  $parts = @($file -split '/' | Select-Object -SkipLast 1)
  foreach ($part in $address -split '/') {
    if ($part -eq '.') { continue }
    if ($part -ne '..') { $parts += $part; continue }
    if (-not $parts.Count) { return '' }
    $parts = @($parts | Select-Object -SkipLast 1)
  }
  return ($parts -join '/').ToLowerInvariant()
}

# Returns the Markdown text of a file, starting at the given line.
# Links to the file of another cell become links to its panel; Build-Content checks afterwards that the cells exist.
function Get-Text([string]$file, [string[]]$lines, [int]$start) {
  # Links that would show up as plain text on the page
  $link = '\]\(https?://(?:[^\s()]|\([^\s()]*\))+\)'
  $cellLink = '\]\(([^\s():]+\.md)\)'
  $body = @()
  for ($i = $start; $i -lt $lines.Count; $i++) {
    $line = $lines[$i]
    foreach ($match in [regex]::Matches($line, $cellLink)) {
      $address = $match.Groups[1].Value
      $target = Resolve-Link $file $address
      $script:cellLinks += @{ file = $file; line = $i + 1; address = $address; target = $target }
      $line = $line.Replace($match.Value, "](#$($target -replace '^bills/|\.md$', '' -replace '/', '-'))")
    }
    $body += $line
    $rest = $lines[$i] -replace $link, '' -replace $cellLink, ''
    if ($rest -match '\]\s*\(') { Add-Problem $file "line $($i + 1) has a link that is not written as [text](https://address) or, for another cell, [text](../bill/row.md), without spaces in the address." }
  }
  return ($body -join "`n").Trim()
}

function Read-Table {
  $table = @{}
  foreach ($key in $textKeys) { $table[$key] = '' }
  foreach ($key in $listKeys) { $table[$key] = @() }
  # The positions of the rows that have an empty line above them
  $table['gaps'] = @()
  $lines = Read-Lines 'table.yml'
  if ($null -eq $lines) { return $table }
  $list = ''
  $gap = $false
  for ($i = 0; $i -lt $lines.Count; $i++) {
    $line = $lines[$i].Trim()
    if (-not $line) { $gap = $true; continue }
    if ($line.StartsWith('#')) { continue }
    if ($line -match '^-\s+(.+)$' -and $list) {
      $value = Remove-Quotes $Matches[1]
      if ($list -eq 'rows' -and $gap -and $table['rows'].Count) { $table['gaps'] += $table['rows'].Count }
      $table[$list] += $value
      $gap = $false
      continue
    }
    if ($line -match '^([\w-]+)\s*:(.*)$') {
      $key = $Matches[1].ToLowerInvariant()
      $value = Remove-Quotes $Matches[2]
      if ($textKeys -contains $key) { $table[$key] = $value; $list = ''; continue }
      if ($listKeys -contains $key -and -not $value) { $list = $key; continue }
    }
    Add-Problem 'table.yml' "line $($i + 1) is not understood: $line"
  }
  if (-not $table['title']) { Add-Problem 'table.yml' 'needs a line "title: ...".' }
  if (-not ($table['bills'].Count + $table['proposals'].Count)) { Add-Problem 'table.yml' 'lists no bills.' }
  return $table
}

function ConvertTo-JsString([string]$text) {
  $text = $text.Replace('\', '\\').Replace('"', '\"').Replace("`n", '\n').Replace("`t", '\t')
  return '"' + $text + '"'
}

# Writes content.js and returns $true, or lists the problems and returns $false
function Build-Content {
  $script:problems = @()
  $script:cellLinks = @()
  $cellFiles = @{}
  $notes = @()
  $table = Read-Table

  $rows = @()
  for ($i = 0; $i -lt $table['rows'].Count; $i++) {
    $line = $table['rows'][$i]
    $name, $question = $line -split ':\s+', 2
    $id = Get-Slug $name
    if (-not $question) { Add-Problem 'table.yml' "the row `"$line`" should look like `"- Name: Question?`"."; continue }
    if (-not $id -or $id -eq 'bill') { Add-Problem 'table.yml' "`"$name`" can't be used as the name of a row."; continue }
    if (@($rows | Where-Object { $_.id -eq $id }).Count) { Add-Problem 'table.yml' "lists the row `"$name`" twice."; continue }
    $rows += @{ id = $id; name = Remove-Quotes $name; question = Remove-Quotes $question; gap = $table['gaps'] -contains $i }
  }

  # Compare names without regard to capitals, as Windows does, so GitHub gives the same result
  $rowFiles = @{}
  $rowsPath = Join-Path $root 'rows'
  if (Test-Path $rowsPath) { foreach ($file in Get-ChildItem $rowsPath -File) { $rowFiles[$file.Name.ToLowerInvariant()] = "rows/$($file.Name)" } }
  foreach ($row in $rows) {
    $row['text'] = ''
    $name = "$($row.id).md"
    if (-not $rowFiles.ContainsKey($name)) { continue }
    $file = $rowFiles[$name]
    $rowFiles.Remove($name)
    $lines = Read-Lines $file
    if ($null -eq $lines) { continue }
    if ($lines[0].Trim() -eq '---') { Add-Problem $file 'should contain only text, without --- lines. The name and question of a row are in table.yml.'; continue }
    $row['text'] = Get-Text $file $lines 0
    if (-not $row['text']) { Add-Problem $file 'is empty. Delete it if the row needs no explanation.' }
  }
  foreach ($file in $rowFiles.Values | Sort-Object) { $notes += "$($file): not shown, because no row in table.yml has this name." }

  $folders = @{}
  $billsPath = Join-Path $root 'bills'
  if (Test-Path $billsPath) { foreach ($folder in Get-ChildItem $billsPath -Directory) { $folders[$folder.Name.ToLowerInvariant()] = $folder } }

  $columns = @()
  $listed = @{}
  foreach ($group in 'bills', 'proposals') {
    foreach ($entry in $table[$group]) {
      $id = $entry.Trim('/').ToLowerInvariant()
      if ($listed.ContainsKey($id)) { Add-Problem 'table.yml' "lists `"$entry`" twice."; continue }
      $listed[$id] = $true
      if (-not $folders.ContainsKey($id)) { Add-Problem 'table.yml' "lists `"$entry`", but there is no folder bills/$entry."; continue }
      $folder = $folders[$id]
      $files = @{}
      foreach ($file in Get-ChildItem $folder.FullName -File) { $files[$file.Name.ToLowerInvariant()] = "bills/$($folder.Name)/$($file.Name)" }

      if (-not $files.ContainsKey('bill.md')) { Add-Problem "bills/$($folder.Name)/bill.md" 'does not exist.'; continue }
      $bill = Read-Markdown $files['bill.md'] @('name', 'note', 'link') @()
      if ($bill) {
        if ($bill['link'] -and $bill['link'] -notmatch '^https?://\S+$') { Add-Problem $files['bill.md'] 'the link must start with https:// and contain no spaces.' }
        if ($bill['text']) { $notes += "$($files['bill.md']): the text below the second --- is not shown on the page." }
      }
      $files.Remove('bill.md')

      $cells = @()
      foreach ($row in $rows) {
        $name = "$($row.id).md"
        if (-not $files.ContainsKey($name)) { continue }
        $file = $files[$name]
        $files.Remove($name)
        $cellFiles["bills/$id/$name"] = $true
        $cell = Read-Markdown $file @('title') @('short', 'party', 'level')
        if (-not $cell) { continue }
        if ('', 'one', 'both' -cnotcontains $cell['party']) { Add-Problem $file "party must be `"one`" or `"both`", not `"$($cell['party'])`"." }
        if ($cell['level'] -and $levels -cnotcontains $cell['level']) { Add-Problem $file "level must be $($levels -join ', '), not `"$($cell['level'])`"." }
        if ($cell['level'] -and -not $cell['text']) { $notes += "$($file): the level is not shown, because the cell has no text below the second ---." }
        $parts = foreach ($key in 'title', 'short', 'party', 'level', 'text') { "$($key):$(ConvertTo-JsString $cell[$key])" }
        $cells += "    $(ConvertTo-JsString $row.id):{$($parts -join ',')}"
      }
      foreach ($file in $files.Values | Sort-Object) { $notes += "$($file): not shown, because no row in table.yml has this name." }

      if ($bill) {
        $parts = foreach ($key in 'name', 'note', 'link') { "$($key):$(ConvertTo-JsString $bill[$key])" }
        $isProposal = ($group -eq 'proposals').ToString().ToLowerInvariant()
        $columns += "  {id:$(ConvertTo-JsString $id),$($parts -join ','),proposal:$isProposal,cells:{`n$($cells -join ",`n")`n  }}"
      }
    }
  }
  foreach ($id in $folders.Keys | Sort-Object) {
    if ($listed.Count -and -not $listed.ContainsKey($id)) { $notes += "bills/$($folders[$id].Name): not shown, because table.yml does not list this folder." }
  }

  foreach ($link in $script:cellLinks) {
    if (-not $cellFiles.ContainsKey($link.target)) { Add-Problem $link.file "line $($link.line) links to $($link.address), but the table has no such cell. A link to another cell looks like ../frontier/penalties.md." }
  }

  foreach ($note in $notes) { Write-Host "Note: $note" -ForegroundColor Yellow }
  if ($script:problems.Count) {
    Write-Host 'The table was not updated. Please fix:' -ForegroundColor Red
    foreach ($problem in $script:problems) {
      Write-Host "- $($problem[0]): $($problem[1])" -ForegroundColor Red
      if ($env:GITHUB_ACTIONS) { Write-Host "::error file=$($problem[0])::$($problem[0]): $($problem[1])" }
    }
    return $false
  }

  $texts = foreach ($key in $textKeys) { "  $(ConvertTo-JsString $key):$(ConvertTo-JsString $table[$key])" }
  $rowLines = foreach ($row in $rows) { "  {id:$(ConvertTo-JsString $row.id),name:$(ConvertTo-JsString $row.name),question:$(ConvertTo-JsString $row.question),gap:$($row.gap.ToString().ToLowerInvariant()),text:$(ConvertTo-JsString $row.text)}" }
  $js = @(
    '// Made by build.ps1. Do not edit this file: edit table.yml and the files in bills/ and rows/ instead.'
    "const texts={`n$($texts -join ",`n")`n};"
    "const bills=[`n$($columns -join ",`n")`n];"
    "const rows=[`n$($rowLines -join ",`n")`n];"
  ) -join "`n"
  [IO.File]::WriteAllText($output, $js + "`n", $utf8)
  return $true
}

if (-not $Preview) {
  if (Build-Content) { Write-Host 'Built comparison-table/content.js'; exit 0 }
  exit 1
}

# Opens the page in the default web browser, even if Windows opens .html files in another program.
# It asks Windows which program opens https links.
function Open-InBrowser([string]$path) {
  if ($env:OS -ne 'Windows_NT') { Invoke-Item $path; return }
  $address = ([Uri](Resolve-Path $path).ProviderPath).AbsoluteUri
  $browser = ''
  try {
    $shell = Add-Type -Name Shell -Namespace Preview -PassThru -MemberDefinition @'
[DllImport("shlwapi.dll", CharSet = CharSet.Unicode)]
public static extern int AssocQueryString(int flags, int what, string scheme, string verb, System.Text.StringBuilder result, ref int length);
'@
    $length = 1024
    $result = New-Object Text.StringBuilder $length
    # 0x1000: the name is a link type such as https. 2: return the path of the program.
    if ($shell::AssocQueryString(0x1000, 2, 'https', 'open', $result, [ref]$length) -eq 0) { $browser = $result.ToString() }
  } catch { }
  # Without a usual default browser, Windows names one of its own helper programs. Use Edge then.
  if (-not $browser -or $browser.StartsWith($env:SystemRoot, [StringComparison]::OrdinalIgnoreCase)) { $browser = 'msedge' }
  try { Start-Process $browser $address }
  catch { Write-Host "Could not start a browser. Open this address in your browser: $address" -ForegroundColor Yellow }
}

# Preview: open the page, then rebuild after every saved change until the window is closed
$opened = $false
$seen = $null
while ($true) {
  $files = Get-ChildItem (Join-Path $root 'table.yml'), (Join-Path $root 'bills'), (Join-Path $root 'rows') -Recurse -ErrorAction SilentlyContinue
  $state = @($files | ForEach-Object { "$($_.FullName) $($_.LastWriteTimeUtc.Ticks)" }) -join '|'
  if ($state -ne $seen) {
    $seen = $state
    Write-Host "`n$(Get-Date -Format 'HH:mm:ss')"
    if (Build-Content) {
      if ($opened) { Write-Host 'Updated. Refresh the page in your browser.' -ForegroundColor Green }
      else {
        Open-InBrowser $page
        $opened = $true
        Write-Host 'The page is open in your browser. Keep this window open while you edit: after each save, refresh the page. Close this window when you are done.' -ForegroundColor Green
      }
    }
  }
  Start-Sleep -Seconds 1
}
