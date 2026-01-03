# Set the artifact directory path from the pipeline workspace
$artifactDirectory = "$env:PIPELINE_WORKSPACE/dt-bom-arrowcom-build"

# Get name of the artifact directory

$artifactName = Get-ChildItem -Path $artifactDirectory -Directory | Select-Object -ExpandProperty Name

# Artifact name format examples:
# dt-bom-arrowcom-build.2025.09.24.31700
# dt-bom-arrowcom-build.2025.09.24.31702-release

# Define regex patterns
$regexPattern = 'dt-bom-arrowcom-build\.(\d{4}\.\d{2}\.\d{2}\.\d+)$'
$regexPatternRelease = 'dt-bom-arrowcom-build\.(\d{4}\.\d{2}\.\d{2}\.\d+)-release$'

# Check if the artifact name matches the release pattern first

if ($artifactName -match $regexPatternRelease) {

    # Extract the release version from the artifact name using the regex match
    $releaseVersion = "$($matches[1])-release"  # Append '-release' to the captured version


    # Set the release version as a pipeline variable
    Write-Host "##vso[task.setvariable variable=releaseVersion]$releaseVersion"

    # Extract the build ID from the release version by splitting the string
    $buildId = $releaseVersion.Split('.')[-1] -replace '-release', ''  # Remove '-release' for build ID


    # Set the build ID as a pipeline variable
    Write-Host "##vso[task.setvariable variable=buildId]$buildId"
}

# If not a release, check for the standard pattern
elseif ($artifactName -match $regexPattern) {
    # Extract the release version from the artifact name using the regex match
    $releaseVersion = $matches[1]

    # Set the release version as a pipeline variable
    Write-Host "##vso[task.setvariable variable=releaseVersion]$releaseVersion"

    # Extract the build ID from the release version by splitting the string
    $buildId = $releaseVersion.Split('.')[-1]

    # Set the build ID as a pipeline variable
    Write-Host "##vso[task.setvariable variable=buildId]$buildId"
}

# If neither pattern matches, output an error and exit
else {
    Write-Error "Artifact name does not match the expected format."
    exit 1

}

# Check if the artifact name matches the release pattern
if ($artifactName -match $regexPatternRelease) {

    # Set the boolean variable to true
    Write-Host "##vso[task.setvariable variable=isReleaseBuild]true"
    Write-Host "Artifact matches release format."
} else {

    # Set the boolean variable to false
    Write-Host "##vso[task.setvariable variable=isReleaseBuild]false"
    Write-Host "Artifact does not match release format."
}