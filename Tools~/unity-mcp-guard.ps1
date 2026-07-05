<#
Singleton launcher for Unity MCP on Windows.

The Unity relay client runs as "relay_win.exe --mcp". The editor relay can become
unstable when multiple MCP client sessions start their own relay clients at the
same time. This guard keeps one active relay client per Windows user session:
the first MCP session wins, orphaned relay clients are cleaned up, and later
sessions fail clearly instead of disrupting the working connection.
#>
$ErrorActionPreference = 'Stop'

$relay = Join-Path $env:USERPROFILE '.unity\relay\relay_win.exe'

if (-not (Test-Path -LiteralPath $relay)) {
    [Console]::Error.WriteLine("unity-mcp guard: relay binary not found at $relay")
    exit 1
}

function Get-McpRelayProcesses {
    @(Get-CimInstance Win32_Process -Filter "Name='relay_win.exe'" |
        Where-Object { $_.CommandLine -match '--mcp(\s|$)' })
}

$deadline = (Get-Date).AddSeconds(10)

while ($true) {
    $live = @()

    foreach ($p in Get-McpRelayProcesses) {
        $parentAlive = $false

        try {
            Get-Process -Id $p.ParentProcessId -ErrorAction Stop | Out-Null
            $parentAlive = $true
        } catch {}

        if ($parentAlive) {
            $live += $p
        } else {
            try {
                Stop-Process -Id $p.ProcessId -Force -Confirm:$false -ErrorAction Stop
            } catch {}
        }
    }

    if ($live.Count -eq 0) {
        break
    }

    if ((Get-Date) -gt $deadline) {
        $pids = ($live | ForEach-Object { $_.ProcessId }) -join ', '
        [Console]::Error.WriteLine("unity-mcp guard: another MCP session already holds the Unity MCP relay (relay_win.exe PID $pids). Unity currently allows one stable MCP relay session at a time. Use that session, or close it and reconnect here.")
        exit 1
    }

    Start-Sleep -Milliseconds 500
}

& $relay --mcp
exit $LASTEXITCODE
