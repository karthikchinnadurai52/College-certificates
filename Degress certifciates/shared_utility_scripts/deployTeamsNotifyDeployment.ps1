
function Send-TeamsNotification {
    param (
        [Parameter(Mandatory = $false)][string]$releaseVersion,
        [Parameter(Mandatory = $false)][string]$environmentName,
        [Parameter(Mandatory = $false)][string]$teamsWorkflowUrl

    )

    # If the parameter is not passed, use the environment variable

    if (-not $releaseVersion) {
        $releaseVersion = $env:RELEASEVERSION

    }

    if (-not $environmentName) {
        $environmentName = $env:ENVIRONMENTNAME

    }

    if (-not $teamsWorkflowUrl) {
        $teamsWorkflowUrl = $env:TEAMSWORKFLOWURL

    }
    # Use the proper image for failed or successful builds

    $webLink = "$env:SYSTEM_COLLECTIONURI/$env:SYSTEM_TEAMPROJECT/_build/results?buildId=$env:BUILD_BUILDID&view=results"
    #$targetVMs = $OctopusParameters['Octopus.Deployment.Machines']

    if ($env:AGENT_JOBSTATUS -eq 'Succeeded') {
        $status = "Successful"
        $image = "https://www.arrow.com/-/media/arrow/images/Miscellaneous/g/Green%20250x125.jpg"
    } else {
        $status = "Failed"
        $image = "https://www.arrow.com/-/media/arrow/Images/228%20X%20250/r/red%20edu%20module.jpg"
    }

    # Prepare the request JSON body and headers

    try {
        $jsonBody = @{
            type = "message"
            attachments = @(
                @{
                    contentType = "application/vnd.microsoft.card.adaptive"
                    contentUrl = $null

                    content = @{
                        type = "AdaptiveCard"
                        '$schema' = "http://adaptivecards.io/schemas/adaptive-card.json"
                        version = "1.2"
                        body = @(
                            @{
                                type = "TextBlock"
                                text = "Deployment to $environmentName $status"
                                wrap = $true

                            },
                            @{
                                type = "ImageSet"
                                images = @(
                                    @{
                                        type = "Image"
                                        size = "Medium"
                                        url = $image
                                    }
                                )
                            },
                            @{
                                type = "RichTextBlock"
                                inlines = @(
                                    @{
                                        type = "TextRun"
                                        text = "$($env:SYSTEM_TEAMPROJECT) $($env:BUILD_DEFINITIONNAME): $releaseVersion"
                                    }
                                )
                                separator = $true

                            },
                            @{
                                type = "RichTextBlock"
                                inlines = @(
                                    @{
                                        type = "TextRun"
                                        text = "Release Link: $webLink"
                                    }
                                )
                            },
                            @{
                                type = "RichTextBlock"
                                inlines = @(
                                    @{
                                        type = "TextRun"
                                        text = "Initiated By: $($env:BUILD_QUEUEDBY)"
                                    }
                                )
                            },
                            @{
                                type = "RichTextBlock"
                                inlines = @(
                                    @{
                                        type = "TextRun"
                                        text = "Environment: $environmentName"
                                    }
                                )
                            }
                        )
                    }
                }
            )
        }

        # Convert to JSON

        $jsonString = $jsonBody | ConvertTo-Json -Depth 10


        Write-Output "Generated JSON: $jsonString"
    } catch {
        Write-Error "An error occurred while generating JSON: $_"
        exit 1

    }

    $headers = @{
        'Content-Type' = 'application/json'
    }

    try {
        # Send the request to post the annotation

        $response = Invoke-RestMethod -Uri $teamsWorkflowUrl -Headers $headers -Method Post -Body $jsonString


        Write-Output "Response: $response"
        return $response

    } catch {
        Write-Host "Error: $_"
        throw

    }
}

Send-TeamsNotification 
#-releaseVersion $releaseVersion -environment $environment -teamsTestHookUrl $teamsTestHookUrl
