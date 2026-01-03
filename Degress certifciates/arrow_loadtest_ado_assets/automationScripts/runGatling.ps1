param (
    [string]$test_baseUrl,
    [string]$test_numberOfUsers,
    [string]$test_numberOfSeconds,
    [string]$test_fileName,
    [string]$test_SimulationClass,
    [string]$test_SimulationName,
    [string]$Build_BuildNumber,
    [string]$javaHome

)

# Set GATLING_HOME environment variable

Write-Host "Setting GATLING_HOME environment variable..."
$env:GATLING_HOME = Join-Path $env:System_DefaultWorkingDirectory "arrow-loadtest"
$env:JAVA_HOME = $javaHome
$env:PATH = "$env:JAVA_HOME;$env:PATH"

# Configure JAVA_OPTS with base parameters

Write-Host "Configuring JAVA_OPTS with base parameters..."
$env:JAVA_OPTS = "-DbaseUrl=$test_baseUrl -DnumberOfUsers=$test_numberOfUsers -DnumberOfSeconds=$test_numberOfSeconds"

# Append fileName to JAVA_OPTS if it is not empty

if (![string]::IsNullOrWhiteSpace($test_fileName)) {
    Write-Host "Appending fileName to JAVA_OPTS..."
    $env:JAVA_OPTS += " -DfileName=$test_fileName"
}

# Log the JAVA_OPTS to ensure they are correctly set

Write-Host "JAVA_OPTS set to: $env:JAVA_OPTS"

# Execute Gatling test

Write-Host "Executing Gatling test..."
& "$($env:System_DefaultWorkingDirectory)\arrow-loadtest\bin\gatling.no-graphite.bat" -s $test_SimulationClass -rd "Running $test_SimulationName number $Build_BuildNumber" -on "$test_SimulationName_$test_numberOfUsers_$test_numberOfSeconds"

# Check if Gatling test execution succeeded

if ($LASTEXITCODE -ne 0) {
    Write-Host "Gatling test execution failed with exit code: $LASTEXITCODE"
    exit $LASTEXITCODE

}

# Publish Gatling results

Write-Host "Publishing Gatling results..."
& "$($env:System_DefaultWorkingDirectory)\arrow-loadtest\publish-resultsADO.bat"

# Check if publishing results succeeded

if ($LASTEXITCODE -ne 0) {
    Write-Host "Publishing Gatling results failed with exit code: $LASTEXITCODE"
    exit $LASTEXITCODE

}

Write-Host "Gatling test and results publishing completed successfully."
