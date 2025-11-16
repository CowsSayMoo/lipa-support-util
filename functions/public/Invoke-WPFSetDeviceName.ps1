function Invoke-WPFSetDeviceName {
    Add-Type -AssemblyName Microsoft.VisualBasic
    $newName = [Microsoft.VisualBasic.Interaction]::InputBox("Enter the new device name", "Set Device Name", (Get-ComputerInfo).CsName)

    if ([string]::IsNullOrWhiteSpace($newName)) {
        [System.Windows.MessageBox]::Show("Device name cannot be empty. Skipping device rename.", "Set Device Name", "OK", "Warning")
        return
    }

    if ($newName -eq (Get-ComputerInfo).CsName) {
        [System.Windows.MessageBox]::Show("New device name is the same as the current name. No change needed.", "Set Device Name", "OK", "Information")
        return
    }

    try {
        Rename-Computer -NewName $newName -Force -Confirm:$false
        [System.Windows.MessageBox]::Show("Device name changed to $newName. A restart is required for the change to take effect.", "Set Device Name", "OK", "Information")
    }
    catch {
        [System.Windows.MessageBox]::Show("Failed to change device name: $($_.Exception.Message)", "Set Device Name", "OK", "Error")
    }
}
