function Invoke-WPFUIElements {
    param(
        [Parameter(Mandatory, Position = 0)]
        [PSCustomObject]$configVariable,

        [Parameter(Mandatory, Position = 1)]
        [string]$targetPanelName
    )

    $panel = $sync.Form.FindName($targetPanelName)
    if (!$panel) {
        Write-Error "Panel '$targetPanelName' not found."
        return
    }

    if ($targetPanelName -eq "installationsPanel") {
        $appsByCategory = $configVariable.PSObject.Properties | Group-Object { $_.Value.category }

        foreach ($categoryGroup in $appsByCategory) {
            $categoryName = $categoryGroup.Name
            $categoryHeader = New-Object System.Windows.Controls.TextBlock
            $categoryHeader.Text = $categoryName
            $categoryHeader.FontWeight = "Bold"
            $categoryHeader.Margin = "5,10,5,5"
            $panel.Children.Add($categoryHeader) | Out-Null

            $wrapPanel = New-Object System.Windows.Controls.WrapPanel
            $panel.Children.Add($wrapPanel) | Out-Null

            foreach ($appProperty in $categoryGroup.Group) {
                $appName = $appProperty.Name
                $appInfo = $appProperty.Value
                
                $checkBox = New-Object System.Windows.Controls.CheckBox
                $checkBox.Name = "WPFInstall$appName"
                $checkBox.Content = $appInfo.content
                $checkBox.ToolTip = $appInfo.description
                $checkBox.Margin = "5"
                $wrapPanel.Children.Add($checkBox) | Out-Null
                $sync["WPFInstall$appName"] = $checkBox
            }
        }
    } elseif ($targetPanelName -eq "ticketPanel") {
        $todoPanel = $sync.Form.FindName("todoItemsPanel")
        if (!$todoPanel) {
            Write-Error "Panel 'todoItemsPanel' not found within ticketPanel."
            return
        }

        # Add header for TODO items
        $todoHeader = New-Object System.Windows.Controls.TextBlock
        $todoHeader.Text = "TODO Items"
        $todoHeader.FontWeight = "Bold"
        $todoHeader.Margin = "5,10,5,5"
        $todoPanel.Children.Add($todoHeader) | Out-Null

        foreach ($entry in $configVariable.TodoItems.PSObject.Properties) {
            $itemName = $entry.Name
            $itemInfo = $entry.Value

            if ($itemInfo.Type -eq "CheckBox") {
                $checkBox = New-Object System.Windows.Controls.CheckBox
                $checkBox.Name = "WPF_Todo_$itemName"
                $checkBox.Content = $itemInfo.Content
                $checkBox.Margin = "5"
                $todoPanel.Children.Add($checkBox) | Out-Null
                $sync["WPF_Todo_$itemName"] = $checkBox
            }
        }
        
        # Handle Device Info Inputs
        $deviceInfoPanel = $sync.Form.FindName("deviceInfoPanel")
        if (!$deviceInfoPanel) {
            Write-Error "Panel 'deviceInfoPanel' not found within ticketPanel."
            return
        }
        $deviceInfoPanelHeader = New-Object System.Windows.Controls.TextBlock
        $deviceInfoPanelHeader.Text = "Device Information"
        $deviceInfoPanelHeader.FontWeight = "Bold"
        $deviceInfoPanelHeader.Margin = "5,10,5,5"
        $deviceInfoPanel.Children.Add($deviceInfoPanelHeader) | Out-Null

        $deviceNameConfig = $configVariable.DeviceNameInput
        if ($deviceNameConfig -and $deviceNameConfig.Type -eq "TextBox") {
            $textBlock = New-Object System.Windows.Controls.TextBlock
            $textBlock.Text = $deviceNameConfig.Content
            $textBlock.Margin = "5,5,5,0"
            $deviceInfoPanel.Children.Add($textBlock) | Out-Null

            $textBox = New-Object System.Windows.Controls.TextBox
            $textBox.Name = "WPF_DeviceName"
            $textBox.Text = (Get-ComputerInfo).CsName # Default to current computer name
            $textBox.Margin = "5,0,5,5"
            $textBox.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Stretch
            $deviceInfoPanel.Children.Add($textBox) | Out-Null
            $sync["WPF_DeviceName"] = $textBox
        }

        # Handle Serial Number Display
        $serialNumberPanel = $sync.Form.FindName("serialNumberPanel")
        if (!$serialNumberPanel) {
            Write-Error "Panel 'serialNumberPanel' not found within deviceInfoPanel."
            return
        }
        $serialNumberConfig = $configVariable.SerialNumberDisplay
        if ($serialNumberConfig -and $serialNumberConfig.Type -eq "TextBlock") {
            $textBlock = New-Object System.Windows.Controls.TextBlock
            $textBlock.Name = "WPF_SerialNumberDisplay"
            $textBlock.Text = $serialNumberConfig.Content + " " + (Get-CimInstance Win32_BIOS).SerialNumber
            $textBlock.Margin = "5,5,5,5"
            $serialNumberPanel.Children.Add($textBlock) | Out-Null
            $sync["WPF_SerialNumberDisplay"] = $textBlock
        }

        # Handle User Credentials Inputs
        $userCredentialsPanel = $sync.Form.FindName("userCredentialsPanel")
        if (!$userCredentialsPanel) {
            Write-Error "Panel 'userCredentialsPanel' not found within ticketPanel."
            return
        }
        $userCredentialsPanelHeader = New-Object System.Windows.Controls.TextBlock
        $userCredentialsPanelHeader.Text = "User Credentials"
        $userCredentialsPanelHeader.FontWeight = "Bold"
        $userCredentialsPanelHeader.Margin = "5,10,5,5"
        $userCredentialsPanel.Children.Add($userCredentialsPanelHeader) | Out-Null

        $clientAdminPasswordConfig = $configVariable.ClientAdminPasswordInput
        if ($clientAdminPasswordConfig -and $clientAdminPasswordConfig.Type -eq "TextBox") {
            $textBlock = New-Object System.Windows.Controls.TextBlock
            $textBlock.Text = $clientAdminPasswordConfig.Content
            $textBlock.Margin = "5,5,5,0"
            $userCredentialsPanel.Children.Add($textBlock) | Out-Null

            $textBox = New-Object System.Windows.Controls.TextBox
            $textBox.Name = "WPF_ClientAdminPassword"
            $textBox.Text = $clientAdminPasswordConfig.DefaultValue
            $textBox.Margin = "5,0,5,5"
            $textBox.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Stretch
            $userCredentialsPanel.Children.Add($textBox) | Out-Null
            $sync["WPF_ClientAdminPassword"] = $textBox
        }

        $localUserConfig = $configVariable.LocalUserInput
        if ($localUserConfig -and $localUserConfig.Type -eq "TextBox") {
            $textBlock = New-Object System.Windows.Controls.TextBlock
            $textBlock.Text = $localUserConfig.Content
            $textBlock.Margin = "5,5,5,0"
            $userCredentialsPanel.Children.Add($textBlock) | Out-Null

            $textBox = New-Object System.Windows.Controls.TextBox
            $textBox.Name = "WPF_LocalUser"
            $textBox.Text = $localUserConfig.DefaultValue
            $textBox.Margin = "5,0,5,5"
            $textBox.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Stretch
            $userCredentialsPanel.Children.Add($textBox) | Out-Null
            $sync["WPF_LocalUser"] = $textBox
        }

        $localUserPasswordConfig = $configVariable.LocalUserPasswordInput
        if ($localUserPasswordConfig -and $localUserPasswordConfig.Type -eq "TextBox") {
            $textBlock = New-Object System.Windows.Controls.TextBlock
            $textBlock.Text = $localUserPasswordConfig.Content
            $textBlock.Margin = "5,5,5,0"
            $userCredentialsPanel.Children.Add($textBlock) | Out-Null

            $textBox = New-Object System.Windows.Controls.TextBox
            $textBox.Name = "WPF_LocalUserPassword"
            $textBox.Text = $localUserPasswordConfig.DefaultValue
            $textBox.Margin = "5,0,5,5"
            $textBox.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Stretch
            $userCredentialsPanel.Children.Add($textBox) | Out-Null
            $sync["WPF_LocalUserPassword"] = $textBox
        }

        # Handle Login Status Checkboxes
        $loginStatusPanel = $sync.Form.FindName("loginStatusPanel")
        if (!$loginStatusPanel) {
            Write-Error "Panel 'loginStatusPanel' not found within ticketPanel."
            return
        }
        $loginStatusPanelHeader = New-Object System.Windows.Controls.TextBlock
        $loginStatusPanelHeader.Text = "Login Status"
        $loginStatusPanelHeader.FontWeight = "Bold"
        $loginStatusPanelHeader.Margin = "5,10,5,5"
        $loginStatusPanel.Children.Add($loginStatusPanelHeader) | Out-Null

        $ms365LoggedInConfig = $configVariable.MS365LoggedIn
        if ($ms365LoggedInConfig -and $ms365LoggedInConfig.Type -eq "CheckBox") {
            $checkBox = New-Object System.Windows.Controls.CheckBox
            $checkBox.Name = "WPF_MS365LoggedIn"
            $checkBox.Content = $ms365LoggedInConfig.Content
            $checkBox.IsChecked = $ms365LoggedInConfig.DefaultValue
            $checkBox.Margin = "5"
            $loginStatusPanel.Children.Add($checkBox) | Out-Null
            $sync["WPF_MS365LoggedIn"] = $checkBox
        }

        $outlookLoggedInConfig = $configVariable.OutlookLoggedIn
        if ($outlookLoggedInConfig -and $outlookLoggedInConfig.Type -eq "CheckBox") {
            $checkBox = New-Object System.Windows.Controls.CheckBox
            $checkBox.Name = "WPF_OutlookLoggedIn"
            $checkBox.Content = $outlookLoggedInConfig.Content
            $checkBox.IsChecked = $outlookLoggedInConfig.DefaultValue
            $checkBox.Margin = "5"
            $loginStatusPanel.Children.Add($checkBox) | Out-Null
            $sync["WPF_OutlookLoggedIn"] = $checkBox
        }

        $oneDriveLoggedInConfig = $configVariable.OneDriveLoggedIn
        if ($oneDriveLoggedInConfig -and $oneDriveLoggedInConfig.Type -eq "CheckBox") {
            $checkBox = New-Object System.Windows.Controls.CheckBox
            $checkBox.Name = "WPF_OneDriveLoggedIn"
            $checkBox.Content = $oneDriveLoggedInConfig.Content
            $checkBox.IsChecked = $oneDriveLoggedInConfig.DefaultValue
            $checkBox.Margin = "5"
            $loginStatusPanel.Children.Add($checkBox) | Out-Null
            $sync["WPF_OneDriveLoggedIn"] = $checkBox
        }

        $trendMicroInstalledConfig = $configVariable.TrendMicroInstalled
        if ($trendMicroInstalledConfig -and $trendMicroInstalledConfig.Type -eq "CheckBox") {
            $checkBox = New-Object System.Windows.Controls.CheckBox
            $checkBox.Name = "WPF_TrendMicroInstalled"
            $checkBox.Content = $trendMicroInstalledConfig.Content
            $checkBox.IsChecked = $trendMicroInstalledConfig.DefaultValue
            $checkBox.Margin = "5"
            $loginStatusPanel.Children.Add($checkBox) | Out-Null
            $sync["WPF_TrendMicroInstalled"] = $checkBox
        }

        # Handle Windows Version Input
        $windowsVersionPanel = $sync.Form.FindName("windowsVersionPanel")
        if (!$windowsVersionPanel) {
            Write-Error "Panel 'windowsVersionPanel' not found within ticketPanel."
            return
        }

        $windowsVersionConfig = $configVariable.WindowsVersionInput
        if ($windowsVersionConfig -and $windowsVersionConfig.Type -eq "TextBox") {
            $textBlock = New-Object System.Windows.Controls.TextBlock
            $textBlock.Text = $windowsVersionConfig.Content
            $textBlock.Margin = "5,10,5,5"
            $windowsVersionPanel.Children.Add($textBlock) | Out-Null

            $textBox = New-Object System.Windows.Controls.TextBox
            $textBox.Name = "WPF_WindowsVersion"
            $textBox.Text = $windowsVersionConfig.DefaultValue
            $textBox.Margin = "5"
            $textBox.Width = 100 # Adjust width as needed
            $textBox.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Left
            $windowsVersionPanel.Children.Add($textBox) | Out-Null
            $sync["WPF_WindowsVersion"] = $textBox
        }

        # Add buttons to the main ticketPanel, not todoItemsPanel, WindowsVersionInput, DeviceNameInput, ClientAdminPasswordInput, LocalUserInput, LocalUserPasswordInput, MS365LoggedIn, OutlookLoggedIn, OneDriveLoggedIn, TrendMicroInstalled
        foreach ($entry in $configVariable.PSObject.Properties) {
            $entryInfo = $entry.Value
            $entryName = $entry.Name

            # Only process buttons directly under the ticket config
            if ($entryName -ne "TodoItems" -and $entryName -ne "WindowsVersionInput" -and $entryName -ne "DeviceNameInput" -and $entryName -ne "ClientAdminPasswordInput" -and $entryName -ne "LocalUserInput" -and $entryName -ne "LocalUserPasswordInput" -and $entryName -ne "MS365LoggedIn" -and $entryName -ne "OutlookLoggedIn" -and $entryName -ne "OneDriveLoggedIn" -and $entryName -ne "TrendMicroInstalled" -and $entryInfo.Type -eq "Button") {
                $button = New-Object System.Windows.Controls.Button
                $button.Name = $entryName
                $button.Content = $entryInfo.Content
                $button.ToolTip = $entryInfo.Description
                $button.Margin = "5"
                $button.Padding = "10,5"
                $button.Add_Click({
                    Invoke-WPFButton $this.Name
                })
                $panel.Children.Add($button) | Out-Null
                $sync[$entryName] = $button
            }
        }
    } else {
        foreach ($entry in $configVariable.PSObject.Properties) {
            $entryInfo = $entry.Value
            $entryName = $entry.Name

            switch ($entryInfo.Type) {
                "Button" {
                    $button = New-Object System.Windows.Controls.Button
                    $button.Name = $entryName
                    $button.Content = $entryInfo.Content
                    $button.ToolTip = $entryInfo.Description
                    $button.Margin = "5"
                    $button.Padding = "10,5"
                    $button.Add_Click({
                        Invoke-WPFButton $this.Name
                    })
                    $panel.Children.Add($button) | Out-Null
                    $sync[$entryName] = $button
                }
                default { # Default to CheckBox for tweaks
                    $checkBox = New-Object System.Windows.Controls.CheckBox
                    $checkBox.Name = $entryName
                    $checkBox.Content = $entryInfo.Content
                    $checkBox.ToolTip = $entryInfo.Description
                    $checkBox.Margin = "5"
                    $panel.Children.Add($checkBox) | Out-Null
                    $sync[$entryName] = $checkBox
                }
            }
        }
    }
}

function Invoke-WPFButton {
    Param ([string]$Button)
    Write-Host "Invoke-WPFButton called with: $Button"

    switch ($Button) {
        "WPFLipaTweaks" {
            Invoke-WPFtweaksbutton
        }
        "WPFLipaSetDeviceName" {
            Invoke-WPFSetDeviceName
        }
        "WPFLipaSetClientAdminPassword" {
            Invoke-WPFSetClientAdminPassword
        }
        "WPFLipaAddLocalAdminUser" {
            Invoke-WPFAddLocalAdminUser
        }
        "WPFLipaMoveSplashtopFile" {
            Invoke-WPFMoveSplashtopFile
        }
        "WPFLipaInvokeWindowsUpdates" {
            Invoke-WPFInvokeWindowsUpdates
        }
        "WPFInstallSelected" {
            Invoke-WPFInstall
        }
        "CreateEmptyTicketButton" {
            Invoke-WPFCreateEmptyTicketFile
        }
        "GenerateTicketButton" {
            Invoke-WPFGenerateTicket
        }

    }
}

function Invoke-WPFInstall {
    # ... (existing function)
}



function Invoke-WPFtweaksbutton {
    # ... (existing function)
}

function Set-WinUtilRegistry {
    # ... (existing function)
}


# --- Main Execution ---

try {
    $inputXML = $inputXML -replace 'mc:Ignorable="d"', '' -replace 'x:Class="LipaWinUtil.MainWindow"', ''
    [xml]$XAML = $inputXML
    $reader = (New-Object System.Xml.XmlNodeReader $xaml)
    $sync.Form = [Windows.Markup.XamlReader]::Load($reader)
} catch {
    Write-Error "Failed to load XAML: $_"
    exit 1
}

$xaml.SelectNodes("//*[@Name]") | ForEach-Object {
    $sync[$_.Name] = $sync.Form.FindName($_.Name)
}

# Load UI elements
Invoke-WPFUIElements -configVariable $sync.configs.appnavigation -targetPanelName "lipaActionsPanel"
Invoke-WPFUIElements -configVariable $sync.configs.tweaks -targetPanelName "lipaTweaksPanel"
Invoke-WPFUIElements -configVariable $sync.configs.applications -targetPanelName "installationsPanel"
Invoke-WPFUIElements -configVariable $sync.configs.ticket -targetPanelName "ticketPanel"


# Add Install button to the Install tab
$installButton = New-Object System.Windows.Controls.Button
$installButton.Name = "WPFInstallSelected"
$installButton.Content = "Install Selected"
$installButton.Margin = "5"
$installButton.Padding = "10,5"
$installButton.Add_Click({
    Invoke-WPFButton $this.Name
})
$sync.Form.FindName("installationsPanel").Children.Add($installButton) | Out-Null
$sync["WPFInstallSelected"] = $installButton


$sync.Form.ShowDialog() | Out-Null