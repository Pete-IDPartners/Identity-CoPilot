# Slack Thread: #project-atlas-permissions
## Channel: #project-atlas-permissions
## Date: 2026-02-28 through 2026-03-01

---

**@jenny.chen** (Product Manager) — Feb 28, 10:14 AM
Hey team, we need to figure out the permissions model for the new document management system. Here's what I'm thinking for the basics:
- Document owners should have full control (read, edit, share, delete)
- People a doc is shared with should be able to read it, and maybe edit if the owner gives them edit access
- We probably need some kind of "workspace admin" who can manage everything

**@raj.patel** (Engineering Lead) — Feb 28, 10:22 AM
Makes sense. What about folders? Should folder permissions cascade down to documents inside them?

**@jenny.chen** — Feb 28, 10:25 AM
Yeah I think so. If you have access to a folder you should have access to everything in it. But a document owner should be able to restrict access to a specific doc even if the folder is shared more broadly.

**@raj.patel** — Feb 28, 10:31 AM
So document-level permissions override folder-level? That could get confusing but OK

**@sarah.kim** (Security) — Feb 28, 10:45 AM
Few security things:
1. Documents marked as "confidential" should only be accessible to people with security clearance level 2 or above
2. We need to prevent users from sharing confidential docs outside the organization
3. All document access should be logged for compliance
4. Documents in the "Legal" workspace can only be accessed by members of the Legal department

**@jenny.chen** — Feb 28, 10:52 AM
Agreed on all of that. Also:
- Users should be able to create documents in any workspace they're a member of
- Guests (external collaborators) can view shared docs but can't create new ones or delete anything
- We need version history — anyone with edit access should be able to see version history and restore previous versions

**@mike.torres** (Engineering) — Feb 28, 11:05 AM
what about templates? We have a templates library that everyone should be able to use but only designated template managers should be able to create/modify templates

**@jenny.chen** — Feb 28, 11:08 AM
good call. yes exactly that ^^

**@sarah.kim** — Feb 28, 11:30 AM
One more thing — we should have an "archive" state for documents. Archived docs should be read-only for everyone, even the original owner. Only workspace admins should be able to archive/unarchive.

**@raj.patel** — Feb 28, 11:35 AM
What if the owner wants to archive their own doc?

**@sarah.kim** — Feb 28, 11:38 AM
Hmm good question. Let me think about that...

**@jenny.chen** — Feb 28, 11:40 AM
I'd say let owners archive their own docs but only admins can unarchive? That way docs don't get stuck

**@sarah.kim** — Feb 28, 11:42 AM
works for me

**@raj.patel** — Feb 28, 2:15 PM
Oh one thing — we need to handle the case where someone leaves the org. Their documents should automatically transfer to their manager. And their shared links should keep working for existing collaborators.

**@jenny.chen** — Feb 28, 2:20 PM
yes definitely. and their personal workspace should become read-only until the manager decides what to do with it

**@mike.torres** — Mar 1, 9:05 AM
btw do we want any kind of watermarking or download restrictions on confidential docs?

**@sarah.kim** — Mar 1, 9:12 AM
Yes — confidential documents should not be downloadable. View only in the browser. We might add watermarking later but let's not scope that now.

**@jenny.chen** — Mar 1, 9:15 AM
agreed, let's keep it simple for v1

**@raj.patel** — Mar 1, 9:30 AM
one more edge case: what about docs in a shared folder where someone removes folder access but the person has a direct share link to a doc inside? should the direct share still work?

**@sarah.kim** — Mar 1, 9:35 AM
I'd say yes, direct document shares should take precedence over folder-level removals. The only way to revoke access should be to explicitly remove the document-level share.

**@jenny.chen** — Mar 1, 9:38 AM
+1
