function Invoke-WPFCreateEmptyTicketFile {
    $filePath = "$env:USERPROFILE\Desktop\entry.txt"
    try {
        New-Item -Path $filePath -ItemType File -Force | Out-Null
        [System.Windows.MessageBox]::Show("Empty ticket file 'entry.txt' created on your desktop.", "File Created", "OK", "Information")
    }
    catch {
        [System.Windows.MessageBox]::Show("Failed to create empty ticket file: $($_.Exception.Message)", "Error", "OK", "Error")
    }
}
