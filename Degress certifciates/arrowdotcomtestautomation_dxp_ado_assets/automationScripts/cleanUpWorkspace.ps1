param (
    [string]$System_DefaultWorkingDirectory,
    [string]$automationRepoName

)

Start-Sleep -s 60

try {
    Write-Output "Cleaning up workspace..."
    Remove-Item -Path "$System_DefaultWorkingDirectory/$automationRepoName/*" -Recurse -Force


    Write-Output "Workspace cleaned successfully."
} catch {
    Write-Warning "An error occurred while cleaning the workspace: $_"
}