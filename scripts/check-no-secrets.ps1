param(
  [Parameter(Mandatory = $true)]
  [string]$Path
)

$ErrorActionPreference = "Stop"

$repoRoot = Resolve-Path -LiteralPath $Path
$repoRootPath = $repoRoot.ProviderPath.TrimEnd("\", "/")

$blockedPathPatterns = @(
  '(^|[\\/])\.env($|\.)',
  '\.pem$',
  '\.p12$',
  '\.key$',
  '(^|[\\/])credentials($|[\\/\.])',
  '(^|[\\/])secrets?($|[\\/\.])',
  '(^|[\\/])cookies?($|[\\/\.])',
  '(^|[\\/])logs?($|[\\/\.])'
)

$contentPatterns = @(
  @{
    Name = "Hardcoded bearer token"
    Pattern = 'Authorization["'']?\s*:\s*["'']?Bearer\s+(?!\$\{[A-Z0-9_]+\})([A-Za-z0-9_\-\.=]{12,})'
  },
  @{
    Name = "OpenAI-style key"
    Pattern = 'sk-[A-Za-z0-9_\-]{16,}'
  },
  @{
    Name = "Likely API key assignment"
    Pattern = '(API_KEY|FAL_KEY|TOKEN|SECRET)\s*=\s*["'']?(?!paste-your-own|your-|example|\$\{[A-Z0-9_]+\})([A-Za-z0-9_\-\.]{12,})'
  }
)

$failures = New-Object System.Collections.Generic.List[string]

$files = Get-ChildItem -LiteralPath $repoRootPath -Recurse -Force -File |
  Where-Object { $_.FullName -notmatch "\\.git\\" }

foreach ($file in $files) {
  $fullPath = $file.FullName
  if ($fullPath.StartsWith($repoRootPath, [System.StringComparison]::OrdinalIgnoreCase)) {
    $relative = $fullPath.Substring($repoRootPath.Length).TrimStart("\", "/")
  } else {
    $relative = $fullPath
  }

  foreach ($pathPattern in $blockedPathPatterns) {
    if ($relative -match $pathPattern) {
      $failures.Add("Blocked file path: $relative")
    }
  }

  $bytes = [System.IO.File]::ReadAllBytes($file.FullName)
  if ($bytes.Length -gt 1048576) {
    continue
  }

  $text = [System.Text.Encoding]::UTF8.GetString($bytes)
  foreach ($contentPattern in $contentPatterns) {
    if ($text -match $contentPattern.Pattern) {
      $failures.Add("$($contentPattern.Name): $relative")
    }
  }
}

if ($failures.Count -gt 0) {
  Write-Output "Lead magnet secret scan failed:"
  $failures | Sort-Object -Unique | ForEach-Object { Write-Output " - $_" }
  exit 1
}

Write-Output "Lead magnet secret scan passed. No obvious secrets found."
