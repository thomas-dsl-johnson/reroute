# Run Flutter tests with coverage
flutter test --coverage ./lib

# Extract coverage details from lcov.info and display in terminal
Write-Host "Coverage Summary:" -ForegroundColor Cyan
Write-Host "===================" -ForegroundColor Gray

# Get coverage details and format the output
$content = Get-Content coverage/lcov.info
$currentFile = ""
$linesFound = 0
$linesHit = 0
$uncoveredLines = @()

foreach ($line in $content) {
    if ($line -match '^SF:(.*)') {
        # New source file
        if ($currentFile -ne "") {
            # Display results for previous file
            $coverage = if ($linesFound -gt 0) { [math]::Round(($linesHit / $linesFound) * 100, 2) } else { 0 }
            Write-Host "`nFile: $currentFile" -ForegroundColor Green
            Write-Host "Lines Found: $linesFound, Lines Hit: $linesHit, Coverage: $coverage%" -ForegroundColor Yellow
            
            if ($uncoveredLines.Count -gt 0) {
                Write-Host "Uncovered Lines: $($uncoveredLines -join ', ')" -ForegroundColor Red
            } else {
                Write-Host "All lines covered!" -ForegroundColor Green
            }
        }
        
        $currentFile = $matches[1]
        $linesFound = 0
        $linesHit = 0
        $uncoveredLines = @()
    }
    elseif ($line -match '^DA:(\d+),(\d+)') {
        # Line coverage data: DA:line_number,hit_count
        $lineNumber = [int]$matches[1]
        $hitCount = [int]$matches[2]
        $linesFound++
        
        if ($hitCount -gt 0) {
            $linesHit++
        } else {
            $uncoveredLines += $lineNumber
        }
    }
}

# Display results for the last file
if ($currentFile -ne "") {
    $coverage = if ($linesFound -gt 0) { [math]::Round(($linesHit / $linesFound) * 100, 2) } else { 0 }
    Write-Host "`nFile: $currentFile" -ForegroundColor Green
    Write-Host "Lines Found: $linesFound, Lines Hit: $linesHit, Coverage: $coverage%" -ForegroundColor Yellow
    
    if ($uncoveredLines.Count -gt 0) {
        Write-Host "Uncovered Lines: $($uncoveredLines -join ', ')" -ForegroundColor Red
    } else {
        Write-Host "All lines covered!" -ForegroundColor Green
    }
}

Write-Host "`n===================" -ForegroundColor Gray