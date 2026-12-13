# Inspect source without loading the application or calling the system engine.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$path = Join-Path $root 'outputs/HyperV-Off-Console.ps1'
$text = Get-Content -Raw -LiteralPath $path
foreach ($event in @(
    '$ConfirmCancel.Add_Click({ Close-Sheet })',
    '$ConfirmCloseX.Add_Click({ Close-Sheet })',
    'if ($e.Key -eq [Windows.Input.Key]::Escape -and $script:overlay) { Close-Sheet; $e.Handled = $true }',
    'if ($e.OriginalSource -eq $sender) { Close-Sheet }'
)) {
    if (-not $text.Contains($event)) { throw "Review cancellation handler $event" }
}
$errors = $null
$ast = [Management.Automation.Language.Parser]::ParseFile($path, [ref]$null, [ref]$errors)
if ($errors.Count) { throw $errors[0] }
$close = $ast.FindAll({
    param($node)
    $node -is [Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Close-Sheet'
}, $true)
if ($close.Count -ne 1) { throw 'Expected a single Close-Sheet handler' }
# Allow UI state changes and focus only. Never evaluate repository code.
$expected = @'
{
    if (-not $script:overlay) { return }
    $ConfirmOverlay.Visibility = 'Collapsed'
    $HelpOverlay.Visibility = 'Collapsed'
    $script:overlay = ''
    $PrimaryButton.Focus() | Out-Null
}
'@
if ($close[0].Body.Extent.Text.Replace("`r", '') -cne $expected.Replace("`r", '')) {
    throw 'Review changes to Close-Sheet before release'
}
$guide = Get-Content -LiteralPath (Join-Path $root 'outputs/README-HyperV-Off-Console.md') -Raw -Encoding UTF8
foreach ($phrase in 'reduces Windows security','Offline recovery','BitLocker recovery key','Cancel','System') {
    if (-not $guide.Contains($phrase)) { throw "Missing guidance for $phrase" }
}
