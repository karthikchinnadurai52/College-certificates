param (
    [string]$System_DefaultWorkingDirectory,
    [string]$buildConfiguration,
    [string]$suite,
    [string]$automationRepoName
)

try {
    $WarningPreference = "SilentlyContinue"
    # Debug output to verify variables
    Write-Output "System.DefaultWorkingDirectory: $System_DefaultWorkingDirectory"
    Write-Output "buildConfiguration: $buildConfiguration"
    Write-Output "Executing NUnit tests..."

    # Define the path to the nunit3-console.exe
    $exePath = "$System_DefaultWorkingDirectory\$automationRepoName\packages\NUnit.ConsoleRunner.3.7.0\tools\nunit3-console.exe"

    # Debug output to check the constructed path
    Write-Output "Using exePath: $exePath"

    # Execute the NUnit Console Runner with the specified arguments
    $logPath = "$System_DefaultWorkingDirectory\$automationRepoName\testLog.txt"

    # Create a new process to run the NUnit console
    $process = Start-Process -FilePath $exePath -ArgumentList "$System_DefaultWorkingDirectory\$automationRepoName\DXP.Digital\bin\$buildConfiguration\DXP.Digital.dll", "--where", "cat='$suite'", "--workers=6", "--labels=After" -RedirectStandardOutput $logPath -NoNewWindow -PassThru

    # Read log output in real-time
    $fileStream = [System.IO.FileStream]::new($logPath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    $streamReader = [System.IO.StreamReader]::new($fileStream)

    $failCounter = 0
    $passedCounter = 0

    while (-not $process.HasExited) {
        if (!$streamReader.EndOfStream) {
            $line = $streamReader.ReadLine()
            Write-Output "Log line: $line"

            # Count passed and failed tests with case-insensitive matching

            if ($line -match "^(Failed|Error)\s*") {
                $failCounter++
                Write-Output "Test Failed. Fail Counter: $failCounter"
                Write-Host "##vso[task.logissue type=warning;]Failed=$failCounter"
            } elseif ($line -match "^Passed\s*") {
                $passedCounter++
                Write-Output "Test Passed. Pass Counter: $passedCounter"

                # Check if passedCounter is divisible by 10

                if ($passedCounter % 10 -eq 0) {
                    Write-Output "Pass Counter is divisible by 10: $passedCounter"
                    Write-Host "##vso[task.logissue type=warning;]Passed=$passedCounter"
                }
            }

            # Check for the completion line to terminate the process

            if ($line -match "Results \(nunit3\) saved as TestResult.xml") {
                Write-Output "Detected completion line, terminating process."
                Write-Host "Detected completion line, terminating process."
                & taskkill /PID $process.Id /F

                break

            }
        }
    }

    # Close the stream reader and file stream
    $streamReader.Close()
    $fileStream.Close()
    } catch {
        Write-Output "An error occurred: $_"
    } finally {
        Write-Output "Ensuring graceful exit..."

    # Output the last 22 lines of the log file
    if (Test-Path $logPath) {
        Get-Content $logPath | Select-Object -Last 22

    } else {
        Write-Output "Log file not found."
    }
    exit 0
}
continueOnError: true