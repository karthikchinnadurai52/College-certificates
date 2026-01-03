function Cleanup-OldDirectories {
    param (
        [Parameter(Mandatory = $false)][string]$baseWebFolder,
        [Parameter(Mandatory = $false)][string]$installDirectoryEnv

    )
    # Use environment variables if parameters are not provided

    if (-not $baseWebFolder) {
        Write-Output "baseWebFolder parameter not provided, checking environment variable"
        $baseWebFolder = "ADO"

    }
    if (-not $installDirectoryEnv) {
        Write-Output "installDirectoryEnv parameter not provided, checking environment variable"
        $installDirectoryEnv = "dev"

    }

    Write-Host "baseWebFolder is $baseWebFolder"
    Write-Host "installDirectoryEnv is $installDirectoryEnv"
    
    $path = Join-Path -Path "C:\$baseWebFolder" -ChildPath $installDirectoryEnv
    $fullPath = Join-Path -Path $path -ChildPath "Arrow.App.MyAccount"

    # Check if the directory exists
    if (!(Test-Path -Path $fullPath -PathType Container)) {
        Write-Host "Directory $fullPath does not exist."
        return
    }

    # Get all directories and sort them by CreationTime
    $dirs = Get-ChildItem -Path $fullPath -Directory | Sort-Object -Property CreationTime -Descending

    # Determine the directories to delete
    $dirsToDelete = $dirs | Select-Object -Skip 12

    # Delete the old directories
    foreach ($dir in $dirsToDelete) {
        try {
            Remove-Item -Path $dir.FullName -Recurse -Force
            Write-Host "Deleted directory: $($dir.FullName)"
        } catch {
            Write-Host "Failed to delete directory: $($dir.FullName) - $_"
        }
    }
}

# Example usage

Cleanup-OldDirectories -BaseWebFolder $baseWebFolder -InstallDirectoryEnv $installDirectoryEnv
