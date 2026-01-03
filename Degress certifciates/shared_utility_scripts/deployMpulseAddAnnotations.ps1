                # Variables: Initialize necessary variables for the script

                param (
                    [Parameter(Mandatory = $false)][string]$mPulseApiToken,
                    [Parameter(Mandatory = $false)][string]$releaseVersion,
                    [Parameter(Mandatory = $false)][string]$env,
                    [Parameter(Mandatory = $false)][string]$buildDefinitionName
                
                )
                
                # If the parameter is not passed, use the environment variable
                
                if (-not $mPulseApiToken) {
                    $mPulseApiToken = $env:MPULSEAPITOKEN
                
                }
                if (-not $releaseVersion) {
                    $releaseVersion = $env:RELEASEVERSION
                
                }
                if (-not $env) {
                    $env = $env:SYSTEMSTAGENAME
                
                }
                if (-not $buildDefinitionName) {
                    $buildDefinitionName = $env:BUILD_DEFINITIONNAME
                
                }
                
                # Output the token to verify (remove in production)
                Write-Output "mPulseApiToken: $mPulseApiToken"
                Write-Output "releaseVersion $releaseVersion"
                Write-Output "env: $env"
                Write-Output "buildDefinitionName: $buildDefinitionName"
  
                $annotationTitle = "$buildDefinitionName Release Number: $releaseVersion"
                $annotationText = "Deploy to $env started"

                # Function to retrieve an mPulse bearer token

                function Get-mPulseToken {
                    param (
                        [Parameter(Mandatory=$true)]
                        [string]$apiToken

                    )

                    # Prepare the request JSON body and headers

                    $requestJson = @{ "apiToken" = $apiToken } | ConvertTo-Json

                    $mPulseTokensApiUrl = 'https://mpulse.soasta.com/concerto/services/rest/RepositoryService/v1/Tokens'
                    $headers = @{ 'Content-Type' = 'application/json' }

                    try {
                        # Send the request to obtain the token

                        $response = Invoke-RestMethod -Uri $mPulseTokensApiUrl -Method Put -Body $requestJson -Headers $headers

                        Write-Host "Token Response: $($response | ConvertTo-Json)"
                        return $response.token # Return the actual token string

                    } catch {
                        # Handle any errors that occur during the request

                        Write-Error "Failed to retrieve mPulse token: $_"
                        return $null

                    }
                }

                # Function to post an annotation to mPulse

                function Post-mPulseAnnotation {
                    param (
                        [Parameter(Mandatory=$true)][string]$token,
                        [Parameter(Mandatory=$true)][string]$title,
                        [Parameter(Mandatory=$true)][string]$text

                    )

                    # Get the current timestamp in seconds

                    
                    $startTimestampS = [math]::Floor((Get-Date).ToUniversalTime().Subtract([datetime]'1970-01-01T00:00:00Z').TotalSeconds)
                    #$startTimestampS = Get-Date -UFormat %s
                    Write-Host "Title: $title, Text: $text, Token: $token, Start Time: $startTimestampS"

                    # Prepare the request JSON body and headers

                    $mPulseApiUrl = 'https://mpulse.soasta.com/concerto/mpulse/api/annotations/v1'
                    $requestJson = @{
                        "title" = $title

                        "start" = $startTimestampS

                        "text" = $text

                    } | ConvertTo-Json


                    $headers = @{
                        'X-Auth-Token' = $token

                        'Content-Type' = 'application/json'
                    }

                    try {
                        # Send the request to post the annotation
                
                        $response = Invoke-RestMethod -Uri $mPulseApiUrl -Headers $headers -Method Post -Body $requestJson
                
                
                        Write-Host "Annotation Response: $($response | ConvertTo-Json)"
                        
                        # Extract the id from the response
                
                        $annotationId = $response.id
                
                
                        # Set the pipeline variable
                
                        Write-Host "##vso[task.setvariable variable=annotationId]$annotationId"
                
                        Write-Host "Annotation ID: $annotationId"
                        return $response
                
                    } catch {
                        Write-Host "Error: $_"
                        throw
                
                    }
                }

                # Retrieve the mPulse token using the API token

                $token = Get-mPulseToken -apiToken $mPulseApiToken


                # If the token is successfully retrieved, post the annotation

                if ($token) {
                    Post-mPulseAnnotation -token $token -title $annotationTitle -text $annotationText

                } else {
                    # Log an error if the token is invalid or missing

                    Write-Error "Invalid or missing token."
                }