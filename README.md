# Static Website with Signed CloudFront URLs

This project provisions a CloudFront distribution with Terraform and generates signed URLs for secure access to a static website.

---

## Prerequisites

Make sure you have the following installed:

* [Terraform](https://developer.hashicorp.com/terraform/downloads)
* [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) with valid credentials configured
* [Python 3](https://www.python.org/downloads/)

---

## Setup Guide

### 1. Create a CloudFront Key Group and Public Key

First, create a **Public Key** and **Key Group** in CloudFront via the AWS console.
Follow [this AWS tutorial](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-trusted-signers.html#:~:text=To%20upload%20the%20public%20key,Choose%20Create%20public%20key.).

---

### 2. Configure Terraform

Create a `terraform.tfvars` file in the project root with the CloudFront Key Group ID you just created:

```hcl
key_group_cloudfront = "<key group ID>"
```

Alternatively, you can pass this variable directly when running Terraform.

Initialize and apply the Terraform configuration:

```bash
terraform init
terraform apply -var-file="terraform.tfvars"
```

---

### 3. Generate a Signed URL
To sign our cloudfront URL and be able to access the putzplan, we first go into the url-signer directory

```bash
cd url-signer
```

#### a) Add Environment Variables

Create a `.env` file in the url-signer directory to reference your key created in the previous steps and the cloudfront distribution:

```bash
PRIVATE_KEY_PATH="<path to private key file>"
KEY_PAIR_ID="<key pair ID>"
RESOURCE_URL="https://<your-cloudfront-domain>/index.html"
```

#### b) Install Python Dependencies

```bash
pip install -r requirements.txt
```

#### c) Run the Signer Script

```bash
python signer.py
```

This will output a **signed URL** that allows access to your static website.

---

## Remarks

* **CORS:** CORS is disabled on the API Gateway to avoid circular dependencies with CloudFront. Since requests are authorized via CloudFront, this is not strictly required.

  * For extra security, you may manually add the CloudFront domain to the list of allowed CORS origins in the API Gateway console.

