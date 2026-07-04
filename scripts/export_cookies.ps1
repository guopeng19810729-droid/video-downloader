# B站 Cookie 提取脚本 (PowerShell) - 备用方案
# 推荐使用 Chrome 扩展 "Get cookies.txt LOCALLY" 导出，更简单可靠
# 此脚本在 Chrome 关闭时可以工作，但不如扩展方案稳定

param(
    [string]$OutputFile = "$PSScriptRoot\..\cookies.txt"
)

Add-Type -AssemblyName System.Security

$ChromePath = "$env:LOCALAPPDATA\Google\Chrome\User Data"
$LocalState = "$ChromePath\Local State"
$CookiesDb = "$ChromePath\Default\Network\Cookies"

# 检查文件是否存在
if (!(Test-Path $CookiesDb)) {
    $profiles = Get-ChildItem $ChromePath -Directory | Where-Object { Test-Path "$($_.FullName)\Network\Cookies" }
    if ($profiles.Count -gt 0) {
        $CookiesDb = "$($profiles[0].FullName)\Network\Cookies"
    } else {
        Write-Host "找不到 Chrome Cookie 文件" -ForegroundColor Red
        exit 1
    }
}

Write-Host "注意：Chrome 必须完全关闭才能成功提取" -ForegroundColor Yellow

# 获取 AES 密钥
$localStateJson = Get-Content $LocalState -Raw | ConvertFrom-Json
$encryptedKeyB64 = $localStateJson.os_crypt.encrypted_key
$encryptedKey = [Convert]::FromBase64String($encryptedKeyB64)
$encryptedKey = $encryptedKey[5..($encryptedKey.Length-1)]

try {
    $decryptedKey = [System.Security.Cryptography.ProtectedData]::Unprotect(
        $encryptedKey, $null, [System.Security.Cryptography.DataProtectionScope]::CurrentUser
    )
} catch {
    Write-Host "密钥解密失败: $_" -ForegroundColor Red
    exit 1
}

# 复制 Cookie 数据库（避免锁定）
$tempDb = [System.IO.Path]::GetTempFileName()
Copy-Item $CookiesDb $tempDb -Force

# 读取 SQLite 数据库
Add-Type -AssemblyName System.Data
$conn = New-Object System.Data.SQLite.SQLiteConnection("Data Source=$tempDb;Version=3;")
$conn.Open()

$cmd = $conn.CreateCommand()
$cmd.CommandText = "SELECT host_key, name, encrypted_value, path, expires_utc, is_secure, is_httponly FROM cookies WHERE host_key LIKE '%bilibili.com%'"
$reader = $cmd.ExecuteReader()

$cookies = @()
$count = 0

while ($reader.Read()) {
    $host = $reader["host_key"]
    $name = $reader["name"]
    $encValue = [byte[]]$reader["encrypted_value"]
    $path = $reader["path"]
    $expires = $reader["expires_utc"]
    $secure = $reader["is_secure"]
    $httponly = $reader["is_httponly"]
    
    $value = ""
    
    if ($encValue.Length -gt 0) {
        if ($encValue[0] -eq 0x76 -and ($encValue[1] -eq 0x31 -or $encValue[1] -eq 0x30)) {
            $nonce = $encValue[3..14]
            $ciphertext = $encValue[15..($encValue.Length-1)]
            
            $aes = [System.Security.Cryptography.AesGcm]::new($decryptedKey)
            $plaintext = New-Object byte[] ($ciphertext.Length - 16)
            $tag = $ciphertext[($ciphertext.Length-16)..($ciphertext.Length-1)]
            $ciphertextOnly = $ciphertext[0..($ciphertext.Length-17)]
            
            try {
                $aes.Decrypt($nonce, $ciphertextOnly, $tag, $plaintext)
                $value = [System.Text.Encoding]::UTF8.GetString($plaintext)
            } catch {}
        } else {
            try {
                $decBytes = [System.Security.Cryptography.ProtectedData]::Unprotect(
                    $encValue, $null, [System.Security.Cryptography.DataProtectionScope]::CurrentUser
                )
                $value = [System.Text.Encoding]::UTF8.GetString($decBytes)
            } catch {}
        }
    }
    
    if ($value) {
        $domainFlag = if ($host.StartsWith('.')) { "TRUE" } else { "FALSE" }
        $secureStr = if ($secure) { "TRUE" } else { "FALSE" }
        $expiresUnix = if ($expires -and $expires -gt 0) { [string]([math]::Floor($expires / 1000000 - 11644473600)) } else { "0" }
        
        $cookies += "$host`t$domainFlag`t$path`t$secureStr`t$expiresUnix`t$name`t$value"
        $count++
    }
}

$reader.Close()
$conn.Close()
Remove-Item $tempDb -Force

$output = @("# Netscape HTTP Cookie File", "# https://curl.haxx.se/rfc/cookie_spec.html", "")
$output += $cookies

[System.IO.File]::WriteAllLines($OutputFile, $output, [System.Text.Encoding]::UTF8)

Write-Host "成功提取 $count 个 B站 Cookie" -ForegroundColor Green
Write-Host "保存到: $OutputFile" -ForegroundColor Cyan
