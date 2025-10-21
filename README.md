# Amazon Linux Dark CVEs

## Preamble

If you already know all this or just want to skip to the proof then skip down to the [Demo](#Demo Time)

First let's quickly go over how do CVE scanners work at a high level.

1. They build an SBOM, that is basically just a list of software package names & versions that are in the container
2. They compare this list of software package names & versions to a vulnerability database which will tell them for that package name & version, what are the known CVEs
3. They report a list of CVEs that your container is vulnerable to

Pretty simple... Read more about it here https://github.com/chainguard-dev/vulnerability-scanner-support/blob/main/docs/scanning_implementation.md

Let's dig a little bit more into step 2.

Scanners in general build their own Vulnerability database from a variety of security advisories.
Generally they start with a list from NVD or something derived from NVD and cross reference it to the Advisory Feed from the Operating System Distribution that distribution has put in place and they get their Non-OS or language CVEs from Github and GitLab. 

See [Grype Vulnerability Database](https://github.com/anchore/vunnel) for more info on how that works.

Notice how the Operating System Distribution controls their own security feed, that is them effecivlty saying what they are vulnerable to or not....
This essentially means we have to trust these OS Distributions to do the right thing, they could very easily say 'we have no CVEs in any package' and then your scanner will trust it and report 0 CVEs....
The reason it's done this way is it's up to each vendor to describe what packages are and aren't vulnerable on their Operating System. Example is that [CVE-2023-45283](https://nvd.nist.gov/vuln/detail/cve-2023-45283) is a go CVE that only applies for windows.
Chainguard Marked this as a Not impacted, so that we didn't waste our customers time with a false positive for a windows CVE that had no impact on our Linux OS. (Not all Linux distros do this... )
It also allows OS vendors to backport CVE fixes to impacted versions for their customers

## Dark CVEs

Amazon Linux is a bit strange in that it doesn't add CVEs it hasn't fixed to it's security feed. Since Scanners trust the Amazon Linux Security feed for the Amazon Linux OS, that means that scanners are missing real CVEs that exist in the Amazon Linux based container that it is scanning. But don't take my word for it... let's work through an example that you can check/test yourself...

CVE-2025-0167 is a vulnerability in curl, not the most serious one, but I picked it because it's easy to show as an example, and easy for us to test it is actually vulnerable despite what the scanners say (or at told to say by Amazon Linux)
https://nvd.nist.gov/vuln/detail/CVE-2025-0167

Let's scan the latest Amazon Linux 2023 base OS conatiner amazonlinux:2023
(corretto example)

At the time of writing the latest one is `sha256:4f02d5d4500105878af64950f9c46cde3392b907907cb0d23a885c721a26f67d` so I'm going to pin to that so that this example still works in the future... (Unless of course Amazon Linux decides to fix their Security Feed to be more transparent)

```
docker run -it amazonlinux:2023@sha256:4f02d5d4500105878af64950f9c46cde3392b907907cb0d23a885c721a26f67d
bash-5.2# cat /etc/os-release 
NAME="Amazon Linux"
VERSION="2023"
ID="amzn"
ID_LIKE="fedora"
VERSION_ID="2023"
PLATFORM_ID="platform:al2023"
PRETTY_NAME="Amazon Linux 2023.8.20250908"
ANSI_COLOR="0;33"
CPE_NAME="cpe:2.3:o:amazon:amazon_linux:2023"
HOME_URL="https://aws.amazon.com/linux/amazon-linux-2023/"
DOCUMENTATION_URL="https://docs.aws.amazon.com/linux/"
SUPPORT_URL="https://aws.amazon.com/premiumsupport/"
BUG_REPORT_URL="https://github.com/amazonlinux/amazon-linux-2023"
VENDOR_NAME="AWS"
VENDOR_URL="https://aws.amazon.com/"
SUPPORT_END="2029-06-30"

bash-5.2# yum list installed |grep curl
curl-minimal.x86_64                  8.11.1-4.amzn2023.0.1               @System
libcurl-minimal.x86_64               8.11.1-4.amzn2023.0.1               @System
bash-5.2# 
```

Ok here we can see Amazon Linux 2023 comes with curl-minimal version 8.11.1-4

Now if we go back and look at NVD https://nvd.nist.gov/vuln/detail/CVE-2025-0167 we can see that curl 7.76.0 to <8.12.0 is impacted.
In our container we see Amazon Linux is running curl 8.11.1-4 so it should be vulnerable to this CVE right?

Let's scan it...

```
grype amazonlinux:2023@sha256:4f02d5d4500105878af64950f9c46cde3392b907907cb0d23a885c721a26f67d
 ✔ Vulnerability DB                [no update available]  
 ✔ Loaded image                                       amazonlinux:2023@sha256:4f02d5d4500105878af64950f9c46cde3392b907907cb0d23a885c721a26f67d 
 ✔ Parsed image                                                        sha256:1a9d780a867010b48a165096e01dcc51e24fd2a2717645c42c9886f2e2ca32ba 
 ✔ Cataloged contents                                                         5531af234c8f6a6a6c4c8f27d04029e7cffd6a65d9d3753763b52d3cd311e86a 
   ├── ✔ Packages                        [109 packages]  
   ├── ✔ Executables                     [273 executables]  
   ├── ✔ File digests                    [5,005 files]  
   └── ✔ File metadata                   [5,005 locations]  
 ✔ Scanned for vulnerabilities     [0 vulnerability matches]  
   ├── by severity: 0 critical, 0 high, 0 medium, 0 low, 0 negligible
   └── by status:   0 fixed, 0 not-fixed, 0 ignored 
No vulnerabilities found
```

Interesting... no CVEs found.. what's going on? Let's check did the SBOM get created properly and identify this version of curl that should be vulnerable?

```
syft amazonlinux:2023@sha256:4f02d5d4500105878af64950f9c46cde3392b907907cb0d23a885c721a26f67d
 ✔ Loaded image                                       amazonlinux:2023@sha256:4f02d5d4500105878af64950f9c46cde3392b907907cb0d23a885c721a26f67d 
 ✔ Parsed image                                                        sha256:1a9d780a867010b48a165096e01dcc51e24fd2a2717645c42c9886f2e2ca32ba 
 ✔ Cataloged contents                                                         5531af234c8f6a6a6c4c8f27d04029e7cffd6a65d9d3753763b52d3cd311e86a 
   ├── ✔ Packages                        [109 packages]  
   ├── ✔ Executables                     [273 executables]  
   ├── ✔ File metadata                   [5,005 locations]  
   └── ✔ File digests                    [5,005 files]  
NAME                          VERSION                             TYPE      
...   
curl-minimal                  8.11.1-4.amzn2023.0.1               rpm       
... 
```

Ok the version of curl is in there, why isn't the scanner picking it up?

Lets check Amazon Linux Security Center
https://explore.alas.aws.amazon.com/CVE-2025-0167.html

This tells us that curl is pending Fix....

But the scanners don't read this explore page, they read the Amazon Linux specific RSS feed here - https://alas.aws.amazon.com/AL2/alas.rss

And in there, that CVE doesn't exist... So Amazon know that curl 8.11.1 is vulnerable as per https://explore.alas.aws.amazon.com/CVE-2025-0167.html but they don't publish that in their actual feed that scanners consume, effectivily telling scanners that Amazons curl (any version) isn't vulnerable to CVE-2025-0167

Trivy Documentation actually calls this out, they do not report "Unfixed Vulnerabilities" https://trivy.dev/v0.66/docs/coverage/os/amazon/ which is exactly why this curl CVE (and how many more?) are hidden 'dark matter' CVEs in Amazon Linux

## Demo time

Ok but is this version of curl really vulnerable to this CVE? Did Amazon Patch it with thier -4 version? Let's test and find out...


Build and run the Dockerfile in this repo
`docker build -t al2023-curl-cve-test .`

`docker run al2023-curl-cve-test`

Look for the output where it connects to google.com and not www.google.com, and if you see it passing the `Authorization: Basic VEVTVF9VU0VSOlRFU1RfUEFTU1dPUkQ=` header then this is showing it's vulnerable


```
* Connected to google.com (142.250.206.238) port 80
* using HTTP/1.x
* Server auth using Basic with user 'TEST_USER'
> GET / HTTP/1.1
> Host: google.com
> Authorization: Basic VEVTVF9VU0VSOlRFU1RfUEFTU1dPUkQ=
> User-Agent: curl/8.11.1
> Accept: */*
```

