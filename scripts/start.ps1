<#
.NOTES
    Author         : Cow
    GitHub         : https://github.com/CowsSayMoo
    Version        : #{replaceme}
#>

param (
    [switch]$Debug
)

if ($Debug) {
    $DebugPreference = "Continue"
}

Add-Type -AssemblyName PresentationFramework

$sync = [Hashtable]::Synchronized(@{})
$sync.PSScriptRoot = $PSScriptRoot
$sync.version = "#{replaceme}"
$sync.configs = @{}
$sync.ProcessRunning = $false

if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Output "This utility needs to be run as Administrator. Attempting to relaunch."
    $argList = @()
    if ($Debug) { $argList += "-Debug" }
    
    Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$($PSCommandPath)`" $($argList -join ' ')" -Verb RunAs
    break
}
