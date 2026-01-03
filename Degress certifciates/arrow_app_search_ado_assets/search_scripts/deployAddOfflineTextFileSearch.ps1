$website = Get-Website "Arrow.App.Search"

$previousPath = $website.PhysicalPath

if($previousPath) {
   Write-Host "Previous Install Path: $previousPath"
   Write-Host "Creating offline.txt and waiting 30 seconds"
   New-Item -Path $previousPath -Name 'offline.txt' -ItemType 'file' -Force
   Start-Sleep -s 30
   
   Write-Host "Proceeding with installation"
}