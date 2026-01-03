
# Variables: Initialize necessary variables for the script

param (
    [Parameter(Mandatory = $false)][string]$pipelineWorkspace,
    [Parameter(Mandatory = $false)][string]$appName

)

# Logging the initial value of $pipelineWorkspace

Write-Host "Initial value of pipelineWorkspace: $pipelineWorkspace"

# If the parameter is not passed, use the environment variable

if (-not $pipelineWorkspace) {
    $pipelineWorkspace = $env:PIPELINE_WORKSPACE

    Write-Host "Using environment variable PIPELINE_WORKSPACE: $pipelineWorkspace"
}
if (-not $appName) {
    $appName = $env:APPNAME

    Write-Host "Using environment variable appName: $appName"
}

# Define the path to the Artifacts directory
$directory = "$pipelineWorkspace\arrow-app-checkout-build"

# Check if the directory exists
if (Test-Path $directory) {
    # Retrieve all directories in the directory
    $dirs = Get-ChildItem -Path $directory -Directory

    if ($dirs.Count -eq 0) {
        Write-Host "No directories found in $directory."
    } else {
        # Loop through each directory and remove it
        foreach ($dir in $dirs) {
            Remove-Item -Path $dir.FullName -Recurse -Force
        }

        # Inform the user that all directories have been removed
        Write-Host "All directories in $directory have been removed."
    }
} else {
    # Inform the user that the directory does not exist
    Write-Host "The directory $directory does not exist."
}


# Cleanup  compressed files from Fortify

$scanZipDir = "E:\$appName\"

# Find and delete zip files older than 30 days

Get-ChildItem -Path $scanZipDir -Filter *.zip -Recurse | Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-10) } | Remove-Item -Force
