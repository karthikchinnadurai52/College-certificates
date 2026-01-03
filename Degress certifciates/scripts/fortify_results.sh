#!/bin/bash

# Exit on any error
set -e

# Input variables
FORTIFY_CLIENTID=$1
FORTIFY_CLIENTSECRET=$2
RELEASEID=$3
aurl=$4
staticBaselineCritical=$5
staticBaselineHigh=$6
staticBaselineLow=$7
staticBaselineMedium=$8
debrickedBaselineCritical=$9
debrickedBaselineHigh=${10}
debrickedBaselineLow=${11}
debrickedBaselineMedium=${12}


# Authenticate to Fortify and get bearer token
# authUri='https://api.ams.fortify.com/oauth/token'
authUri="${aurl}oauth/token"
echo "authUri : ${authUri} -----"
authBody="grant_type=client_credentials&scope=api-tenant&client_id=${FORTIFY_CLIENTID}&client_secret=${FORTIFY_CLIENTSECRET}"

echo "Authenticating to Fortify..."
authResponse=$(curl -s -X POST -d "${authBody}" -H "Content-Type: application/x-www-form-urlencoded" "${authUri}")
authToken=$(echo "${authResponse}" | jq -r '.access_token')

if [ -z "$authToken" ] || [ "$authToken" == "null" ]; then
  echo "Error: Failed to retrieve authentication token."
  echo "Response: ${authResponse}"
  exit 1
fi

echo "Authentication successful. Token: ${authToken}"

#New Add

checkScanStatus() {
  scanStatus=$(curl -s -X GET -H "Authorization: Bearer ${authToken}" -H "Accept: application/json" "https://api.ams.fortify.com/api/v3/releases/${RELEASEID}/scans?orderByDirection=DESC")
  echo "${scanStatus}"
}


# Wait until the scan is completed
waitForScanCompletion() {
  while true; do
    echo "Checking scan status..."
    scanStatus=$(checkScanStatus)
    if [ "$(echo "${scanStatus}" | jq -r '.items[0].analysisStatusType')" == "Completed" ] && [ "$(echo "${scanStatus}" | jq -r '.items[1].analysisStatusType')" == "Completed" ]; then
      echo "Scan completed successfully."
      break
    elif [ "$(echo "${scanStatus}" | jq -r '.items[0].analysisStatusType')" == "Canceled" ] || [ "$(echo "${scanStatus}" | jq -r '.items[1].analysisStatusType')" == "Canceled" ]; then
      echo "Scan was canceled."
      exit 1
    else
      echo "Scan still in progress. Waiting..."
      sleep 120  # Wait for 1 minute before checking again
    fi
  done
}

# Call function to wait for scan completion
waitForScanCompletion


echo "Get scan results."
# Get scan results
getScanIDsURI="https://api.ams.fortify.com/api/v3/releases/${RELEASEID}/scans?orderByDirection=DESC"
response=$(curl -s -X GET -H "Authorization: Bearer ${authToken}" -H "Accept: application/json" "${getScanIDsURI}")

# Ensure response contains scan items
if echo "${response}" | jq -e '.items' > /dev/null; then
  scans=$(echo "${response}" | jq -r '.items | map(select(.scanType == "OpenSource" or .scanType == "Static")) | .[:2]')
else
  echo "Error: Failed to retrieve scans or no scans available."
  echo "Response: ${response}"
  exit 1
fi

echo "Scan results retrieved successfully."

# Process the scan results and create an HTML report
scan1=$(echo "${scans}" | jq -r '.[0]')
scan2=$(echo "${scans}" | jq -r '.[1]')

scan1_report=$(echo "${scan1}" | jq -r '"Scan ID: \(.scanId)\nScan Type: \(.scanType)\nAnalysis Status: \(.analysisStatusType)\nTotal Issues: \(.totalIssues)\nCritical Issues: \(.issueCountCritical)\nHigh Issues: \(.issueCountHigh)\nMedium Issues: \(.issueCountMedium)\nLow Issues: \(.issueCountLow)\nStar Rating: \(.starRating)"')
scan2_report=$(echo "${scan2}" | jq -r '"Scan ID: \(.scanId)\nScan Type: \(.scanType)\nAnalysis Status: \(.analysisStatusType)\nTotal Issues: \(.totalIssues)\nCritical Issues: \(.issueCountCritical)\nHigh Issues: \(.issueCountHigh)\nMedium Issues: \(.issueCountMedium)\nLow Issues: \(.issueCountLow)\nStar Rating: \(.starRating)"')

html_report="<html><body><h1>Fortify Scan Report</h1><h2>Scan 1</h2><pre>${scan1_report}</pre><h2>Scan 2</h2><pre>${scan2_report}</pre></body></html>"

# Write the HTML report to a file
report_file="fortify_report.html"
echo "${html_report}" > "${report_file}"

echo "Report written to ${report_file}"

echo "Compare the Scanning result with Baseline"

echo "Baseline Value Set By Security team"
echo "debrickedBaselineCritical :${debrickedBaselineCritical}"
echo "debrickedBaselineHigh :${debrickedBaselineHigh}"
echo "debrickedBaselineMedium :${debrickedBaselineMedium}"
echo "debrickedBaselineLow :${debrickedBaselineLow}"

echo "staticBaselineCritical :${staticBaselineCritical}"
echo "staticBaselineHigh :${staticBaselineHigh}"
echo "staticBaselineMedium :${staticBaselineMedium}"
echo "staticBaselineLow :${staticBaselineLow}"




# Extract scan1 values
scan1_scanType=$(echo "${scan1}" | jq -r '.scanType')
scan1_issueCountCritical=$(echo "${scan1}" | jq -r '.issueCountCritical')
scan1_issueCountHigh=$(echo "${scan1}" | jq -r '.issueCountHigh')
scan1_issueCountMedium=$(echo "${scan1}" | jq -r '.issueCountMedium')
scan1_issueCountLow=$(echo "${scan1}" | jq -r '.issueCountLow')

# Extract scan2 values
scan2_scanType=$(echo "${scan2}" | jq -r '.scanType')
scan2_issueCountCritical=$(echo "${scan2}" | jq -r '.issueCountCritical')
scan2_issueCountHigh=$(echo "${scan2}" | jq -r '.issueCountHigh')
scan2_issueCountMedium=$(echo "${scan2}" | jq -r '.issueCountMedium')
scan2_issueCountLow=$(echo "${scan2}" | jq -r '.issueCountLow')



# Check if scan1 is OpenSource
if [ "${scan1_scanType}" == "OpenSource" ]; then
    if [ "${scan1_issueCountCritical}" -le "$debrickedBaselineCritical" ] && \
       [ "${scan1_issueCountHigh}" -le "$debrickedBaselineHigh" ] && \
       [ "${scan1_issueCountMedium}" -le "$debrickedBaselineMedium" ] && \
       [ "${scan1_issueCountLow}" -le "$debrickedBaselineLow" ]; then
        echo "Debricked Dependency Security Scan Passed"
    else
        echo "Debricked Dependency Security Scan FAILED"
        echo "Exit code: 1 - Please check Fortify Portal"
        exit 1
    fi
fi

# Check if scan2 is Static
if [ "${scan2_scanType}" == "Static" ]; then
    if [ "${scan2_issueCountCritical}" -le "$staticBaselineCritical" ] && \
       [ "${scan2_issueCountHigh}" -le "$staticBaselineHigh" ] && \
       [ "${scan2_issueCountMedium}" -le "$staticBaselineMedium" ] && \
       [ "${scan2_issueCountLow}" -le "$staticBaselineLow" ]; then
        echo "Static Code Analysis Security Scan Passed"
    else
        echo "Static Code Analysis Security Scan FAILED"
        echo "Exit code: 1 - Please check Fortify Portal"
        exit 1
    fi
fi