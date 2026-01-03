
# Variables: Initialize necessary variables for the script

param (
    [Parameter(Mandatory = $false)][string]$organization,
    [Parameter(Mandatory = $false)][string]$automationProject,
    [Parameter(Mandatory = $false)][string]$automationPipelineId,
    [Parameter(Mandatory = $false)][string]$apiVersion,
    [Parameter(Mandatory = $false)][string]$annotationId
)

# Check and assign default values if necessary

if (-not $organization) {
    $organization = $env:organization
}

if (-not $automationProject) {
    $automationProject = $env:automationProject
}

if (-not $automationPipelineId) {
    $automationPipelineId = $env:automationPipelineId

}

if (-not $apiVersion) {
    $apiVersion = $env:apiVersion
}

Write-Output "Organization is: $organization"
Write-Output "AutomationProject is: $automationProject"
Write-Output "automationPipelineId ID is: $automationPipelineId"
Write-Output "API Version is: $apiVersion"

# Debug: Print part of the access token for verification (masking for security)
if ($env:SYSTEM_ACCESSTOKEN) {
    Write-Output "Access Token (masked): $($env:SYSTEM_ACCESSTOKEN.Substring(0, 5))...[masked]"
} else {
    Write-Output "No access token found in environment variables."
}


# Define the URL

$url = "https://dev.azure.com/$organization/$automationProject/_apis/pipelines/$automationPipelineId/runs?api-version=$apiVersion"

# Create the headers

$headers = @{
    Authorization = ("Basic {0}" -f [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes(":$env:SYSTEM_ACCESSTOKEN")))
    "Content-Type" = "application/json"
}

# Trigger the pipeline with an empty body

$response = Invoke-RestMethod -Uri $url -Method Post -Headers $headers -Body "{}" -Verbose


# Output the response

$response