## Setup variables ##
param (
    [Parameter(Mandatory = $false)][string]$fortifyClientID,
    [Parameter(Mandatory = $false)][string]$fortifyClientSecret,
    [Parameter(Mandatory = $false)][string]$releaseID,
    [Parameter(Mandatory = $false)][string]$fortifyJarLocation,
    [Parameter(Mandatory = $false)][string]$sourceZip,
    [Parameter(Mandatory = $false)][string]$tenantCode,
    [Parameter(Mandatory = $false)][string]$technologyStackId,
    [Parameter(Mandatory = $false)][string]$entitlementPreferenceType,
    [Parameter(Mandatory = $false)][string]$auditPreferenceId,
    [Parameter(Mandatory = $false)][string]$languageLevelId,
    [Parameter(Mandatory = $false)][string]$assessmentTypeID,
    [Parameter(Mandatory = $false)][string]$appName
)

Write-Host "Starting Fortify Scans Script"

    ## AKV ##
    if (-not $fortifyClientID) {
        $fortifyClientID = $env:FORTIFYCLIENTID
    
    }
    if (-not $fortifyClientSecret) {
        $fortifyClientSecret = $env:FORTIFYCLIENTSECRET
    
    }
    if (-not $releaseID) {
        $releaseID = $env:RELEASEID
    
    }
    if (-not $fortifyJarLocation) {
        $fortifyJarLocation = $env:FORTIFYJARLOCATION
    
    }
    if (-not $sourceZip) {
        $sourceZip = $env:SOURCEZIP
    
    }
    if (-not $tenantCode) {
        $tenantCode = $env:TENANTCODE
    
    }
    if (-not $technologyStackId) {
        $technologyStackId = $env:TECHNOLOGYSTACKID
    
    }
    if (-not $entitlementPreferenceType) {
        $entitlementPreferenceType = $env:ENTITLEMENTPREFERENCETYPE
    
    }
    if (-not $auditPreferenceId) {
        $auditPreferenceId = $env:AUDITPREFERENCEID
    
    }
    if (-not $languageLevelId) {
        $languageLevelId = $env:LANGUAGELEVELID
    
    }
    if (-not $aurl) {
        $aurl = $env:AURL
    
    }
    if (-not $purl) {
        $purl = $env:PURL
    
    }
    if (-not $debrickedBaselineCritical) {
        $debrickedBaselineCritical = $env:DEBRICKEDBASELINECRITICAL
    
    }
    if (-not $debrickedBaselineHigh) {
        $debrickedBaselineHigh = $env:DEBRICKEDBASELINEHIGH
    
    }
    if (-not $debrickedBaselineMedium) {
        $debrickedBaselineMedium = $env:DEBRICKEDBASELINEMEDIUM
    
    }
    if (-not $debrickedBaselineLow) {
        $debrickedBaselineLow = $env:DEBRICKEDBASELINELOW
    
    }
    if (-not $staticBaselineCritical) {
        $staticBaselineCritical = $env:STATICBASELINECRITICAL
    
    }
    if (-not $staticBaselineHigh) {
        $staticBaselineHigh = $env:STATICBASELINEHIGH
    
    }
    if (-not $staticBaselineMedium) {
        $staticBaselineMedium = $env:STATICBASELINEMEDIUM
    
    }
    if (-not $staticBaselineLow) {
        $staticBaselineLow = $env:STATICBASELINELOW
    
    }
    if (-not $assessmentTypeID) {
        $assessmentTypeID = $env:ASSESSMENTTYPEID
    
    }
    if (-not $appName) {
        $appName = $env:APPNAME
    
    }

    Write-Host "Received FORTIFYCLIENTID: $fortifyClientID"
    Write-Host "Received FORTIFYCLIENTSECRET: $fortifyClientSecret"
    

    Write-Host "Write variables to logs for visibility"
    Write-Host "==============================================================="
    Write-Host "FORTIFYCLIENTID: $fortifyClientID"
    Write-Host "FORTIFYCLIENTSECRET: $fortifyClientSecret"
    Write-Host "RELEASEID: $releaseID"
    Write-Host "FORTIFYJARLOCATION: $fortifyJarLocation"
    Write-Host "SOURCEZIP: $sourceZip"
    Write-Host "TENANTCODE: $tenantCode"
    Write-Host "TECHNOLOGYSTACKID: $technologyStackId"
    Write-Host "ENTITLEMENTPREFERENCETYPE: $entitlementPreferenceType"
    Write-Host "AUDITPREFERENCEID: $auditPreferenceId"
    Write-Host "LANGUAGELEVELID: $languageLevelId"
    Write-Host "ASSESSMENTTYPEID: $assessmentTypeID"
    Write-Host "==============================================================="

# Ensure the script does not exit prematurely

Start-Sleep -Seconds 5

    $env:JAVA_HOME = "C:\java\jdk-17.0.2\bin"
    $env:PATH = "$env:JAVA_HOME;$env:PATH"
      
      ## Authenticate to Fortify and save issued bearer token ##
      function Get-FortifyCredentials {
          Param (
              [Parameter(Mandatory=$true)][string]$ClientID,
              [Parameter(Mandatory=$true)][string]$ClientSecret
      
          )
      
          $authUri = 'https://api.ams.fortify.com/oauth/token'
          $authBody = "grant_type=client_credentials&scope=api-tenant&client_id=$fortifyClientID&client_secret=$fortifyClientSecret"
      
          $authResponse = Invoke-RestMethod -Method Post -Uri $authUri -Body $authBody -ContentType 'application/x-www-form-urlencoded'
      
          $authToken = $authResponse.access_token
      
      
          return $authToken
      
      }
      
      $fortifyBearerToken = Get-FortifyCredentials -ClientID $fortifyClientID -ClientSecret $fortifyClientSecret
  
      function Start-FortifyUploader {
          param (
              [Parameter(Mandatory=$true)][string]$FortifyJarLocation,
              [Parameter(Mandatory=$true)][string]$SourceZip,
              [Parameter(Mandatory=$true)][string]$FortifyClientID,
              [Parameter(Mandatory=$true)][string]$FortifyClientSecret,
              [Parameter(Mandatory=$true)][string]$ReleaseID,
              [Parameter(Mandatory=$true)][string]$AssessmentTypeID
      
          )
  
          # Initiates the Fortify On Demand Uploader Java Jar
          java -jar $FortifyJarLocation -zipLocation $SourceZip -ac $FortifyClientID $FortifyClientSecret -rid $ReleaseID -purl $purl -aurl $aurl -tenantCode $tenantCode -technologyStackId $technologyStackId -entitlementPreferenceType $entitlementPreferenceType -auditPreferenceId $auditPreferenceId -assessmentTypeId $AssessmentTypeID -languageLevelId $languageLevelId -runOpenSourceScan
 

          Start-Sleep -Seconds 120
      }

      Start-FortifyUploader -FortifyJarLocation $fortifyJarLocation -SourceZip $SourceZip -FortifyClientID $fortifyClientID -FortifyClientSecret $fortifyClientSecret -ReleaseID $releaseID -AssessmentTypeID $AssessmentTypeID
 
      
      ## Defines the API call to get Scans and return only analysisStatusType for further evaluation ##
      function Get-Scans {
          Write-Host "Getting Scan information"
          $getScanIDsURI = "https://api.ams.fortify.com/api/v3/releases/$releaseID/scans?orderByDirection=DESC"
      
          $getScanIDsHeaders = @{
              "Accept" = "application/json"
              "Authorization" = "Bearer $fortifyBearerToken"
          }
      
  
      ## Gets the scans payload for a release and evaluates only the analysisStatusType and will break the loop once both scans are completed - checking every 60 seconds ##
  
          while ($true) {
              $response = Invoke-RestMethod -Uri $getScanIDsURI -Headers $getScanIDsHeaders -Method Get
  
              $items = $response.items | Select-Object -First 2
  
  
              # Check if both scans have a valid status (not necessarily the same)
              $validStatuses = @("Completed", "Canceled")
  
              if (($validStatuses -contains $items[0].analysisStatusType) -and ($validStatuses -contains $items[1].analysisStatusType) -and $items.Count -eq 2 -and $items[0].scanType -eq "OpenSource" -and $items[1].scanType -eq "Static") {
                  break
  
              }
  
              Write-Host "Still waiting for scans to complete..."
              Start-Sleep -Seconds 60  # wait for a minute before checking again
  
          }
  
  
      }
  
      Get-Scans
      
      ## Get data from the most recent two scans since they are complete ##
      function Get-ReleaseScans {
          $releaseScanUri = "https://api.ams.fortify.com/api/v3/releases/$releaseID/scans?orderByDirection=DESC"
          $releaseScansHeaders = @{
              "Accept" = "application/json"
              "Authorization" = "Bearer $fortifyBearerToken"
          }
      
          $releaseScans = Invoke-RestMethod -Uri $releaseScanUri -Headers $releaseScansHeaders -Method Get
      
      
          return $releaseScans
      
      }
      
      $releaseScans = Get-ReleaseScans
      
      ## Prepare data from the first and second objects in the array ##
      $scan1 = $releaseScans.items[0].scanType
          $scan1 = [PSCustomObject]@{
          scanId = $releaseScans.items[0].scanId
          scanType = $releaseScans.items[0].scanType
          assessmentTypeName = $releaseScans.items[0].assessmentTypeName
          analysisStatusType = $releaseScans.items[0].analysisStatusType
          totalIssues = $releaseScans.items[0].totalIssues
          issueCountCritical = $releaseScans.items[0].issueCountCritical
          issueCountHigh = $releaseScans.items[0].issueCountHigh
          issueCountMedium = $releaseScans.items[0].issueCountMedium
          issueCountLow = $releaseScans.items[0].issueCountLow
          starRating = $releaseScans.items[0].starRating
  
  }
  
      $scan2 = $releaseScans.items[1].scanType
  
      $scan2 = [PSCustomObject]@{
          scanId = $releaseScans.items[1].scanId
          scanType = $releaseScans.items[1].scanType
          assessmentTypeName = $releaseScans.items[1].assessmentTypeName
          analysisStatusType = $releaseScans.items[1].analysisStatusType
          totalIssues = $releaseScans.items[1].totalIssues
          issueCountCritical = $releaseScans.items[1].issueCountCritical
          issueCountHigh = $releaseScans.items[1].issueCountHigh
          issueCountMedium = $releaseScans.items[1].issueCountMedium
          issueCountLow = $releaseScans.items[1].issueCountLow
          starRating = $releaseScans.items[1].starRating
  
  }
      
      ## Create a file with the information from Fortify that can be used for various purposes ##
      Write-Host "Writing Scan information"
      $buildDir = $env:BUILD_SOURCESDIRECTORY
      $filePath = "$buildDir\$appName\fortifyReport.html"
      $content = "<html><body><h1>$($scan1.assessmentTypeName)</h1><p>Scan ID: $($scan1.scanId) <br>Scan Type: $($scan1.scanType)<br>Analysis Status Type: $($scan1.analysisStatusType) <br>Total Issues: $($scan1.totalIssues) <br>Critical Issue Count: $($scan1.issueCountCritical) <br>Issue Count High: $($scan1.issueCountHigh) <br>Issue Count Medium: $($scan1.issueCountMedium) <br>Issue Count Low: $($scan1.issueCountLow) <br>Star Rating: $($scan1.starRating)</p><h1>$($scan2.assessmentTypeName)</h1><p>Scan ID: $($scan2.scanId) <br>Scan Type: $($scan2.scanType)<br>Analysis Status Type: $($scan2.analysisStatusType) <br>Total Issues: $($scan2.totalIssues) <br>Critical Issue Count: $($scan2.issueCountCritical) <br>Issue Count High: $($scan2.issueCountHigh) <br>Issue Count Medium: $($scan2.issueCountMedium) <br>Issue Count Low: $($scan2.issueCountLow) <br>Star Rating: $($scan2.starRating)</p></body></html>"
  
      Set-Content -Path $filePath -Value $content
  
      
      
  if ($scan1.scanType -eq "OpenSource") {
      # $scan1 is a Static scan
  
  
      if (($scan1.issueCountCritical -le $debrickedBaselineCritical) -and
  
          ($scan1.issueCountHigh -le $debrickedBaselineHigh) -and
  
          ($scan1.issueCountMedium -le $debrickedBaselineMedium) -and
  
          ($scan1.issueCountLow -le $debrickedBaselineLow)) {
          # $staticBaselineCritical is greater than $scan1.issueCountCritical
  
          # Security Scan Passed
  
          Write-Host "Debricked Dependency Security Scan Passed"
          
      }
      else {
          # Set the exit code to 1
          Write-Host "Debricked Dependency Security Scan FAILED"
  
          exit 1
  
  
          Write-Host "Exit code: 1"
      }
  }
  
  
  if ($scan2.scanType -eq "Static") {
      # $scan1 is a Static scan
  
  
      if (($scan2.issueCountCritical -le $staticBaselineCritical) -and
  
          ($scan2.issueCountHigh -le $staticBaselineHigh) -and
  
          ($scan2.issueCountMedium -le $staticBaselineMedium) -and
  
          ($scan2.issueCountLow -le $staticBaselineLow)) {
          # $staticBaselineCritical is greater than $scan1.issueCountCritical
          # Security Scan Passed
  
          Write-Host "Static Code Analysis Security Scan Passed"
  
  
      }
      else {
          # Set the exit code to 1
          Write-Host "Static Code Analysis Security Scan FAILED"
  
          exit 1
  
  
          Write-Host "Exit code: 1"
      }
  }
  