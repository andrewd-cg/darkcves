# The purpose of this Dockerfile is to show that it's possible for Amazon Linux to have false negative CVE results.
# For this particular example, this `curl` CVE was chosen due to easy reproducibility: https://curl.se/docs/CVE-2025-0167.html.
# Grype, Trivy, and Wiz, at the time of this writing (2025-02-27), do not report that this CVE is present in the specified Amazon Linux 2023 sha256 hash.
# This is because Grype, Trivy, and presumably Wiz (it's not open source) only consume the ALAS Security advisories published by Amazon here: https://alas.aws.amazon.com/alas2023.html.
# Amazon does not release an advisory unless they are pushing a fix.
# However, they also maintain https://explore.alas.aws.amazon.com/ where they triage and declare how CVEs affect their lineages.
# The current analysis of that `curl` CVE for Amazon Linux 2023 is "Pending Fix".
# Here is the page for it (note, it may have changed since this writing): https://explore.alas.aws.amazon.com/
#
# docker build -t al2023-curl-cve-test .

# Grabbing the specific point-in-time hash
# Note: this is an arm64-specific hash
FROM amazonlinux:2023@sha256:4f02d5d4500105878af64950f9c46cde3392b907907cb0d23a885c721a26f67d

WORKDIR /app

COPY cve-2025-0167-test.sh /app/cve-2025-0167-test.sh

ENTRYPOINT [ "sh", "/app/cve-2025-0167-test.sh" ]