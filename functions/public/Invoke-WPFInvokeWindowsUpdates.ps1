function Invoke-WPFInvokeWindowsUpdates {
    [System.Windows.MessageBox]::Show("Starting Windows Update installation. This may take a long time.", "Windows Update", "OK", "Information")
    try {
        # Attempt to install the module, assuming a modern PowerShellGet version
        if (-not (Get-Module -ListAvailable -Name PSWindowsUpdate)) {
            try {
                Install-Module -Name PSWindowsUpdate -Force -AcceptLicense -Confirm:$false -Scope CurrentUser
            }
            catch [System.Management.Automation.ParameterBindingException] {
                if ($_.Exception.Message -like "*parameter name 'AcceptLicense'*") {
                    Write-Warning "The -AcceptLicense parameter is not available. Trying to install without it. You may be prompted to accept the license in the console."
                    # This will likely prompt the user in the console window.
                    Install-Module -Name PSWindowsUpdate -Force -Confirm:$false -Scope CurrentUser
                }
                else {
                    throw # Re-throw other parameter binding errors
                }
            }
        }

        Import-Module PSWindowsUpdate -Force

        Get-WindowsUpdate -Install -AcceptAll -AutoReboot -Verbose
        [System.Windows.MessageBox]::Show("Windows Update installation process completed.", "Windows Update", "OK", "Information")
    }
    catch {
        [System.Windows.MessageBox]::Show("Failed to install Windows Updates: $($_.Exception.Message)", "Windows Update", "OK", "Error")
    }
}
