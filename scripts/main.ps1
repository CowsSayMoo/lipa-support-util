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

    }
}

function Invoke-WPFInstall {
    # ... (existing function)
}

function Invoke-WPFGenerateTicket {
    # ... (will be created in the next step)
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