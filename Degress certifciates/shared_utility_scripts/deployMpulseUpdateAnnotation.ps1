              # Variables: Initialize necessary variables for the script
              param (
                [Parameter(Mandatory = $false)][string]$mPulseApiToken,
                [Parameter(Mandatory = $false)][string]$releaseVersion,
                [Parameter(Mandatory = $false)][string]$env,
                [Parameter(Mandatory = $false)][string]$buildDefinitionName,
                [Parameter(Mandatory = $false)][string]$annotationId
            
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
            if (-not $annotationId) {
                $annotationId = $env:annotationId
            
            }
            
            
            $annotationText = "Deployment to $env completed"
            $releaseEnvironmentName = "$env"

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
            function Put-mPulseAnnotation {
                param (
                    [Parameter(Mandatory=$true)][string]$token,
                    [Parameter(Mandatory=$true)][string]$annotationText,
                    [Parameter(Mandatory=$true)][string]$annotationId
            
                )
                
                Write-Host "annotationId has a value of: $annotationId"
                
                # Get the current timestamp in seconds
                $endTimestamp = [math]::Floor((Get-Date).ToUniversalTime().Subtract([datetime]'1970-01-01T00:00:00Z').TotalSeconds)
            
                # Log the details for visibility
                Write-Verbose "AnnotationId: $annotationId"
                Write-Verbose "AnnotationText: $annotationText"
                Write-Verbose "Token: $token"
                Write-Verbose "End Time: $endTimestamp" 
                           
                # Prepare the request JSON body and headers
                $mPulseApiUrl = "https://mpulse.soasta.com/concerto/mpulse/api/annotations/v1/$annotationId"
                $requestJson = @{
                    "end" = $endTimestamp
            
                    "text" = $annotationText
            
                } | ConvertTo-Json
            
            
                $headers = @{
                    'X-Auth-Token' = $token
            
                    'Content-Type' = 'application/json'
                }
            
                try {
                    # Invoke the REST method
                    $annotationDetails = Invoke-RestMethod -Uri $mPulseApiUrl -Headers $headers -Method Put -Body $requestJson
            
                    return $annotationDetails
            
                }
                catch {
                    throw "Failed to update the annotation. Error: $_"
                }
            
            }
            

                if ($mPulseApiToken) {
                    Write-Host "mPulse-ApiToken: $mPulseApiToken"
                } else {
                    Write-Host "Required parameters not set in function: Get-mPulseToken"
                    exit 1
                
                }
                # Ensure annotation ID is provided (if needed)
                $annotationId = "$($annotationId)"
                if (-not $annotationId) {
                    Write-Host "Required parameters not set in step: annotationId, make sure the mPulse - Add Annotations step is configured and working before this step"
                    exit 1

                }
                $token = Get-mPulseToken $mPulseApiToken
                if ($token) {
                    Write-Host "Retrieved token: $token"
                } else {
                    Write-Host "Failed to retrieve mPulse token"
                    exit 1
                
                }
                

                $annotation = Put-mPulseAnnotation -token $token -annotationText $annotationText $annotationId

                if($annotation.id)
                {
                    write-host $('Annotation updated with annotationId: ', $annotation.Id)
                }
            