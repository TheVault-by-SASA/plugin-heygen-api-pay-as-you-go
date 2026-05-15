param(
  [Parameter(Position = 0)]
  [string]$Command = "help",

  [string]$Key,
  [string]$Client,
  [string]$ClientConfigPath,
  [string]$Prompt,
  [string]$Text,
  [string]$BodyJson,
  [string]$FilePath,
  [string]$VideoId,
  [string]$SessionId,
  [string]$ResourceId,
  [string]$GroupId,
  [Alias("CloneId", "AvatarCloneId")]
  [string]$AvatarId,
  [string]$VoiceId,
  [string]$StyleId,
  [string]$Title,
  [ValidateSet("avatar_iv", "avatar_v")]
  [string]$Engine = "avatar_v",
  [ValidateSet("16:9", "9:16")]
  [string]$AspectRatio = "16:9",
  [ValidateSet("720p", "1080p", "4k")]
  [string]$Resolution = "1080p",
  [ValidateSet("", "landscape", "portrait")]
  [string]$Orientation = "",
  [ValidateSet("", "public", "private")]
  [string]$Ownership = "",
  [ValidateSet("", "public", "private")]
  [string]$VoiceType = "",
  [string]$Language,
  [ValidateSet("", "male", "female")]
  [string]$Gender = "",
  [ValidateSet("generate", "chat")]
  [string]$Mode = "generate",
  [int]$Limit = 10,
  [string]$Token,
  [string]$OutputPath,
  [double]$ExpectedSeconds = 0,
  [double]$RatePerMinute = 4.0,
  [int]$WordsPerMinute = 150,
  [switch]$Force,
  [switch]$Wait,
  [int]$TimeoutSeconds = 1200,
  [int]$PollSeconds = 8,

  [ValidateSet("GET", "POST", "PATCH", "DELETE", "PUT")]
  [string]$Method = "GET",
  [string]$Path
)

$ErrorActionPreference = "Stop"
$BaseUrl = "https://api.heygen.com"
$CredentialDir = Join-Path $HOME ".heygen"
$CredentialPath = Join-Path $CredentialDir "codex-api-pay-as-you-go.key"
$ClientCredentialDir = Join-Path $CredentialDir "clients"
$script:ClientContext = $null

function Write-Json($Value) {
  $Value | ConvertTo-Json -Depth 100
}

function Fail([string]$Code, [string]$Message, [string]$Hint = "", [int]$ExitCode = 1) {
  $payload = @{
    error = @{
      code = $Code
      message = $Message
      hint = $Hint
    }
  }
  [Console]::Error.WriteLine(($payload | ConvertTo-Json -Depth 20 -Compress))
  exit $ExitCode
}

function ConvertTo-ClientSlug([string]$Value) {
  if ([string]::IsNullOrWhiteSpace($Value)) { return "" }
  $slug = $Value.Trim().ToLowerInvariant()
  $slug = $slug -replace "[^a-z0-9._-]+", "-"
  $slug = $slug -replace "^-+|-+$", ""
  if ([string]::IsNullOrWhiteSpace($slug)) {
    Fail "invalid_client" "Client name could not be converted into a safe slug." "Use letters, numbers, dash, underscore, or dot." 2
  }
  return $slug
}

function Find-UpwardsFile([string]$FileName) {
  $current = (Get-Location).ProviderPath
  while (-not [string]::IsNullOrWhiteSpace($current)) {
    $candidate = Join-Path $current $FileName
    if (Test-Path -LiteralPath $candidate -PathType Leaf) {
      return $candidate
    }
    $parent = Split-Path -Parent $current
    if ([string]::IsNullOrWhiteSpace($parent) -or $parent -eq $current) { break }
    $current = $parent
  }
  return $null
}

function Read-DotEnvFile([string]$PathToEnv) {
  $values = @{}
  if ([string]::IsNullOrWhiteSpace($PathToEnv) -or -not (Test-Path -LiteralPath $PathToEnv -PathType Leaf)) {
    return $values
  }

  foreach ($line in Get-Content -LiteralPath $PathToEnv) {
    $trimmed = $line.Trim()
    if ([string]::IsNullOrWhiteSpace($trimmed) -or $trimmed.StartsWith("#")) { continue }
    if ($trimmed -match "^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)\s*$") {
      $name = $matches[1]
      $value = $matches[2].Trim()
      if (($value.StartsWith('"') -and $value.EndsWith('"')) -or ($value.StartsWith("'") -and $value.EndsWith("'"))) {
        $value = $value.Substring(1, $value.Length - 2)
      }
      $values[$name] = $value
    }
  }
  return $values
}

function Get-ConfigProperty($Config, [string]$Name) {
  if ($null -eq $Config -or [string]::IsNullOrWhiteSpace($Name)) { return "" }
  $prop = $Config.PSObject.Properties[$Name]
  if ($null -eq $prop -or $null -eq $prop.Value) { return "" }
  return "$($prop.Value)"
}

function Resolve-ClientContext {
  if ($null -ne $script:ClientContext) { return $script:ClientContext }

  $configPath = $null
  if (-not [string]::IsNullOrWhiteSpace($ClientConfigPath)) {
    $configPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ClientConfigPath)
  }
  else {
    $configPath = Find-UpwardsFile "heygen.client.json"
  }

  $config = $null
  if (-not [string]::IsNullOrWhiteSpace($configPath) -and (Test-Path -LiteralPath $configPath -PathType Leaf)) {
    try {
      $config = Get-Content -Raw -LiteralPath $configPath | ConvertFrom-Json
    }
    catch {
      Fail "invalid_client_config" "heygen.client.json is not valid JSON." $_.Exception.Message 2
    }
  }

  $envPath = Find-UpwardsFile ".env"
  $projectEnv = Read-DotEnvFile $envPath

  $clientName = $Client
  if ([string]::IsNullOrWhiteSpace($clientName)) { $clientName = Get-ConfigProperty $config "client" }
  if ([string]::IsNullOrWhiteSpace($clientName)) { $clientName = Get-ConfigProperty $config "client_name" }
  if ([string]::IsNullOrWhiteSpace($clientName) -and $projectEnv.ContainsKey("HEYGEN_CLIENT")) { $clientName = $projectEnv["HEYGEN_CLIENT"] }
  if ([string]::IsNullOrWhiteSpace($clientName)) { $clientName = [Environment]::GetEnvironmentVariable("HEYGEN_CLIENT", "Process") }

  $slug = ConvertTo-ClientSlug $clientName
  $credentialPathForScope = if (-not [string]::IsNullOrWhiteSpace($slug)) {
    Join-Path $ClientCredentialDir "$slug.key"
  }
  else {
    $CredentialPath
  }

  $script:ClientContext = [pscustomobject]@{
    client = $clientName
    slug = $slug
    config_path = $configPath
    env_path = $envPath
    project_env = $projectEnv
    config = $config
    credential_path = $credentialPathForScope
  }
  return $script:ClientContext
}

function Resolve-ClientSetting([string]$Provided, [string]$EnvName, [string]$ConfigName) {
  if (-not [string]::IsNullOrWhiteSpace($Provided)) { return $Provided }
  $ctx = Resolve-ClientContext
  if ($ctx.project_env.ContainsKey($EnvName) -and -not [string]::IsNullOrWhiteSpace($ctx.project_env[$EnvName])) {
    return $ctx.project_env[$EnvName]
  }
  $configValue = Get-ConfigProperty $ctx.config $ConfigName
  if (-not [string]::IsNullOrWhiteSpace($configValue)) { return $configValue }
  return ""
}

function Test-ProjectEnvMatchesClient($Ctx) {
  if ([string]::IsNullOrWhiteSpace($Ctx.slug)) { return $true }

  if ($Ctx.project_env.ContainsKey("HEYGEN_CLIENT") -and -not [string]::IsNullOrWhiteSpace($Ctx.project_env["HEYGEN_CLIENT"])) {
    return (ConvertTo-ClientSlug $Ctx.project_env["HEYGEN_CLIENT"]) -eq $Ctx.slug
  }

  $configClient = Get-ConfigProperty $Ctx.config "client"
  if ([string]::IsNullOrWhiteSpace($configClient)) {
    $configClient = Get-ConfigProperty $Ctx.config "client_name"
  }
  if (-not [string]::IsNullOrWhiteSpace($configClient)) {
    return (ConvertTo-ClientSlug $configClient) -eq $Ctx.slug
  }

  return $false
}

function Read-EncryptedApiKey([string]$PathToKey) {
  try {
    $encrypted = Get-Content -Raw -LiteralPath $PathToKey
    $secure = $encrypted | ConvertTo-SecureString
    $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    try {
      return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
    }
    finally {
      if ($ptr -ne [IntPtr]::Zero) {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
      }
    }
  }
  catch {
    Fail "auth_unreadable" "The stored HeyGen API key could not be decrypted." "Save the key again for the current Windows user and client." 3
  }
}

function Save-ApiKey([string]$PlaintextKey) {
  if ([string]::IsNullOrWhiteSpace($PlaintextKey)) {
    Fail "missing_key" "No API key was provided." "Pass -Key or set HEYGEN_API_KEY." 2
  }

  $ctx = Resolve-ClientContext
  $targetCredentialPath = $ctx.credential_path
  $targetCredentialDir = Split-Path -Parent $targetCredentialPath
  New-Item -ItemType Directory -Force -Path $targetCredentialDir | Out-Null
  $secure = ConvertTo-SecureString $PlaintextKey.Trim() -AsPlainText -Force
  $encrypted = $secure | ConvertFrom-SecureString
  Set-Content -LiteralPath $targetCredentialPath -Value $encrypted -NoNewline
  Write-Json @{
    data = @{
      saved = $true
      client = $ctx.client
      client_slug = $ctx.slug
      credential_path = $targetCredentialPath
      plaintext_stored_in_plugin = $false
    }
  }
}

function Get-ApiKey {
  if (-not [string]::IsNullOrWhiteSpace($Key)) {
    return $Key.Trim()
  }

  $ctx = Resolve-ClientContext
  if ((Test-ProjectEnvMatchesClient $ctx) -and $ctx.project_env.ContainsKey("HEYGEN_API_KEY") -and -not [string]::IsNullOrWhiteSpace($ctx.project_env["HEYGEN_API_KEY"])) {
    return $ctx.project_env["HEYGEN_API_KEY"].Trim()
  }

  if (-not [string]::IsNullOrWhiteSpace($ctx.slug)) {
    $envSlug = ($ctx.slug -replace "[^A-Za-z0-9]", "_").ToUpperInvariant()
    $clientEnvNames = @(
      "HEYGEN_${envSlug}_API_KEY",
      "HEYGEN_API_KEY_${envSlug}"
    )
    foreach ($envName in $clientEnvNames) {
      $envValue = [Environment]::GetEnvironmentVariable($envName, "Process")
      if (-not [string]::IsNullOrWhiteSpace($envValue)) {
        return $envValue.Trim()
      }
    }
    if (Test-Path -LiteralPath $ctx.credential_path -PathType Leaf) {
      return Read-EncryptedApiKey $ctx.credential_path
    }
    Fail "auth_missing" "No HeyGen API key is configured for this client." "Run save-key -Client `"$($ctx.client)`" -Key <api-key>, or add HEYGEN_API_KEY to this project's .env." 3
  }

  if (-not [string]::IsNullOrWhiteSpace($env:HEYGEN_API_KEY)) {
    return $env:HEYGEN_API_KEY.Trim()
  }

  if (Test-Path -LiteralPath $CredentialPath -PathType Leaf) {
    return Read-EncryptedApiKey $CredentialPath
  }

  Fail "auth_missing" "No HeyGen API key is configured." "Set HEYGEN_API_KEY, add a project .env, or run save-key -Client <client> -Key <api-key>." 3
}

function ConvertTo-QueryString([hashtable]$Query) {
  $pairs = @()
  foreach ($entry in $Query.GetEnumerator()) {
    if ($null -ne $entry.Value -and "$($entry.Value)" -ne "") {
      $pairs += ("{0}={1}" -f [uri]::EscapeDataString($entry.Key), [uri]::EscapeDataString("$($entry.Value)"))
    }
  }
  if ($pairs.Count -eq 0) { return "" }
  return "?" + ($pairs -join "&")
}

function Invoke-HeyGenApi([string]$HttpMethod, [string]$ApiPath, $Body = $null, [hashtable]$Query = @{}, [switch]$RawResponse) {
  $apiKey = Get-ApiKey
  $uri = "$BaseUrl$ApiPath$(ConvertTo-QueryString $Query)"
  $headers = @{
    "x-api-key" = $apiKey
    "X-HeyGen-Source" = "codex-plugin"
    "User-Agent" = "codex-heygen-api-pay-as-you-go/0.1.2"
  }

  $params = @{
    Method = $HttpMethod
    Uri = $uri
    Headers = $headers
  }

  if ($null -ne $Body) {
    $params["ContentType"] = "application/json"
    $params["Body"] = ($Body | ConvertTo-Json -Depth 100 -Compress)
  }

  try {
    if ($RawResponse) {
      return Invoke-WebRequest @params
    }
    return Invoke-RestMethod @params
  }
  catch {
    $message = $_.Exception.Message
    $responseBody = $null
    if ($_.Exception.Response -and $_.Exception.Response.GetResponseStream()) {
      $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
      $responseBody = $reader.ReadToEnd()
    }
    if (-not [string]::IsNullOrWhiteSpace($responseBody)) {
      Fail "api_error" $responseBody "HeyGen returned an API error."
    }
    Fail "api_error" $message "Check the API key, balance, request body, and network."
  }
}

function Get-MimeType([string]$ResolvedPath) {
  switch ([System.IO.Path]::GetExtension($ResolvedPath).ToLowerInvariant()) {
    ".wav" { return "audio/wav" }
    ".mp3" { return "audio/mpeg" }
    ".mp4" { return "video/mp4" }
    ".webm" { return "video/webm" }
    ".png" { return "image/png" }
    ".jpg" { return "image/jpeg" }
    ".jpeg" { return "image/jpeg" }
    ".pdf" { return "application/pdf" }
    default { return "application/octet-stream" }
  }
}

function Invoke-HeyGenMultipartUpload([string]$ApiPath, [string]$UploadPath) {
  Require-Value $UploadPath "FilePath"
  $resolvedPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($UploadPath)
  if (-not (Test-Path -LiteralPath $resolvedPath -PathType Leaf)) {
    Fail "file_not_found" "Upload file was not found." $resolvedPath 2
  }

  $apiKey = Get-ApiKey
  Add-Type -AssemblyName System.Net.Http

  $client = New-Object System.Net.Http.HttpClient
  $content = New-Object System.Net.Http.MultipartFormDataContent
  $stream = $null
  try {
    $client.DefaultRequestHeaders.Add("x-api-key", $apiKey)
    $client.DefaultRequestHeaders.Add("X-HeyGen-Source", "codex-plugin")
    $client.DefaultRequestHeaders.Add("User-Agent", "codex-heygen-api-pay-as-you-go/0.1.2")

    $stream = [System.IO.File]::OpenRead($resolvedPath)
    $fileContent = New-Object System.Net.Http.StreamContent($stream)
    $fileContent.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::Parse((Get-MimeType $resolvedPath))
    $content.Add($fileContent, "file", [System.IO.Path]::GetFileName($resolvedPath))

    $response = $client.PostAsync("$BaseUrl$ApiPath", $content).GetAwaiter().GetResult()
    $responseBody = $response.Content.ReadAsStringAsync().GetAwaiter().GetResult()
    if (-not $response.IsSuccessStatusCode) {
      Fail "api_error" $responseBody "HeyGen returned an API error while uploading the asset."
    }
    return $responseBody | ConvertFrom-Json
  }
  catch {
    Fail "api_error" $_.Exception.Message "Check the file format, API key, and network."
  }
  finally {
    if ($content) { $content.Dispose() }
    if ($stream) { $stream.Dispose() }
    if ($client) { $client.Dispose() }
  }
}

function Get-WavInfo([string]$AudioPath) {
  Require-Value $AudioPath "FilePath"
  $resolvedPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($AudioPath)
  if (-not (Test-Path -LiteralPath $resolvedPath -PathType Leaf)) {
    Fail "file_not_found" "Audio file was not found." $resolvedPath 2
  }
  if ([System.IO.Path]::GetExtension($resolvedPath).ToLowerInvariant() -ne ".wav") {
    Fail "unsupported_duration_probe" "Automatic duration probing currently supports WAV files." "For non-WAV audio, pass -ExpectedSeconds to price-duration or convert to WAV first." 2
  }

  $fs = [System.IO.File]::OpenRead($resolvedPath)
  try {
    $br = New-Object System.IO.BinaryReader($fs)
    $riff = [System.Text.Encoding]::ASCII.GetString($br.ReadBytes(4))
    [void]$br.ReadUInt32()
    $wave = [System.Text.Encoding]::ASCII.GetString($br.ReadBytes(4))
    if ($riff -ne "RIFF" -or $wave -ne "WAVE") {
      Fail "invalid_wav" "The file is not a valid RIFF/WAVE file." $resolvedPath 2
    }

    $sampleRate = 0
    $channels = 0
    $bitsPerSample = 0
    $dataBytes = 0

    while ($fs.Position -lt $fs.Length) {
      $chunkId = [System.Text.Encoding]::ASCII.GetString($br.ReadBytes(4))
      $chunkSize = $br.ReadUInt32()
      if ($chunkId -eq "fmt ") {
        [void]$br.ReadUInt16()
        $channels = $br.ReadUInt16()
        $sampleRate = $br.ReadUInt32()
        [void]$br.ReadUInt32()
        [void]$br.ReadUInt16()
        $bitsPerSample = $br.ReadUInt16()
        if ($chunkSize -gt 16) {
          $fs.Seek($chunkSize - 16, [System.IO.SeekOrigin]::Current) | Out-Null
        }
      }
      elseif ($chunkId -eq "data") {
        $dataBytes = $chunkSize
        $fs.Seek($chunkSize, [System.IO.SeekOrigin]::Current) | Out-Null
      }
      else {
        $fs.Seek($chunkSize, [System.IO.SeekOrigin]::Current) | Out-Null
      }
      if ($chunkSize % 2 -eq 1) {
        $fs.Seek(1, [System.IO.SeekOrigin]::Current) | Out-Null
      }
    }

    if ($sampleRate -le 0 -or $channels -le 0 -or $bitsPerSample -le 0 -or $dataBytes -le 0) {
      Fail "invalid_wav" "Could not read WAV duration metadata." $resolvedPath 2
    }

    $bytesPerSecond = $sampleRate * $channels * ($bitsPerSample / 8.0)
    $seconds = $dataBytes / $bytesPerSecond
    return @{
      path = $resolvedPath
      bytes = (Get-Item -LiteralPath $resolvedPath).Length
      sample_rate = $sampleRate
      channels = $channels
      bits_per_sample = $bitsPerSample
      duration_seconds = $seconds
    }
  }
  finally {
    if ($fs) { $fs.Dispose() }
  }
}

function New-PriceQuote([double]$DurationSeconds, [string]$InputType, [string]$Basis) {
  if ($DurationSeconds -le 0) {
    Fail "missing_duration" "Duration must be greater than zero." "Pass -ExpectedSeconds or provide a readable WAV file." 2
  }
  if ($RatePerMinute -le 0) {
    Fail "invalid_rate" "RatePerMinute must be greater than zero." "Use the current HeyGen API rate for the target service." 2
  }

  $minutes = $DurationSeconds / 60.0
  $estimated = $minutes * $RatePerMinute
  $ctx = Resolve-ClientContext
  return @{
    data = @{
      client = $ctx.client
      client_slug = $ctx.slug
      input_type = $InputType
      estimate_basis = $Basis
      duration_seconds = [math]::Round($DurationSeconds, 3)
      duration_minutes = [math]::Round($minutes, 4)
      rate_per_minute_usd = [math]::Round($RatePerMinute, 4)
      estimated_cost_usd = [math]::Round($estimated, 4)
      display_cost_usd = [math]::Round($estimated, 2)
      default_engine = $Engine
      default_resolution = $Resolution
      default_aspect_ratio = $AspectRatio
      requires_confirmation_before_generation = $true
      confirmation_rule = "Do not upload assets or call generation endpoints until the user confirms this price and configuration."
    }
  }
}

function Get-TextDurationEstimate([string]$ScriptText) {
  Require-Value $ScriptText "Text"
  if ($WordsPerMinute -le 0) {
    Fail "invalid_words_per_minute" "WordsPerMinute must be greater than zero." "Use a realistic spoken pace, commonly 130-170 WPM." 2
  }
  $matches = [regex]::Matches($ScriptText, "[\p{L}\p{N}']+")
  $wordCount = $matches.Count
  if ($wordCount -le 0) {
    Fail "missing_text" "Text does not contain words to estimate." "Pass a script or provide -ExpectedSeconds." 2
  }
  return @{
    word_count = $wordCount
    duration_seconds = ($wordCount / [double]$WordsPerMinute) * 60.0
  }
}

function Save-HeyGenVideo([string]$Id, [string]$TargetPath) {
  Require-Value $Id "VideoId"
  $video = Invoke-HeyGenApi "GET" "/v3/videos/$Id"
  $url = $video.data.video_url
  if ([string]::IsNullOrWhiteSpace($url)) {
    Write-Json $video
    Fail "not_downloadable" "This video does not have a video_url yet." "Wait until status is completed, then try again."
  }

  if ([string]::IsNullOrWhiteSpace($TargetPath)) {
    $TargetPath = Join-Path (Get-Location) "$Id.mp4"
  }
  $resolvedOutput = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($TargetPath)
  $parent = Split-Path -Parent $resolvedOutput
  if (-not [string]::IsNullOrWhiteSpace($parent)) {
    New-Item -ItemType Directory -Force -Path $parent | Out-Null
  }
  if ((Test-Path -LiteralPath $resolvedOutput) -and -not $Force) {
    Fail "file_exists" "Output file already exists." "Pass -Force or choose another -OutputPath." 2
  }

  Invoke-WebRequest -Uri $url -OutFile $resolvedOutput | Out-Null
  return @{
    video_id = $Id
    path = $resolvedOutput
    video_page_url = $video.data.video_page_url
  }
}

function Require-Value([string]$Value, [string]$Name) {
  if ([string]::IsNullOrWhiteSpace($Value)) {
    Fail "missing_argument" "$Name is required." "Run help to see examples." 2
  }
}

function ConvertFrom-BodyJson([string]$Json) {
  Require-Value $Json "BodyJson"
  try {
    return $Json | ConvertFrom-Json
  }
  catch {
    Fail "invalid_json" "BodyJson is not valid JSON." $_.Exception.Message 2
  }
}

function Wait-ForVideo([string]$Id) {
  Require-Value $Id "VideoId"
  $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
  do {
    $result = Invoke-HeyGenApi "GET" "/v3/videos/$Id"
    $status = $result.data.status
    if ($status -eq "completed") {
      return $result
    }
    if ($status -eq "failed") {
      Write-Json $result
      exit 1
    }
    Start-Sleep -Seconds $PollSeconds
  } while ((Get-Date) -lt $deadline)

  $partial = Invoke-HeyGenApi "GET" "/v3/videos/$Id"
  Write-Json $partial
  Fail "timeout" "Timed out while waiting for video completion." "Resume with video-get -VideoId $Id." 4
}

function Get-HelpPayload {
  return @{
    data = @{
      commands = @(
        "client-show [-Client <client>] [-ClientConfigPath <path>]",
        "save-key -Client <client> -Key <api-key>",
        "me -Client <client>",
        "price-audio -Client <client> -FilePath <wav> [-RatePerMinute 4]",
        "price-text -Client <client> -Text <script> [-WordsPerMinute 150] [-RatePerMinute 4]",
        "price-duration -Client <client> -ExpectedSeconds <seconds> [-RatePerMinute 4]",
        "asset-create -Client <client> -FilePath <file>",
        "avatar-audio-create -Client <client> -FilePath <audio> -AvatarId <avatar-id-or-clone-id> -Engine avatar_v -AspectRatio 16:9 -Resolution 1080p [-Wait] [-OutputPath <mp4>]",
        "avatar-text-create -Client <client> -Text <script> -AvatarId <avatar-id-or-clone-id> [-VoiceId <voice-id>] -Engine avatar_v -AspectRatio 16:9 -Resolution 1080p [-Wait] [-OutputPath <mp4>]",
        "video-agent-create -Client <client> -Prompt <prompt> [-AvatarId <avatar-id-or-clone-id>] [-VoiceId <voice-id>] [-StyleId <style-id>] [-Wait]",
        "video-create -Client <client> -BodyJson <json> [-Wait]",
        "video-get -Client <client> -VideoId <video-id>",
        "video-list -Client <client> [-Limit 10]",
        "video-download -Client <client> -VideoId <video-id> [-OutputPath <path>] [-Force]",
        "styles-list -Client <client>",
        "avatars-list -Client <client> [-Ownership private] [-Limit 20]",
        "avatar-looks-list -Client <client> [-GroupId <group-id>] [-Limit 20]",
        "voices-list -Client <client> [-VoiceType private] [-Language English] [-Gender female] [-Limit 20]",
        "raw -Client <client> -Method GET -Path /v3/users/me [-BodyJson <json>]"
      )
      client_files = @{
        config = "heygen.client.json"
        env = ".env"
        encrypted_key_dir = $ClientCredentialDir
      }
      docs = "https://developers.heygen.com/"
    }
  }
}

switch ($Command) {
  "help" {
    Write-Json (Get-HelpPayload)
  }

  "client-show" {
    $ctx = Resolve-ClientContext
    Write-Json @{
      data = @{
        client = $ctx.client
        client_slug = $ctx.slug
        config_path = $ctx.config_path
        env_path = $ctx.env_path
        project_env_has_api_key = $ctx.project_env.ContainsKey("HEYGEN_API_KEY")
        project_env_matches_client = (Test-ProjectEnvMatchesClient $ctx)
        encrypted_credential_path = $ctx.credential_path
        encrypted_credential_exists = (Test-Path -LiteralPath $ctx.credential_path -PathType Leaf)
        defaults = @{
          avatar_id = (Resolve-ClientSetting $AvatarId "HEYGEN_AVATAR_ID" "avatar_id")
          voice_id = (Resolve-ClientSetting $VoiceId "HEYGEN_VOICE_ID" "voice_id")
          style_id = (Resolve-ClientSetting $StyleId "HEYGEN_STYLE_ID" "style_id")
        }
      }
    }
  }

  "save-key" {
    if ([string]::IsNullOrWhiteSpace($Key)) {
      $Key = $env:HEYGEN_API_KEY
    }
    Save-ApiKey $Key
  }

  "me" {
    Write-Json (Invoke-HeyGenApi "GET" "/v3/users/me")
  }

  "price-audio" {
    $info = Get-WavInfo $FilePath
    $quote = New-PriceQuote ([double]$info.duration_seconds) "audio" "WAV duration from local file metadata"
    $quote["data"]["audio"] = $info
    Write-Json $quote
  }

  "price-text" {
    if ($ExpectedSeconds -gt 0) {
      Write-Json (New-PriceQuote $ExpectedSeconds "text" "User-provided expected duration")
    }
    else {
      $estimate = Get-TextDurationEstimate $Text
      $quote = New-PriceQuote ([double]$estimate.duration_seconds) "text" "Word count divided by WordsPerMinute"
      $quote["data"]["text"] = @{
        word_count = $estimate.word_count
        words_per_minute = $WordsPerMinute
      }
      Write-Json $quote
    }
  }

  "price-duration" {
    Write-Json (New-PriceQuote $ExpectedSeconds "duration" "User-provided expected duration")
  }

  "video-agent-create" {
    $body = if (-not [string]::IsNullOrWhiteSpace($BodyJson)) {
      ConvertFrom-BodyJson $BodyJson
    }
    else {
      Require-Value $Prompt "Prompt"
      $effectiveAvatarId = Resolve-ClientSetting $AvatarId "HEYGEN_AVATAR_ID" "avatar_id"
      $effectiveVoiceId = Resolve-ClientSetting $VoiceId "HEYGEN_VOICE_ID" "voice_id"
      $effectiveStyleId = Resolve-ClientSetting $StyleId "HEYGEN_STYLE_ID" "style_id"
      $payload = [ordered]@{
        prompt = $Prompt
        mode = $Mode
      }
      if (-not [string]::IsNullOrWhiteSpace($effectiveAvatarId)) { $payload["avatar_id"] = $effectiveAvatarId }
      if (-not [string]::IsNullOrWhiteSpace($effectiveVoiceId)) { $payload["voice_id"] = $effectiveVoiceId }
      if (-not [string]::IsNullOrWhiteSpace($effectiveStyleId)) { $payload["style_id"] = $effectiveStyleId }
      if (-not [string]::IsNullOrWhiteSpace($Orientation)) { $payload["orientation"] = $Orientation }
      $payload
    }

    $created = Invoke-HeyGenApi "POST" "/v3/video-agents" $body
    if ($Wait) {
      $createdVideoId = $created.data.video_id
      if ([string]::IsNullOrWhiteSpace($createdVideoId)) {
        Write-Json $created
        Fail "no_video_id" "The Video Agent session did not return a video_id to poll." "Use video-agent-get with the returned session_id." 4
      }
      Write-Json (Wait-ForVideo $createdVideoId)
    }
    else {
      Write-Json $created
    }
  }

  "asset-create" {
    Write-Json (Invoke-HeyGenMultipartUpload "/v3/assets" $FilePath)
  }

  "avatar-audio-create" {
    $effectiveAvatarId = Resolve-ClientSetting $AvatarId "HEYGEN_AVATAR_ID" "avatar_id"
    Require-Value $effectiveAvatarId "AvatarId"
    Require-Value $FilePath "FilePath"
    $asset = Invoke-HeyGenMultipartUpload "/v3/assets" $FilePath
    $body = [ordered]@{
      type = "avatar"
      avatar_id = $effectiveAvatarId
      audio_asset_id = $asset.data.asset_id
      resolution = $Resolution
      aspect_ratio = $AspectRatio
      output_format = "mp4"
      engine = @{ type = $Engine }
    }
    if (-not [string]::IsNullOrWhiteSpace($Title)) { $body["title"] = $Title }
    $created = Invoke-HeyGenApi "POST" "/v3/videos" $body
    $final = $created
    if ($Wait) {
      $final = Wait-ForVideo $created.data.video_id
    }
    if (-not [string]::IsNullOrWhiteSpace($OutputPath)) {
      if (-not $Wait) {
        $final = Wait-ForVideo $created.data.video_id
      }
      $download = Save-HeyGenVideo $final.data.id $OutputPath
      Write-Json @{
        data = @{
          asset = $asset.data
          video = $final.data
          download = $download
        }
      }
    }
    else {
      Write-Json @{
        data = @{
          asset = $asset.data
          video = $final.data
        }
      }
    }
  }

  "avatar-text-create" {
    $effectiveAvatarId = Resolve-ClientSetting $AvatarId "HEYGEN_AVATAR_ID" "avatar_id"
    $effectiveVoiceId = Resolve-ClientSetting $VoiceId "HEYGEN_VOICE_ID" "voice_id"
    Require-Value $effectiveAvatarId "AvatarId"
    Require-Value $Text "Text"
    $body = [ordered]@{
      type = "avatar"
      avatar_id = $effectiveAvatarId
      script = $Text
      resolution = $Resolution
      aspect_ratio = $AspectRatio
      output_format = "mp4"
      engine = @{ type = $Engine }
    }
    if (-not [string]::IsNullOrWhiteSpace($effectiveVoiceId)) { $body["voice_id"] = $effectiveVoiceId }
    if (-not [string]::IsNullOrWhiteSpace($Title)) { $body["title"] = $Title }
    $created = Invoke-HeyGenApi "POST" "/v3/videos" $body
    $final = $created
    if ($Wait) {
      $final = Wait-ForVideo $created.data.video_id
    }
    if (-not [string]::IsNullOrWhiteSpace($OutputPath)) {
      if (-not $Wait) {
        $final = Wait-ForVideo $created.data.video_id
      }
      $download = Save-HeyGenVideo $final.data.id $OutputPath
      Write-Json @{
        data = @{
          video = $final.data
          download = $download
        }
      }
    }
    else {
      Write-Json $final
    }
  }

  "video-agent-get" {
    Require-Value $SessionId "SessionId"
    Write-Json (Invoke-HeyGenApi "GET" "/v3/video-agents/$SessionId")
  }

  "video-agent-send" {
    Require-Value $SessionId "SessionId"
    Require-Value $Prompt "Prompt"
    $effectiveAvatarId = Resolve-ClientSetting $AvatarId "HEYGEN_AVATAR_ID" "avatar_id"
    $effectiveVoiceId = Resolve-ClientSetting $VoiceId "HEYGEN_VOICE_ID" "voice_id"
    $body = [ordered]@{ message = $Prompt }
    if (-not [string]::IsNullOrWhiteSpace($effectiveAvatarId)) { $body["avatar_id"] = $effectiveAvatarId }
    if (-not [string]::IsNullOrWhiteSpace($effectiveVoiceId)) { $body["voice_id"] = $effectiveVoiceId }
    Write-Json (Invoke-HeyGenApi "POST" "/v3/video-agents/$SessionId" $body)
  }

  "video-agent-resources-get" {
    Require-Value $SessionId "SessionId"
    Require-Value $ResourceId "ResourceId"
    Write-Json (Invoke-HeyGenApi "GET" "/v3/video-agents/$SessionId/resources/$ResourceId")
  }

  "video-agent-videos-list" {
    Require-Value $SessionId "SessionId"
    Write-Json (Invoke-HeyGenApi "GET" "/v3/video-agents/$SessionId/videos")
  }

  "video-create" {
    $body = ConvertFrom-BodyJson $BodyJson
    $created = Invoke-HeyGenApi "POST" "/v3/videos" $body
    if ($Wait) {
      Write-Json (Wait-ForVideo $created.data.video_id)
    }
    else {
      Write-Json $created
    }
  }

  "video-get" {
    Require-Value $VideoId "VideoId"
    Write-Json (Invoke-HeyGenApi "GET" "/v3/videos/$VideoId")
  }

  "video-list" {
    Write-Json (Invoke-HeyGenApi "GET" "/v3/videos" $null @{ limit = $Limit; token = $Token })
  }

  "video-download" {
    Write-Json @{
      data = (Save-HeyGenVideo $VideoId $OutputPath)
    }
  }

  "styles-list" {
    Write-Json (Invoke-HeyGenApi "GET" "/v3/video-agents/styles" $null @{ limit = $Limit; token = $Token })
  }

  "avatars-list" {
    Write-Json (Invoke-HeyGenApi "GET" "/v3/avatars" $null @{ limit = $Limit; token = $Token; ownership = $Ownership })
  }

  "avatar-looks-list" {
    Write-Json (Invoke-HeyGenApi "GET" "/v3/avatars/looks" $null @{ limit = $Limit; token = $Token; group_id = $GroupId })
  }

  "voices-list" {
    Write-Json (Invoke-HeyGenApi "GET" "/v3/voices" $null @{ limit = $Limit; token = $Token; type = $VoiceType; language = $Language; gender = $Gender })
  }

  "raw" {
    Require-Value $Path "Path"
    $body = $null
    if (-not [string]::IsNullOrWhiteSpace($BodyJson)) {
      $body = ConvertFrom-BodyJson $BodyJson
    }
    Write-Json (Invoke-HeyGenApi $Method $Path $body)
  }

  default {
    Write-Json (Get-HelpPayload)
    Fail "unknown_command" "Unknown command: $Command" "Use help for available commands." 2
  }
}
