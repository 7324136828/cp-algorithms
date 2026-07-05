param(
    [string]$SrcFolder = "src",
    [string]$TargetFolder = "output_txt"
)

$src = Resolve-Path $SrcFolder
$mdFiles = Get-ChildItem -Path $src -Recurse -Filter "*.md"

if ($mdFiles.Count -eq 0) {
    Write-Host "No markdown files found in '$SrcFolder'."
    exit 0
}

$converted = 0
$failed = 0

foreach ($file in $mdFiles) {
    $rel = $file.FullName.Substring($src.Path.Length).TrimStart('\', '/')
    $outFile = Join-Path $TargetFolder ($rel -replace '\.md$', '.txt')
    $outDir = Split-Path $outFile

    New-Item -ItemType Directory -Force -Path $outDir | Out-Null

    pandoc $file.FullName -t plain --wrap=none -o $outFile 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  OK  $rel"
        $converted++
    } else {
        Write-Warning "FAIL  $rel"
        $failed++
    }
}

Write-Host ""
Write-Host "Done. Converted: $converted  Failed: $failed"
Write-Host "Output written to '$TargetFolder\'"
