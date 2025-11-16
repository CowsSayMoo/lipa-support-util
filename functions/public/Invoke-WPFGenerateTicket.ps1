function Invoke-WPFGenerateTicket {
    $deviceName = $sync["WPF_DeviceName"].Text
    $clientAdminPassword = $sync["WPF_ClientAdminPassword"].Text
    $localUser = $sync["WPF_LocalUser"].Text
    $localUserPassword = $sync["WPF_LocalUserPassword"].Text

    $ms365LoggedIn = if ($sync["WPF_MS365LoggedIn"].IsChecked) { "TRUE" } else { "FALSE" }
    $outlookLoggedIn = if ($sync["WPF_OutlookLoggedIn"].IsChecked) { "TRUE" } else { "FALSE" }
    $oneDriveLoggedIn = if ($sync["WPF_OneDriveLoggedIn"].IsChecked) { "TRUE" } else { "FALSE" }
    $trendMicroInstalled = if ($sync["WPF_TrendMicroInstalled"].IsChecked) { "TRUE" } else { "FALSE" }

    $serialNumber = ($sync["WPF_SerialNumberDisplay"].Text -split ': ')[1]

    $installedPackages = @"
- Firefox
- Google Chrome
- Rustdesk
- Adobe Acrobat Reader
- Foxit PDF Reader
- Belgian EID middleware
- Belgian EID viewer
- OpenVPN Connect
- VLC Media player
- HP programmable key
- MS Office 365 Apps
- HP Support Assistant
- HP Image Assistant
- Splashtop
"@

    $windowsVersion = $sync["WPF_WindowsVersion"].Text

    # Dynamically build the TODO list based on checkbox states
    $dynamicTodoList = New-Object System.Text.StringBuilder
    $dynamicTodoList.AppendLine("TODO:")
    foreach ($entry in $sync.configs.ticket.TodoItems.PSObject.Properties) {
        $itemName = $entry.Name
        $itemContent = $entry.Value.Content
        $checkBoxName = "WPF_Todo_$itemName"
        
        if ($sync.ContainsKey($checkBoxName) -and $sync[$checkBoxName].IsChecked) {
            $dynamicTodoList.AppendLine("- [x] $itemContent")
        } else {
            $dynamicTodoList.AppendLine("- [ ] $itemContent")
        }
    }
    $todoListString = $dynamicTodoList.ToString().TrimEnd()

    # Format the output
    $output = @"
Clean install

Apparaatnaam: ${deviceName}
Serienummer van het apparaat: ${serialNumber}
Correcte Windows versie geïnstalleerd: ${windowsVersion}
Alle updates en drivers geïnstalleerd  

Hardware getest:
 - Camera
 - Microfoon
 - Wifi-module
 - Voeding (Kabel) 

Lijst van geïnstalleerde pakketten:
${installedPackages}

Lokale gebruiker clientadmin beveiligd 
Lokale gebruiker ${localUser} met installatierechten
Ingelogd op domein met gebruiker: DOMEINGEBRUIKER

Aangemeld bij MS365: ${ms365LoggedIn}
Aangemeld bij Outlook: ${outlookLoggedIn}
Aangemeld bij OneDrive: ${oneDriveLoggedIn}
Trend Micro geïnstalleerd en geactiveerd: ${trendMicroInstalled}

internal
Lokale gebruiker clientadmin -> ${clientAdminPassword}
Lokale gebruiker ${localUser} -> ${localUserPassword}
${todoListString}
"@

    $filePath = "$env:USERPROFILE\Desktop\autotask-entry.txt"
    try {
        $output | Out-File -FilePath $filePath -Force
        [System.Windows.MessageBox]::Show("Generated ticket saved to '$filePath'.", "Ticket Generated", "OK", "Information")
    }
    catch {
        [System.Windows.MessageBox]::Show("Failed to save generated ticket: $($_.Exception.Message)", "Error", "OK", "Error")
    }
}