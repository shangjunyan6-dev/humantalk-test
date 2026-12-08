param(
  [Parameter(Mandatory=$true)]
  [ValidateSet('missing','empty','bad-backend','utf16','unreachable-server')]
  [string]$Case,
  [string]$Repo = 'C:\Users\ASUS\Desktop\humantalk\HumanTalk-zjunlp\HumanTalk-main',
  [string]$TestRoot = 'C:\Users\ASUS\Desktop\humantalk\cli-tests\prepared'
)
$ErrorActionPreference = 'Stop'
# Native CLI failures are expected in these cases; do not let PowerShell promote
# their stderr text to a terminating script error before the exit code is logged.
$PSNativeCommandUseErrorActionPreference = $false
$cli = Join-Path $Repo '.venv\Scripts\humantalk.exe'
$gguf = Join-Path $Repo 'humantalk-12b-Q8_0.gguf'
$inputDir = Join-Path $TestRoot 'inputs'
$sample = Join-Path $inputDir 'sample.txt'
$logDir = Join-Path $TestRoot 'records'
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$logPath = Join-Path $logDir 'exception-results.jsonl'
$csvPath = Join-Path $logDir 'exception-results.csv'
switch ($Case) {
  'missing' { $inputPath = Join-Path $inputDir 'missing-input.md'; $cliArgs = @('polish',$inputPath,'--gguf',$gguf,'--json','-q') }
  'empty' { $inputPath = Join-Path $inputDir 'empty.txt'; $cliArgs = @('polish',$inputPath,'--gguf',$gguf,'--json','-q') }
  'bad-backend' { $inputPath = $sample; $cliArgs = @('polish',$inputPath,'--backend','invalid','--json','-q') }
  'utf16' { $inputPath = Join-Path $inputDir 'utf16.txt'; $cliArgs = @('polish',$inputPath,'--gguf',$gguf,'--json','-q') }
  'unreachable-server' { $inputPath = $sample; $cliArgs = @('polish',$inputPath,'--server-url','http://127.0.0.1:1/v1','--json','-q') }
}
if (!(Test-Path -LiteralPath $cli)) { throw "CLI not found: $cli" }
if ($Case -in @('empty','utf16') -and !(Test-Path -LiteralPath $inputPath)) { throw "Run prepare-fixtures.py first: $inputPath" }
$started = Get-Date
$timer = [Diagnostics.Stopwatch]::StartNew()
$stderrPath = Join-Path ([IO.Path]::GetTempPath()) ("humantalk-exception-" + [guid]::NewGuid().ToString('N') + '.stderr.txt')
$stdoutPath = Join-Path ([IO.Path]::GetTempPath()) ("humantalk-exception-" + [guid]::NewGuid().ToString('N') + '.stdout.txt')
$proc = Start-Process -FilePath $cli -ArgumentList $cliArgs -NoNewWindow -Wait -PassThru -RedirectStandardOutput $stdoutPath -RedirectStandardError $stderrPath
$code = $proc.ExitCode
$timer.Stop()
$stderrText = if (Test-Path -LiteralPath $stderrPath) { Get-Content -LiteralPath $stderrPath -Raw } else { '' }
$stdoutText = if (Test-Path -LiteralPath $stdoutPath) { Get-Content -LiteralPath $stdoutPath -Raw } else { '' }
$outputText = ($stdoutText + "`n" + $stderrText).Trim()
$null = Remove-Item -LiteralPath $stderrPath -Force -ErrorAction SilentlyContinue
$null = Remove-Item -LiteralPath $stdoutPath -Force -ErrorAction SilentlyContinue
$record = [ordered]@{
  started_at=$started.ToString('o'); case=$Case; input=$inputPath; command=('& "' + $cli + '" ' + (($cliArgs | ForEach-Object { '"' + $_ + '"' }) -join ' '))
  exit_code=$code; expected_failure=($code -ne 0); passed=($code -ne 0)
  elapsed_seconds=[math]::Round($timer.Elapsed.TotalSeconds,2); output=$outputText
}
($record | ConvertTo-Json -Depth 8 -Compress) | Add-Content -Encoding utf8 $logPath
$csvRecord = [pscustomobject]@{
  started_at=$record.started_at; case=$Case; input=$inputPath; command=$record.command
  expected_failure=$record.expected_failure; passed=$record.passed; exit_code=$code
  elapsed_seconds=$record.elapsed_seconds; output=$outputText
}
if (Test-Path -LiteralPath $csvPath) { $csvRecord | Export-Csv -LiteralPath $csvPath -NoTypeInformation -Append -Encoding UTF8 }
else { $csvRecord | Export-Csv -LiteralPath $csvPath -NoTypeInformation -Encoding UTF8 }
Write-Host "Case: $Case | expected_failure=$($record.expected_failure) | elapsed=$($record.elapsed_seconds)s"
Write-Host "Logs: $csvPath ; $logPath"
Write-Output $outputText
