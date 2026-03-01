# tunijob-devops

> Infrastructure repository for [tunijob](https://github.com/YOUR_USERNAME/tunijob) — a Django recruitment platform.

## Repository Structure

```
tunijob-devops/
├── terraform/               # EC2 provisioning
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
├── ansible/                 # Server configuration
│   ├── playbook.yml
│   ├── inventory.ini.example
│   ├── vars/main.yml        # ← edit your settings here
│   └── roles/
│       ├── system/          # apt packages, UFW firewall, app user
│       ├── nginx/           # Nginx reverse proxy
│       └── django/          # git clone, venv, migrations, gunicorn
└── bootstrap.sh             # Local one-shot provisioner
```

The app repo (tunijob) additionally contains:
```
tunijob/.github/workflows/deploy.yml   # CD pipeline — auto-deploys on push to main
```

---

## First-time Setup

### Prerequisites
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html) configured (`aws configure`)
- [Terraform](https://developer.hashicorp.com/terraform/install) ≥ 1.5
- [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/) ≥ 2.14
- An SSH key pair at `~/.ssh/id_rsa` / `~/.ssh/id_rsa.pub`

### 1. Clone this repo

```bash
git clone https://github.com/YOUR_USERNAME/tunijob-devops.git
cd tunijob-devops
```

### 2. Configure Terraform

```bash
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
# Edit terraform/terraform.tfvars — set your IP and key path
```

### 3. Configure Ansible variables

```bash
# Edit ansible/vars/main.yml
# At minimum, change: app_repo, django_secret_key
```

### 4. Run bootstrap (Terraform + Ansible in one command)

```bash
chmod +x bootstrap.sh
./bootstrap.sh
```

This will:
1. Run `terraform apply` → creates EC2, security group, key pair
2. Write `ansible/inventory.ini` with the EC2's public IP
3. Wait for SSH to become available
4. Run `ansible-playbook` → installs nginx, gunicorn, clones the app, runs migrations

Your app will be live at: `http://<EC2_PUBLIC_IP>`

---

## GitHub Actions CD (Continuous Deployment)

After the first-time setup, every push to `main` in the **tunijob** repo will automatically:
- `git pull` on the server
- Re-run `pip install`, `migrate`, `collectstatic`
- Restart Gunicorn

**Required GitHub repository secrets** (set in tunijob repo → Settings → Secrets):

| Secret | Value |
|---|---|
| `EC2_HOST` | EC2 public IP from `terraform output instance_public_ip` |
| `EC2_SSH_PRIVATE_KEY` | Contents of `~/.ssh/id_rsa` |

---

## Re-running Ansible Only

If the server already exists and you only want to reconfigure it:

```bash
ansible-playbook -i ansible/inventory.ini ansible/playbook.yml
```

## Destroying Infrastructure

```bash
cd terraform
terraform destroy
```
