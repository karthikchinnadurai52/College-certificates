## Setup variables ##
param (
    [Parameter(Mandatory = $false)][string]$nodePath
)

# Set Node.js environment variables
if ($nodePath) {
    $env:NODEJS_HOME = "$nodePath"
    $env:PATH = "$env:NODEJS_HOME;$env:PATH"
} else {
    Write-Error "Node.js path is not provided. Exiting."
    exit 1
}

# Clone the repository
git clone https://github.com/gensecaihq/Shai-Hulud-2.0-Detector.git "$env:System_DefaultWorkingDirectory/tmp/detector"

# Change directory
Set-Location "$env:System_DefaultWorkingDirectory/tmp/detector"

# Install dependencies without audit and fund
npm ci --no-audit --no-fund

# Set environment variables for the detector
$env:INPUT_FAIL_ON_CRITICAL = "true"
$env:INPUT_FAIL_ON_HIGH = "true"
$env:INPUT_SCAN_NODE_MODULES = "true"
$env:INPUT_WORKING_DIRECTORY = "$env:BUILD_SOURCESDIRECTORY"


# Run the detector

node dist/index.js --output-format=text > shai-hulud-scan.log


# Define the log file path (update this path based on your setup)
$logPath = "$env:System_DefaultWorkingDirectory/tmp/detector/shai-hulud-scan.log"

# Check if the log file exists

if (-not (Test-Path $logPath)) {
    Write-Error "Log file not found at path: $logPath"
    exit 1

}

# Open the log file for reading

$fileStream = [System.IO.FileStream]::new($logPath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
$streamReader = [System.IO.StreamReader]::new($fileStream)

# Read the log file content

$logContent = $streamReader.ReadToEnd()
$streamReader.Close()
$fileStream.Close()

# Define patterns to match

$criticalPattern = "::set-output name=status::affected"
$errorPattern = "::error"

# Initialize a variable to track if a match is found

$hasIssues = $false


# Check for patterns in the log content

if ($logContent -match $criticalPattern -or $logContent -match $errorPattern) {
    $hasIssues = $true

}

# Evaluate the variable after the detector has finished running

if ($hasIssues) {
    Write-Host "Log file contents:"
    Write-Host $logContent

    Write-Error "Log file contains critical issues or errors."
    exit 1

} else {
    Write-Host "Log file does not contain any critical issues or errors."
    Write-Host "Log file contents:"
    Write-Host $logContent
    exit 0

}
