# Get the name of the most recent folder in the results directory

$folderName = Get-ChildItem "$env:System_DefaultWorkingDirectory\arrow-loadtest\results\" | Select-Object -Last 1 | Select-Object -ExpandProperty Name

Write-Output "Folder Name: $($folderName)"

# Define the report path based on the latest folder

$reportPath = "$env:System_DefaultWorkingDirectory\arrow-loadtest\results\$folderName\"
Write-Output "Report path is: $($reportPath)"

# Define the destination path for copying files

$destinationPath = "$env:System_DefaultWorkingDirectory\arrow-loadtest\results\"
Write-Output "Destination path is: $($destinationPath)"

# Copy the contents of the report path to the destination path

Copy-Item -Path "$reportPath*" -Destination $destinationPath -Recurse -Force

Copy-Item -Path "$reportPath\js\*" -Destination $destinationPath -Recurse -Force

Copy-Item -Path "$reportPath\style\*" -Destination $destinationPath -Recurse -Force


# Define the path for the ZIP archive

$zipFilePath = "$env:System_DefaultWorkingDirectory\arrow-loadtest\results\results.zip"
Write-Output "Zip file path is: $($zipFilePath)"

# Compress the contents of the report path into a ZIP archive

Compress-Archive -Path "$reportPath*" -DestinationPath $zipFilePath -Force
