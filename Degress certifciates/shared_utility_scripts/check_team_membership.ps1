# Setup parameters being passed to this script
param (
    [string]$organization,
    [string]$projectId,
    [string]$deploymentTeamId,
    [string]$pat,
    [string]$userEmail

)

# Convert the PAT (Personal Access Token) to Base64
$base64Pat = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes(":$pat"))

# Construct the URL for the team members API
$teamMembersUrl = "https://vsaex.dev.azure.com/$organization/_apis/GroupEntitlements/$deploymentTeamId/members?api-version=7.1"

# Set up the headers for the REST API call
$headers = @{
    Authorization = "Basic $base64Pat"
}

# Make the REST API call to get the team members
$response = Invoke-RestMethod -Uri $teamMembersUrl -Headers $headers

# Initialize the variable to track if the user is a member of the team
$isMember = $false

# Iterate through the list of ADO team members
foreach ($member in $response.members) {
    Write-Host "Checking member: $($member.user.mailAddress)"
    
    # Check if the current member's email matches the provided user email
    if ($member.user.mailAddress -eq $userEmail) {
        $isMember = $true

        Write-Host "User $userEmail is a member of the team"
        Write-Host "isMember = $isMember"
        break

    }
}

# Set the pipeline variable based on whether the user is a team member
if ($isMember) {
    $userIsMemberOfTeam = "True"
    Write-Host "##vso[task.setvariable variable=userIsMemberOfTeam]True"
} else {
    $userIsMemberOfTeam = "False"
    Write-Host "##vso[task.setvariable variable=userIsMemberOfTeam]False"
    
    # Exit with a failing exit code and a message
    Write-Error "The user doesn't have proper permissions."
    exit 1
}