# State and professional conduct

!!! danger "Sith rule"
    Never delete or manipulate state, remove managed HCL, bypass locks or approve an unread plan to solve an error. Unauthorized actions can cause serious incidents and disciplinary consequences.

- Confirm cloud account/project, region, working directory and backend.
- Preserve state and configuration before authorized migrations.
- Read plans; stop on unexpected additions, replacements or deletions.
- Keep credentials, private keys, state and plan files out of Git and documentation.
- Authentication is not authorization. Use approved identities and scoped permissions.
- Remote state does not eliminate the need for protected recovery copies and version history.

AWS students: [migration runbook](aws/class5.md). GCP students: [source map](gcp/index.md).
