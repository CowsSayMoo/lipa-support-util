function Invoke-WPFSetClientAdminPassword {
    # TODO: Use a secure method for password input, like a custom WPF dialog.
    Add-Type -AssemblyName Microsoft.VisualBasic

    $username = "clientadmin"
    try {
        $user = Get-LocalUser -Name $username -ErrorAction Stop
    }
    catch {
        [System.Windows.MessageBox]::Show("User $username not found. Skipping password change.", "Set Password", "OK", "Warning")
        return
    }

    $password = [Microsoft.VisualBasic.Interaction]::InputBox("Enter the new password for $username", "Set Password")
    if ([string]::IsNullOrWhiteSpace($password)) {
        [System.Windows.MessageBox]::Show("Password cannot be empty.", "Set Password", "OK", "Warning")
        return
    }

    $securePassword = ConvertTo-SecureString -String $password -AsPlainText -Force
    try {
        $user | Set-LocalUser -Password $securePassword
        [System.Windows.MessageBox]::Show("Password for $username has been changed successfully.", "Set Password", "OK", "Information")
    }
    catch {
        [System.Windows.MessageBox]::Show("Failed to change password for ${username}: $($_.Exception.Message)", "Set Password", "OK", "Error")
    }
}
