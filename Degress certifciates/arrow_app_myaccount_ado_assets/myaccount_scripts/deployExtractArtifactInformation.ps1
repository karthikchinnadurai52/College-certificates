# Set the artifact directory path from the pipeline workspace

$artifactDirectory = "$env:PIPELINE_WORKSPACE/arrow-app-myaccount-build"

# Get name of the artifact directory

$artifactName = Get-ChildItem -Path $artifactDirectory -Directory | Select-Object -ExpandProperty Name


# Using name format arrow-app-myaccount-build.YYYY.MM.DD.1234

$regexPattern = 'arrow-app-myaccount-build\.(\d{4}\.\d{2}\.\d{2}\.\d+)$'

# Check if the artifact name matches the expected pattern

if ($artifactName -match $regexPattern) {
    # Extract the release version from the artifact name using the regex match

    $releaseVersion = $matches[1]
    
    # Set the release version as a pipeline variable

    Write-Host "##vso[task.setvariable variable=releaseVersion]$releaseVersion"
    
    # Extract the build ID from the release version by splitting the string

    $buildId = $releaseVersion.Split('.')[-1]
    
    # Set the build ID as a pipeline variable

    Write-Host "##vso[task.setvariable variable=buildId]$buildId"
    
    # Output the extracted release version and build ID

    Write-Host "Extracted releaseVersion: $releaseVersion"
    Write-Host "Extracted buildId: $buildId"
} else {
    # If the artifact name does not match the expected format, output an error and exit

    Write-Error "Artifact name does not match the expected format."
    exit 1

}
