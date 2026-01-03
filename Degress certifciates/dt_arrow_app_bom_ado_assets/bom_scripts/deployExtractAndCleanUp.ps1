# Setup parameters passed from ADO pipeline
param (
    [Parameter(Mandatory = $false)][string]$baseWebFolder,
    [Parameter(Mandatory = $false)][string]$installDirectoryEnv,
    [Parameter(Mandatory = $false)][string]$releaseVersion,
    [Parameter(Mandatory = $false)][string]$artifactStagingLocation

)

# Use environment variables if parameters are not provided

if (-not $baseWebFolder) {
    Write-Output "baseWebFolder parameter not provided, checking environment variable"
    $baseWebFolder = $env:BASEWEBFOLDER

}
if (-not $installDirectoryEnv) {
    Write-Output "installDirectoryEnv parameter not provided, checking environment variable"
    $installDirectoryEnv = $env:INSTALLDIRECTORYENV

}
if (-not $releaseVersion) {
    Write-Output "releaseVersion parameter not provided, checking environment variable"
    $releaseVersion = $env:RELEASEVERSION

}

if (-not $artifactStagingLocation) {
    Write-Output "releaseVersion parameter not provided, checking environment variable"
    $artifactStagingLocation = $env:ARTIFACTSTAGINGLOCATION

}



function Get-UniqueExtractionPath {
    param (
        [Parameter(Mandatory=$true)][string]$basePath

    )

    $uniquePath = $basePath


    $counter = 1


    while (Test-Path -Path $uniquePath) {
        $uniquePath = "$basePath" + "_" + $counter

        $counter++
    }

    return $uniquePath

}

# Set-Paths will setup the paths used to manage the files on the target VM


function Set-Paths {
    param (
        [Parameter(Mandatory=$true)][string]$baseWebFolder,
        [Parameter(Mandatory=$true)][string]$installDirectoryEnv,
        [Parameter(Mandatory=$true)][string]$releaseVersion

    )

    #$zipFilePath = "C:\$baseWebFolder\$installDirectoryEnv\Arrow.App.Checkout\$releaseVersion\arrow-app-checkout-build.$releaseVersion.zip"
    $zipFilePath = "$artifactStagingLocation\dt-bom-arrowcom-build.$releaseVersion.zip"
    $extractionPath = "C:\$baseWebFolder\$installDirectoryEnv\Arrow.App.DT-Bom\$releaseVersion$uniquePath"
    $uniqueExtractionPath = Get-UniqueExtractionPath -basePath $extractionPath
    $currentEnvironmentFolder = "$installDirectoryEnv"


    #$parentDirectory = "C:\$baseWebFolder\$installDirectoryEnv\Arrow.App.Checkout\$releaseVersion${uniquePath}"
    $parentDirectory = "$uniqueExtractionPath"
    $newWebroot = "$uniqueExtractionPath"
    Write-Host "##vso[task.setvariable variable=newWebroot]$newWebroot"

    Write-Output "Zip file path: $zipFilePath"
    Write-Output "Extraction path: $uniqueExtractionPath"
    Write-Output "Parent directory: $parentDirectory"
    Write-Output "New Webroot: $newWebroot"

    return @{
        zipFilePath = $zipFilePath

        extractionPath = $uniqueExtractionPath

        parentDirectory = $parentDirectory

        newWebroot = $newWebroot

        currentEnvironmentFolder = $currentEnvironmentFolder

    }
}
# # Set-Paths will setup the paths used to manage the files on the target VM
# function Set-Paths {
#     param (
#         [Parameter(Mandatory=$true)][string]$baseWebFolder,
#         [Parameter(Mandatory=$true)][string]$installDirectoryEnv,
#         [Parameter(Mandatory=$true)][string]$releaseVersion

#     )

#     $zipFilePath = "C:\$baseWebFolder\$installDirectoryEnv\Arrow.App.Checkout\$releaseVersion\arrow-app-checkout-build.$releaseVersion.zip"
#     $extractionPath = "C:\$baseWebFolder\$installDirectoryEnv\Arrow.App.Checkout\$releaseVersion"
#     $parentDirectory = "C:\$baseWebFolder\$installDirectoryEnv\Arrow.App.Checkout\$releaseVersion"
#     $currentEnvironmentFolder = "$installDirectoryEnv"
#     $newWebroot = "$extractionPath\$currentEnvironmentFolder"

#     Write-Output "Zip file path: $zipFilePath"
#     Write-Output "Extraction path: $extractionPath"
#     Write-Output "Parent directory: $parentDirectory"
#     Write-Output "Current environment folder: $currentEnvironmentFolder"
#     Write-Output "New Webroot: $newWebroot"

#     return @{
#         zipFilePath = $zipFilePath

#         extractionPath = $extractionPath

#         parentDirectory = $parentDirectory

#         currentEnvironmentFolder = $currentEnvironmentFolder

#         newWebroot = $newWebroot

#     }
# }

# Simple powershell command to extract the files
function Expand-ZipFile {
    param (
        [string]$zipFilePath,
        [string]$extractionPath

    )
    
    Expand-Archive -Path $zipFilePath -DestinationPath $extractionPath -Force

}

# Evaluate environment directories and remove unneeded environment files
# function Clean-ExtraneousFiles {
#     param (
#         [string]$parentDirectory,
#         [string]$currentEnvironmentFolder

#     )

#     # Get all subdirectories in the parent directory and exclude the current environment folder
#     Write-Output "Parent directory: $parentDirectory"
#     $subdirectoryPaths = (Get-ChildItem -Path $parentDirectory -Directory | Where-Object { $_.Name -ne $currentEnvironmentFolder }).FullName


#     # Check if there are any extraneous subdirectories to remove

#     if ($subdirectoryPaths -ne $null -and $subdirectoryPaths.Count -gt 0) {
#         Write-Output "Removing extraneous environment files from deployment folder"
#         Remove-Item -Path $subdirectoryPaths -Recurse -Force

#     } else {
#         Write-Output "No extraneous environment files to remove"
#     }
# }

# Cleanup the zip folder that was copied
function Remove-ZipFile {
    param (
        [string]$zipFilePath

    )

    Remove-Item -Path $zipFilePath -Force

}


function Remove-Offline-File {
    param (
        [string]$newWebroot

    )
    
    # Combine the paths to form the full directory path

 

    # Define the full path to the offline.txt file

    $offlineFilePath = Join-Path -Path $newWebroot -ChildPath "offline.txt"

    # Check if the file exists

    if (Test-Path -Path $offlineFilePath) {
        try {
            # Try to remove the file

            Remove-Item -Path $offlineFilePath -ErrorAction Stop

            Write-Output "The file 'offline.txt' was successfully deleted from $directoryPath."
        }
        catch {
            Write-Error "Failed to delete the file 'offline.txt' from $directoryPath. Error: $_"
        }
    }
    else {
        Write-Output "The file 'offline.txt' does not exist in $directoryPath. No action needed."
    }
}


# Main execution block

if (-not $baseWebFolder -or -not $installDirectoryEnv -or -not $releaseVersion) {
    Write-Error "One or more required parameters are not provided and environment variables are also not set."
    exit 1

}

$paths = Set-Paths -baseWebFolder $baseWebFolder -installDirectoryEnv $installDirectoryEnv -releaseVersion $releaseVersion


Expand-ZipFile -zipFilePath $paths.zipFilePath -extractionPath $paths.extractionPath


#Clean-ExtraneousFiles -parentDirectory $paths.parentDirectory -currentEnvironmentFolder $paths.currentEnvironmentFolder


Remove-ZipFile -zipFilePath $paths.zipFilePath

Remove-Offline-File -newWebroot $paths.newWebroot