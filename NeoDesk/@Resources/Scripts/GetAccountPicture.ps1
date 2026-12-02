# RunCommand expects a single UTF-8 path, or no output for the built-in icon.
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
$sid = [System.Security.Principal.WindowsIdentity]::GetCurrent().User.Value
$machine = [Microsoft.Win32.RegistryKey]::OpenBaseKey('LocalMachine', 'Registry64')
$key = $null
try {
    $key = $machine.OpenSubKey("SOFTWARE\Microsoft\Windows\CurrentVersion\AccountPicture\Users\$sid")
    if ($key) {
        # Prefer the registered size nearest 96 pixels for the 52-pixel meter.
        $sizes = $key.GetValueNames() | Where-Object { $_ -match '^Image\d+$' } |
            Sort-Object { [Math]::Abs([int]$_.Substring(5) - 96) }
        foreach ($size in $sizes) {
            $path = $key.GetValue($size)
            if ([IO.File]::Exists($path)) {
                [Console]::Write($path)
                return
            }
        }
    }
}
catch [System.Security.SecurityException], [System.UnauthorizedAccessException] {
    # A restricted account can still have a readable picture on disk.
}
finally {
    if ($key) { $key.Dispose() }
    $machine.Dispose()
}

$folders = @(
    "$env:PUBLIC\AccountPictures\$sid"
    "$env:APPDATA\Microsoft\Windows\AccountPictures"
)
foreach ($folder in $folders) {
    $picture = Get-ChildItem -LiteralPath $folder -File -Force -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '(?:^|[.-])Image\d+\.(?:jpe?g|png)$' } |
        Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1
    if ($picture) {
        [Console]::Write($picture.FullName)
        return
    }
}
