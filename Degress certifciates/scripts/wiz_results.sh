#!/bin/bash

# Exit on any error
set -e

# Input variables

WIZ_SCAN_OUTPUT=$1
wizVulnerablePkgCRITICAL=$2
wizVulnerablePkgHIGH=$3
wizVulnerablePkgMEDIUM=$4
wizVulnerablePkgLOW=$5
wizVulnerabilitiesCRITICAL=$6
wizVulnerabilitiesHIGH=$7
wizVulnerabilitiesMEDIUM=$8
wizVulnerabilitiesLOW=$9

echo "WIZ_SCAN_OUTPUT : $(WIZ_SCAN_OUTPUT)"

echo "wizVulnerablePkgCRITICAL : $wizVulnerablePkgCRITICAL"
echo "wizVulnerablePkgHIGH : $wizVulnerablePkgHIGH"
echo "wizVulnerablePkgMEDIUM : $wizVulnerablePkgMEDIUM"
echo "wizVulnerablePkgLOW : $wizVulnerablePkgLOW"

echo "wizVulnerabilitiesCRITICAL : $wizVulnerabilitiesCRITICAL"
echo "wizVulnerabilitiesHIGH : $wizVulnerabilitiesHIGH"
echo "wizVulnerabilitiesMEDIUM : $wizVulnerabilitiesMEDIUM"
echo "wizVulnerabilitiesLOW : $wizVulnerabilitiesLOW"

echo "wizVulnerabilitiesLOW : $9"

echo "Report written to ${WIZ_SCAN_OUTPUT}"

          scan1_scanType=$(echo "$WIZ_SCAN_OUTPUT" | grep 'Vulnerable packages:' -A 1 | grep 'Vulnerable' | awk '{print $1}' | tr -d ':')
  
          VulnerablePkgCRITICAL=$(echo "$WIZ_SCAN_OUTPUT" | grep 'Vulnerable packages:' -A 1 | grep 'CRITICAL:' | awk '{print $4}' | tr -d ',')
          VulnerablePkgHIGH=$(echo "$WIZ_SCAN_OUTPUT" | grep 'Vulnerable packages:' -A 1 | grep 'HIGH:' | awk '{print $6}' | tr -d ',')
          VulnerablePkgMEDIUM=$(echo "$WIZ_SCAN_OUTPUT" | grep 'Vulnerable packages:' -A 1 | grep 'MEDIUM:' | awk '{print $8}' | tr -d ',')
          VulnerablePkgLOW=$(echo "$WIZ_SCAN_OUTPUT" | grep 'Vulnerable packages:' -A 1 | grep 'LOW:' | awk '{print $10}' | tr -d ',')
          VulnerablePkgINFORMATIONAL=$(echo "$WIZ_SCAN_OUTPUT" | grep 'Vulnerable packages:' -A 1 | grep 'INFORMATIONAL:' | awk '{print $12}' | tr -d ',')
  
  
          scan2_scanType=$(echo "$WIZ_SCAN_OUTPUT" | grep 'Vulnerabilities:' -A 1 | grep 'Vulnerabilities' | awk '{print $1}' | tr -d ':')
          VulnerabilitiesCRITICAL=$(echo "$WIZ_SCAN_OUTPUT" | grep 'Vulnerabilities:' -A 1 | grep 'CRITICAL:'  | awk '{print $3}' | tr -d ',')
          VulnerabilitiesHIGH=$(echo "$WIZ_SCAN_OUTPUT" | grep 'Vulnerabilities:' -A 1 | grep 'HIGH:' | awk '{print $5}' | tr -d ',')
          VulnerabilitiesMEDIUM=$(echo "$WIZ_SCAN_OUTPUT" | grep 'Vulnerabilities:' -A 1 | grep 'MEDIUM:' | awk '{print $7}' | tr -d ',')
          VulnerabilitiesLOW=$(echo "$WIZ_SCAN_OUTPUT" | grep 'Vulnerabilities:' -A 1 | grep 'LOW:' | awk '{print $9}' | tr -d ',')
          VulnerabilitiesINFORMATIONAL=$(echo "$WIZ_SCAN_OUTPUT" | grep 'Vulnerabilities:' -A 1 | grep 'INFORMATIONAL:' | awk '{print $11}' | tr -d ',')
  
          echo "Vulnerable Packages - CRITICAL: $VulnerablePkgCRITICAL, HIGH: $VulnerablePkgHIGH, MEDIUM: $VulnerablePkgMEDIUM, LOW: $VulnerablePkgLOW, INFORMATIONAL: $VulnerablePkgINFORMATIONAL"
          echo "Vulnerabilities - CRITICAL: $VulnerabilitiesCRITICAL, HIGH: $VulnerabilitiesHIGH, MEDIUM: $VulnerabilitiesMEDIUM, LOW: $VulnerabilitiesLOW, INFORMATIONAL: $VulnerabilitiesINFORMATIONAL"

# Check if scan1 is Vulnerable
if [ "${scan1_scanType}" == "Vulnerable" ]; then
    if [ "${VulnerablePkgCRITICAL}" -le "$wizVulnerablePkgCRITICAL" ] && \
       [ "${VulnerablePkgHIGH}" -le "$wizVulnerablePkgHIGH" ] && \
       [ "${VulnerablePkgMEDIUM}" -le "$wizVulnerablePkgMEDIUM" ] && \
       [ "${VulnerablePkgLOW}" -le "$wizVulnerablePkgLOW" ]; then
        echo "Wiz Vulnerable Pkg Security Scan Passed"
    else
        echo "Wiz Vulnerable Pkg Security Scan FAILED"
        echo "Exit code: 1 - Please check WIZ Portal"
        exit 1
    fi
fi

# Check if scan2 is Vulnerabilities
if [ "${scan2_scanType}" == "Vulnerabilities" ]; then
    if [ "${VulnerabilitiesCRITICAL}" -le "$wizVulnerabilitiesCRITICAL" ] && \
       [ "${VulnerabilitiesHIGH}" -le "$wizVulnerabilitiesHIGH" ] && \
       [ "${VulnerabilitiesMEDIUM}" -le "$wizVulnerabilitiesMEDIUM" ] && \
       [ "${VulnerabilitiesLOW}" -le "$wizVulnerabilitiesLOW" ]; then
        echo "WIZ Vulnerabilities Security Scan Passed"
    else
        echo "WIZ Vulnerabilities Security Scan FAILED"
        echo "Exit code: 1 - Please check WIZ Portal"
        exit 1
    fi
fi