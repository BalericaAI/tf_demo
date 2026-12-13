# Publish the portal

Copy the contents of this package into the existing tf_demo repository root without overwriting unrelated files. Review the public repository for credentials first; filenames suggesting private keys and service account keys were observed and are deliberately excluded from this package. If real, revoke/rotate them and follow incident response before publication. Never copy raw repository content into docs.

Local preview (Python 3.12 recommended):

```bash
python -m venv .venv
# macOS/Linux/Git Bash: source .venv/bin/activate
# PowerShell: .venv\Scripts\Activate.ps1
python -m pip install -r requirements-docs.txt
mkdocs build --strict
mkdocs serve
```

Open http://127.0.0.1:8000/tf_demo/ (or the URL printed by MkDocs).

Create a review branch, stage only docs, mkdocs.yml, requirements-docs.txt, PAGES-SETUP.md and .github/workflows/docs.yml. Review staged diff, commit and push. Merge after approval. In GitHub repository Settings > Pages > Build and deployment, choose GitHub Actions. In Actions run Publish Terraform documentation manually if necessary. Expected URL: https://balericaai.github.io/tf_demo/ . The workflow deploys only the generated site directory, not the repository. No Terraform is executed. Do not publish until the security review is complete. Review action versions and pin audited SHAs for production.
