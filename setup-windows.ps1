param([string]$Archive)
$ErrorActionPreference = 'Stop'
$tempDir = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($tempDir)
try {
    if (!$Archive) {
        $Archive = Join-Path $tempDir 'Windows.zip'
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072
        (New-Object Net.WebClient).DownloadFile('https://github.com/SSWWAAme/mona-naiwa-cursor/releases/download/v1.1.0/Mona-Naiwa-Cursor-Windows.zip', $Archive)
    }
    $stream = [IO.File]::OpenRead((Get-Item -LiteralPath $Archive).FullName)
    try { $hash = [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($stream)).Replace('-','').ToLowerInvariant() } finally { $stream.Dispose() }
    if ($hash -ne '291f51d84dfb66bf8812acb5644d21542a84ea4c3bcfdd6a2860334d7ed060df') { throw '下载不完整，SHA-256 校验失败' }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($Archive, $tempDir)
    & (Join-Path $tempDir 'Windows（需要全部下载本文件夹）\install-windows.ps1')
} finally {
    if ($tempDir -and (Test-Path -LiteralPath $tempDir)) { Remove-Item -LiteralPath $tempDir -Recurse -Force }
}
