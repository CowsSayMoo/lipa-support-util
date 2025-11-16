function Invoke-WPFAddLocalAdminUser {
    # TODO: Use a secure method for password input.
    Add-Type -AssemblyName Microsoft.VisualBasic

    $username = [Microsoft.VisualBasic.Interaction]::InputBox("Enter the username for the new local admin", "Add Local Admin")
    if ([string]::IsNullOrWhiteSpace($username)) {
        [System.Windows.MessageBox]::Show("Username cannot be empty. Skipping user creation.", "Add Local Admin", "OK", "Warning")
        return
    }

    try {
        if (Get-LocalUser -Name $username -ErrorAction SilentlyContinue) {
            [System.Windows.MessageBox]::Show("User $username already exists. Skipping user creation.", "Add Local Admin", "OK", "Warning")
            return
        }
    }
    catch {}

    $password = [Microsoft.VisualBasic.Interaction]::InputBox("Enter the password for $username", "Add Local Admin")
    if ([string]::IsNullOrWhiteSpace($password)) {
        [System.Windows.MessageBox]::Show("Password cannot be empty. Skipping user creation.", "Add Local Admin", "OK", "Warning")
        return
    }

    $securePassword = ConvertTo-SecureString -String $password -AsPlainText -Force
    try {
        New-LocalUser -Name $username -Password $securePassword -FullName $username -Description "Local administrator account"
        Add-LocalGroupMember -Group "Administrators" -Member $username
        [System.Windows.MessageBox]::Show("User $username created and added to the Administrators group.", "Add Local Admin", "OK", "Information")
    }
    catch {
        [System.Windows.MessageBox]::Show("Failed to create user ${username}: $($_.Exception.Message)", "Add Local Admin", "OK", "Error")
    }
}
