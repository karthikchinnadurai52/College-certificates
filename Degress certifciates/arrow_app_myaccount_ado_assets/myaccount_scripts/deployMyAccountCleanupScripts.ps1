
# Define the path to the Scripts directory

$directory = "C:\scripts_myaccount"

# Check if the directory exists

if (Test-Path $directory) {
    # Retrieve all files in the directory

    $files = Get-ChildItem -Path $directory -File


    # Loop through each file and remove it

    foreach ($file in $files) {
        Remove-Item -Path $file.FullName -Force

    }

    # Inform the user that all files have been removed

    Write-Host "All files in $directory have been removed."
} else {
    # Inform the user that the directory does not exist

    Write-Host "The directory $directory does not exist."
}
