#Connect to MgGraph using ClientID, TenantID and Certificate Thumbprint
#(Retrieve these ID's from the Azure App Registration)

#Install the Microsoft.Graph.Authentication and/or et-MgServiceAnnouncementIssue  module if not installed
if (-not (Get-Command -Name Connect-MgGraph -ErrorAction SilentlyContinue)) {
    try {
        Install-Module Microsoft.Graph.Authentication -AllowClobber -Force -ErrorAction Stop -Scope CurrentUser
    }
    catch {
        Write-Warning ("Error installing required Microsoft.Graph.Authentication, exiting...")
        Write-Warning $_
        return
    }
}
if (-not (Get-Command -Name Get-MgServiceAnnouncementIssue -ErrorAction SilentlyContinue)) {
    try {
        Install-Module Microsoft.Graph.Devices.ServiceAnnouncement -AllowClobber -Force -Scope CurrentUser -ErrorAction Stop
    }
    catch {
        Write-Warning ("Error installing required Microsoft.Graph.Devices.ServiceAnnouncement, exiting...")
        Write-Warning $_
        return
    }
}

# Connect to Microsoft Graph if not already connected
if (-not((Get-MgContext).CertificateThumbprint -eq 'BFFE739D4B8C272DF8BF0FF9Fxxxxxxxxx')) {
    try {
        $Null = Connect-MgGraph -ClientId d52e60f2-xxxx-4cd3-xxxx-27b7da3xxxx -TenantId 9f7xxxa0-xxxx-454c-8500-04df1f0xxxx -CertificateThumbprint BFFE739D4B8C272DF8BF0FF9Fxxxxxxxxx -ContextScope CurrentUser -Environment Global -ErrorAction Stop
    }
    catch {
        Write-Warning ("Error connecting to Microsoft Graph, exiting...")
        Write-Warning $_
        return
    }
}

# Display non-resolved Issues sorted on StartDateTime, display error when unable to retrieve
try {
    $issues = @(Get-MgServiceAnnouncementIssue -Filter 'isResolved ne true' -All -ErrorAction Stop)
    if ($issues.Count -eq 0) {
        Write-Host 'No 365 Service Health Issues found!' -ForegroundColor Green
    }
    else {
        $issues | Sort-Object StartDateTime |
        Format-Table @{Label = 'StartDateTime'; Expression = {
                '{0:G}' -f $_.StartDateTime.ToLocalTime().ToString('dd-MM-yyyy HH:mm', [cultureinfo]::InvariantCulture)
            }
        }, Id, ImpactDescription -AutoSize
    }
}
finally {
    $Null = Disconnect-MgGraph
}