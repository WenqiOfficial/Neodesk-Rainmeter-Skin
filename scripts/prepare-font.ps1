[CmdletBinding()]
param(
    [string]$FontsPath = (Join-Path (Split-Path -Parent $PSScriptRoot) 'NeoDesk/@Resources/Fonts')
)

$ErrorActionPreference = 'Stop'
$fontName = 'OPPO Sans 4.0.ttf'
$fontHash = '6C7D5864C661516E1F400D9F21E4297F2E2A0719909691E29607CC4EF484A9F4'
$noticeHash = 'B013F80FA2FA6F6DB4A31B793676F787AF78263B568088A2D896E9D9B3E5FDE7'
$font = Join-Path $FontsPath $fontName
$notice = Join-Path $FontsPath 'LICENSE-OPPO-Sans-4.0'

if (!(Test-Path -LiteralPath $notice -PathType Leaf) -or (Get-FileHash -LiteralPath $notice).Hash -ne $noticeHash) {
    throw 'OPPO Sans 4.0 requires the original license notice.'
}

if (Test-Path -LiteralPath $font -PathType Leaf) {
    if ((Get-FileHash -LiteralPath $font).Hash -ne $fontHash) {
        throw 'The local OPPO Sans 4.0 font does not match the official file.'
    }
    return
}

Add-Type -AssemblyName System.Net.Http, System.IO.Compression, System.IO.Compression.FileSystem
$client = [Net.Http.HttpClient]::new()
$client.Timeout = [TimeSpan]::FromSeconds(50)
$client.DefaultRequestHeaders.UserAgent.ParseAdd('Mozilla/5.0')
$client.DefaultRequestHeaders.Referrer = [Uri]'https://www.coloros.com/article/A00000074/'

try {
    $archiveBytes = $client.GetByteArrayAsync('https://coloros-website-cn.allawnfs.com/font/OPPO_Sans_4.0.zip').GetAwaiter().GetResult()
} finally {
    $client.Dispose()
}

$temporaryFont = Join-Path $FontsPath ([IO.Path]::GetRandomFileName() + '.tmp')
$inputStream = [IO.MemoryStream]::new($archiveBytes)
try {
    $zip = [IO.Compression.ZipArchive]::new($inputStream)
    try {
        $entry = $zip.GetEntry("OPPO_Sans_4.0/$fontName")
        if (!$entry) {
            throw 'The official OPPO archive did not contain the expected font.'
        }
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $temporaryFont)
    } finally {
        $zip.Dispose()
    }

    if ((Get-FileHash -LiteralPath $temporaryFont).Hash -ne $fontHash) {
        throw 'The downloaded OPPO Sans 4.0 font failed SHA-256 verification.'
    }
    Move-Item -LiteralPath $temporaryFont -Destination $font
} finally {
    $inputStream.Dispose()
    if (Test-Path -LiteralPath $temporaryFont -PathType Leaf) {
        Remove-Item -LiteralPath $temporaryFont
    }
}
