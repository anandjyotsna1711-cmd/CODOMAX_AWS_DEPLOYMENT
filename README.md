# CloudLaunch — AWS Deployment Project

An original Flask application prepared for deployment on Amazon EC2, with S3 storage, IAM role-based access, network controls, and a GitHub Actions test workflow.

> **Deployment status:** This repository is a deployment-ready implementation. It is not proof of a live AWS deployment. Complete the AWS deployment steps and add genuine screenshots/URLs before describing it as deployed.

## Architecture

- **EC2:** Runs the Flask application using Gunicorn, with Nginx listening on HTTP port 80.
- **S3:** Stores project assets in a private bucket.
- **IAM:** An EC2 instance role grants access only to the project bucket. No access keys are stored in the application.
- **Security Group:** Allows HTTP from the internet and SSH only from your own IP.
- **GitHub Actions:** Runs automated unit tests on pushes and pull requests.

## Run locally (Windows PowerShell)

```powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python -m unittest discover -s tests -v
python app.py
```

Open http://127.0.0.1:8000 and http://127.0.0.1:8000/health.

## AWS deployment guide

### 1. Before creating resources

1. Confirm your AWS account is fully activated and identify your Free plan/credit eligibility.
2. Configure AWS Billing Budgets and alerts. Alerts are notifications, not a hard spending cap.
3. Do not upgrade the account or create resources if the expected cost is unclear.
4. Choose a supported Amazon Linux 2023 EC2 AMI and a micro instance only if the AWS console explicitly shows it is eligible for your account's offer. Pricing and eligibility vary by region and account.

### 2. Create an S3 bucket

Create a globally unique bucket name, for example `cloudlaunch-assets-YOUR_RANDOM_SUFFIX`, in your chosen region. Keep **Block all public access enabled** and leave ACLs disabled.

Upload the static assets:

```powershell
aws s3 sync .\static s3://YOUR_BUCKET_NAME/assets/
```

This command requires AWS CLI credentials with permission to upload. Prefer a dedicated, limited IAM identity for this one-time upload; never use root access keys and never commit credentials. The EC2 role policy below grants the instance scoped access to the bucket.

### 3. Create the EC2 IAM role

1. In IAM, create a role for **AWS service → EC2**.
2. Use `aws/trust-policy-ec2.json` as the trust relationship if creating the role with JSON.
3. Replace `REPLACE_WITH_YOUR_BUCKET_NAME` in `aws/iam-ec2-s3-policy.json`.
4. Attach that policy to the role.
5. Attach the role to the EC2 instance as its IAM instance profile.

The sample policy grants only list, get, and put access to the named bucket. Tighten it further if the application only needs read access.

### 4. Configure the EC2 security group

Inbound rules:
- SSH TCP 22: **My IP only**. Do not use `0.0.0.0/0`.
- HTTP TCP 80: `0.0.0.0/0` so visitors can access the website.
- Do not expose port 8000; Gunicorn listens only on localhost.

Outbound: keep the default outbound rule unless your organisation requires tighter egress controls.

### 5. Launch EC2

1. Launch an eligible Linux instance.
2. Select or create an SSH key pair and securely store the private `.pem` file. Never commit it.
3. Attach the EC2 IAM role.
4. Attach the security group described above.
5. Paste `deploy/ec2-user-data.sh` into **Advanced details → User data** after replacing `YOUR_GITHUB_USERNAME`.
6. Launch only after reviewing the estimated charges and eligibility shown by AWS.

After the instance passes status checks, open `http://YOUR_EC2_PUBLIC_IPV4/`. Check `http://YOUR_EC2_PUBLIC_IPV4/health` for the health response.

### 6. Verify S3 and IAM

From an appropriately authorised session on the EC2 instance, use:

```bash
aws sts get-caller-identity
aws s3 ls s3://YOUR_BUCKET_NAME/
```

The identity should be the EC2 role, not a personal IAM user's access key. Do not paste credentials into commands or source files.

## Cost management and cleanup

- Set AWS Budgets and billing alerts before deployment. Alerts can be delayed and do not automatically stop resources.
- Check the EC2 pricing shown for your selected region, instance type, storage, public IPv4, and data transfer.
- Stop or terminate the EC2 instance when finished. Termination is the safer cleanup choice for a temporary assignment.
- Delete unused EBS volumes and snapshots; stopping an instance does not necessarily stop storage charges.
- Empty and delete the S3 bucket when it is no longer needed.
- Delete unused key pairs, security groups, IAM roles, and instance profiles after checking dependencies.
- Review Bills and Cost Explorer after cleanup. Account closure and mandate cancellation are not substitutes for paying any outstanding invoice.

## Security notes

- Never commit AWS credentials, passwords, `.pem` files, or tokens.
- Use IAM roles for EC2 instead of long-lived access keys.
- Keep S3 Block Public Access enabled for this private asset bucket.
- Restrict SSH to your current IP and remove the SSH rule when no longer needed.
- Use HTTPS via a domain and TLS certificate before handling real user data.

## Project structure

```text
CODOMAX_AWS_DEPLOYMENT/
├── .github/workflows/ci.yml
├── app.py
├── requirements.txt
├── templates/index.html
├── static/css/style.css
├── tests/test_app.py
├── deploy/ec2-user-data.sh
├── aws/iam-ec2-s3-policy.json
├── aws/trust-policy-ec2.json
└── README.md
```

## Submission evidence to add after real deployment

- Public GitHub repository URL.
- Successful GitHub Actions run.
- EC2 instance details with sensitive identifiers hidden.
- Browser screenshot of the live application and `/health`.
- S3 bucket showing uploaded assets (do not expose private data).
- IAM role and security group configuration screenshots.
- Cost/budget configuration screenshot.

Do not claim the application is live until the EC2 URL has been tested successfully.
