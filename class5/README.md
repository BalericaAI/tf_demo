# Prereqs 

Today there are several prereqs for class. There is a script that will automatically check these. If your computer doesn't pass these checks then you can't use Terraform today. 

## Script 

**For Windows users:** You should run Git Bash as an administrator. 

Run this command: 
```bash
curl https://raw.githubusercontent.com/aaron-dm-mcdonald/class8-notes/refs/heads/main/terraform/terraform-basics/assets/check.sh | bash
```

If you get a revocation error, run this instead:
```bash
curl --ssl-no-revoke https://raw.githubusercontent.com/aaron-dm-mcdonald/class8-notes/refs/heads/main/terraform/terraform-basics/assets/check.sh | bash
```

## What the script does

The script checks the following: 
- AWS CLI installed, configured and authenticated 
- Terraform binary is installed and up to date
- TheoWAF folder present at `~/Documents/TheoWAF/class8/SEIR_Foundations/AWS/Terraform`
- Creates a .gitignore file

It will create the TheoWAF folder structure if needed and will download a .gitignore file configured for Terraform projects.