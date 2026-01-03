# Parameters passed from the pipeline
param(
    [string]$deployTo,
    [string]$isReleaseBuild

)

# Normalize the isReleaseBuild value for consistent string comparison
$isReleaseBuild = $isReleaseBuild.Trim().ToLower()

# List of restricted environments for non-release builds
$restrictedEnvironments = @("uat", "prod_sa1", "prod_we1", "prod_uw1")

# Debugging and informational output
Write-Host "Normalized isReleaseBuild Value: '$isReleaseBuild'"
Write-Host "deployTo Value: '$deployTo'"
Write-Host "Restricted Environments: $($restrictedEnvironments -join ', ')"

# Validation logic to check if deployment is allowed
if ($isReleaseBuild -ne "true" -and $restrictedEnvironments -contains $deployTo) {
    Write-Error "Build is not a release branch build. Deployment to $deployTo is not allowed."
    exit 1

} else {
    Write-Host "Build validation passed. Proceeding with deployment to $deployTo."
}
