    param (
        [Parameter(Mandatory = $false)][string]$revision,
        [Parameter(Mandatory = $false)][string]$description,
        [Parameter(Mandatory = $false)][string]$deploymentUser,
        [Parameter(Mandatory = $false)][string]$newRelicApplicationId,
        [Parameter(Mandatory = $false)][string]$newRelicApiKey
        )

      if(-not $newRelicApplicationId)
      {
          Write-Host 'Required parameters not set in step: newRelic-deployment-applicationId, please include the New Relic variable set in your project variables'
          exit 1

      }

      if(-not $newRelicApiKey)
      {
          Write-Host 'Required parameters not set in step: NewRelic-ApiKey, please include the New Relic variable set in your project variables'
          exit 1

      }

      if($env:Build_SourceVersion)
      { 
          $revision = $env:Build_SourceVersion

          Write-Host "deployment-revision: $revision"
      }
      if(-not $revision)
      {
          Write-Host 'Required parameters not set in step: deployment-revision'
          exit 1

      }

      if($env:Build_Reason)
      { 
          $description = $env:Build_Reason

          Write-Host "deployment-description: $description"
      }
      if(-not $description)
      {
          Write-Host 'Required parameters not set in step: deployment-description'
          exit 1

      }

      if($env:Build_RequestedFor)
      { 
          $deploymentUser = $env:Build_RequestedFor

          Write-Host "deployment-User: $deploymentUser"
      }
      if(-not $deploymentUser)
      {
          Write-Host 'Required parameters not set in step: deployment-user'
          exit 1

      }

      # At This point all the required values should be set

      Write-Host "At This point all the required values should be set -- Revision: $revision, Description: $description, New Relic ApiKey: $newRelicApiKey, User: $deploymentUser"

      Function NewRelic-PostDeployment($ApiKey, $revision, $description, $newRelicApplicationId, $deploymentUser)
      {
          Write-Host "ApiKey: $ApiKey, Revision: $revision, Description: $description, New Relic ApplicationId: $newRelicApplicationId, User: $deploymentUser"

          $newRelicDeploymentsApiUrl = "https://api.newrelic.com/v2/applications/$newRelicApplicationId/deployments.json"
          
          $headers = @{
            'x-api-key' = $ApiKey

          }
          
          $deployment = @{
              "revision" = $revision;
              "changelog" = "";
              "description" = $description;          
              "user" = $deploymentUser;
          }

          $request = @{
              "deployment" = $deployment;
          } 
          $requestJson = $request | ConvertTo-Json;
          
          [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

          $Deployment = Invoke-RestMethod -Uri $newRelicDeploymentsApiUrl -Headers $headers -Method Post -ContentType 'application/json' -Body $requestJson


          return $Deployment

      }

      $deployment = NewRelic-PostDeployment $newRelicApiKey $revision $description $newRelicApplicationId $deploymentUser


      if($deployment.id)
      {
          Write-Host "Deployment created with deploymentId: $($deployment.Id)"
      }