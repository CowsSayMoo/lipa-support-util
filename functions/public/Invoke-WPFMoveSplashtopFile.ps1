function Invoke-WPFMoveSplashtopFile {
    $downloadsPath = "$env:USERPROFILE\Downloads"
    $destinationPath = "C:\Users\Public\Desktop\SOS Lipa.exe"

    try {
        $splashtopFile = Get-ChildItem -Path $downloadsPath -Filter "*Splashtop*.exe" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($splashtopFile) {
            Move-Item -Path $splashtopFile.FullName -Destination $destinationPath -Force
            [System.Windows.MessageBox]::Show("Splashtop file moved to public desktop.", "Move Splashtop File", "OK", "Information")
        }
        else {
            [System.Windows.MessageBox]::Show("No Splashtop file found in the Downloads folder.", "Move Splashtop File", "OK", "Warning")
        }
    }
    catch {
        [System.Windows.MessageBox]::Show("Failed to move Splashtop file: $($_.Exception.Message)", "Move Splashtop File", "OK", "Error")
    }
}
