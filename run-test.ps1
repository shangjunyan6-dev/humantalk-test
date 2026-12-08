param(
  [Parameter(Mandatory=$true)]
  [ValidateSet('txt','markdown','html','csv','long')]
  [string]$Case,
  [string]$Repo = 'C:\Users\ASUS\Desktop\humantalk\HumanTalk-zjunlp\HumanTalk-main',
  [string]$TestRoot = 'C:\Users\ASUS\Desktop\humantalk\cli-tests\prepared'
)
$ErrorActionPreference = 'Stop'
$cli = Join-Path $Repo '.venv\Scripts\humantalk.exe'
$gguf = Join-Path $Repo 'humantalk-12b-Q8_0.gguf'
$inputNames = @{ txt='sample.txt'; markdown='sample.md'; html='sample.html'; csv='sample.csv'; long='long.md' }
$inputPath = Join-Path (Join-Path $TestRoot 'inputs') $inputNames[$Case]
if (!(Test-Path -LiteralPath $cli)) { throw "CLI not found: $cli" }
if (!(Test-Path -LiteralPath $gguf)) { throw "GGUF not found: $gguf" }
if (!(Test-Path -LiteralPath $inputPath)) { throw "Input not found: $inputPath" }
$outDir = Join-Path $TestRoot 'outputs'
$recordDir = Join-Path $TestRoot 'records'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
New-Item -ItemType Directory -Force -Path $recordDir | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$output = Join-Path $outDir "$Case-$stamp.md"
$logPath = Join-Path $recordDir 'results.jsonl'
$csvPath = Join-Path $recordDir 'results.csv'
$argList = @('polish', $inputPath, '--gguf', $gguf, '-o', $output, '--json', '-q')
$displayParts = @($cli) + $argList
$displayCommand = '& ' + (($displayParts | ForEach-Object { '"' + $_.Replace('"','`"') + '"' }) -join ' ')
$started = Get-Date
$timer = [System.Diagnostics.Stopwatch]::StartNew()
$stderrPath = Join-Path ([IO.Path]::GetTempPath()) ("humantalk-test-" + [guid]::NewGuid().ToString('N') + '.stderr.txt')
$stdoutPath = Join-Path ([IO.Path]::GetTempPath()) ("humantalk-test-" + [guid]::NewGuid().ToString('N') + '.stdout.txt')
$proc = Start-Process -FilePath $cli -ArgumentList $argList -NoNewWindow -Wait -PassThru -RedirectStandardOutput $stdoutPath -RedirectStandardError $stderrPath
$exitCode = $proc.ExitCode
$timer.Stop()
$stdout = if (Test-Path -LiteralPath $stdoutPath) { Get-Content -LiteralPath $stdoutPath -Raw } else { '' }
$stderrText = if (Test-Path -LiteralPath $stderrPath) { Get-Content -LiteralPath $stderrPath -Raw } else { '' }
$stderrText = $stderrText.Trim()
$null = Remove-Item -LiteralPath $stderrPath -Force -ErrorAction SilentlyContinue
$null = Remove-Item -LiteralPath $stdoutPath -Force -ErrorAction SilentlyContinue
$report = $null
try { $report = $stdout | ConvertFrom-Json } catch {}
$inputBytes = (Get-Item -LiteralPath $inputPath).Length
$outputBytes = if (Test-Path -LiteralPath $output) { (Get-Item -LiteralPath $output).Length } else { 0 }
$success = ($exitCode -eq 0 -and $outputBytes -gt 0)
$record = [ordered]@{
  started_at = $started.ToString('o'); case = $Case; input = (Resolve-Path -LiteralPath $inputPath).Path
  output = $output; command = $displayCommand; exit_code = $exitCode; success = $success
  elapsed_seconds = [math]::Round($timer.Elapsed.TotalSeconds, 2); input_bytes = $inputBytes; output_bytes = $outputBytes
  cli_report = $report; error = $stderrText
}
($record | ConvertTo-Json -Depth 12 -Compress) | Add-Content -Encoding utf8 $logPath
$csvRecord = [pscustomobject]@{
  started_at=$record.started_at; case=$Case; input=$record.input; output=$output; command=$displayCommand
  success=$success; exit_code=$exitCode; elapsed_seconds=$record.elapsed_seconds
  input_bytes=$inputBytes; output_bytes=$outputBytes
  chunks=$report.chunks; retried=$report.retried; kept_original=$report.kept_original
  error=$stderrText
}
if (Test-Path -LiteralPath $csvPath) { $csvRecord | Export-Csv -LiteralPath $csvPath -NoTypeInformation -Append -Encoding UTF8 }
else { $csvRecord | Export-Csv -LiteralPath $csvPath -NoTypeInformation -Encoding UTF8 }
Write-Host "Case: $Case | success=$success | elapsed=$($record.elapsed_seconds)s"
Write-Host "Output: $output"
Write-Host "Logs: $csvPath ; $logPath"
if ($stdout) { Write-Output $stdout }
if ($exitCode -ne 0) { exit $exitCode }
