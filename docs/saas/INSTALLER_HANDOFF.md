# Installer trial handoff

This is the operator workflow for the SaaS pilot branch once approved and running in a verified environment. It is not a launch approval. Use fictitious data until the release gates below pass.

1. Open **Platform console → Onboard a company**. Enter the installer’s name and the owner’s name, username and work email. Select the agreed plan, set a 14-day trial and a storage allowance, then create the company.
2. Give the owner the correct environment’s sign-in URL and the individually issued temporary credential through a private channel; never put credentials in a quote link, shared checklist or group chat. Verify that the owner can set a replacement password before handoff.
3. The owner opens **Company settings** in their own workspace. Enter the trading name, logo URL, contact details and footer, then review bank accounts, terms and quote defaults. Use a sample 6 kW manual quotation to verify the logo, prices and customer contact details on the rendered document. Confirm the company scope on its first invoice as well.
4. For additional staff, use **Platform console → Companies → Add staff** on the correct row. Add individual logins and select the least-privileged role they need. Confirm that each account opens only its own company. The owner counts toward the seat limit.
5. Keep staff login and customer links separate. A customer-facing Smart Quote link for an independent company is not cleared for the pilot yet. Do not use Sunchaser Energy’s own public Smart Quote link for another installer.

## Before handoff to any paying client

- Run the staging rehearsal in docs/ops/STAGING_REHEARSAL_RUNBOOK.md and verify backups and recovery on the supported deployment. Keep test and live credentials separate.
- Verify two sample installers with different logos, terms, prices, contact details and bank accounts. Check independent owner/staff sign-ins, quote and invoice output, and that the workspaces are isolated.
- Provide and verify a company-scoped Smart Quote link and price book if selling the public configurable Smart Quote advertised on the sales page. The draft currently provides the manual quotation flow; it does not establish that the public quote builder works for an independent installer.
- Set up and verify the actual commercial plans and limits before charging. The marketing plan names, monthly quote caps and public features are not automatically applied by the current pilot invitation.
