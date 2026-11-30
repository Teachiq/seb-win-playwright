# Helpers to run the Playwright build of SEB on a CI runner. Expects $env:SEB (build output) and $env:CONFIG (.seb file).

$ErrorActionPreference = "Stop"

function Start-Seb {
	Start-Process -FilePath "$env:SEB\SafeExamBrowser.exe" -ArgumentList "`"$env:CONFIG`""
}

function Stop-Seb {
	Get-Process SafeExamBrowser, SafeExamBrowser.Client, CefSharp.BrowserSubprocess -ErrorAction SilentlyContinue | Stop-Process -Force
}

function Wait-BrowserProcess {
	$deadline = (Get-Date).AddSeconds(120)
	while (-not (Get-Process CefSharp.BrowserSubprocess -ErrorAction SilentlyContinue)) {
		if ((Get-Date) -gt $deadline) { throw "The SEB browser did not start within 120 seconds." }
		Start-Sleep -Seconds 2
	}
}

function Test-Port([int] $Port) {
	$client = New-Object Net.Sockets.TcpClient
	try { $client.Connect("127.0.0.1", $Port); return $true } catch { return $false } finally { $client.Dispose() }
}

function Wait-Cdp([int] $Port) {
	$deadline = (Get-Date).AddSeconds(120)
	while ($true) {
		try { return Invoke-RestMethod "http://127.0.0.1:$Port/json/version" } catch { }
		if ((Get-Date) -gt $deadline) { throw "CDP did not answer on port $Port within 120 seconds." }
		Start-Sleep -Seconds 2
	}
}

function Save-Screenshot([string] $Path) {
	Add-Type -AssemblyName System.Windows.Forms, System.Drawing
	$bounds = [Windows.Forms.SystemInformation]::VirtualScreen
	$bitmap = New-Object Drawing.Bitmap $bounds.Width, $bounds.Height
	$graphics = [Drawing.Graphics]::FromImage($bitmap)
	$graphics.CopyFromScreen($bounds.Location, [Drawing.Point]::Empty, $bounds.Size)
	New-Item -ItemType Directory -Force (Split-Path $Path) | Out-Null
	$bitmap.Save($Path)
	$graphics.Dispose()
	$bitmap.Dispose()
}
