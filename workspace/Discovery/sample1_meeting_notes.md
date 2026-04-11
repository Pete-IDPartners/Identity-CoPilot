# Access Control Discussion — Project Phoenix
## Meeting Notes, 2026-02-15
## Attendees: Sarah (Product), James (Security), Priya (Engineering)

### Account Access
Sarah explained that regular customers should be able to see their own accounts and transaction history, but not anyone else's. James agreed but added that we need to make sure closed accounts are completely locked down — no access at all, not even read-only. Priya asked about joint accounts and Sarah said for now, both account holders should have full access to the joint account.

### Staff Access
James was firm that branch staff should be able to look up any customer's accounts, but only during business hours (9am to 5pm). After hours, only the on-call supervisor should have access. Sarah mentioned that call center agents should have the same access as branch staff but she wasn't sure if they should be able to see transaction details or just account summaries.

### Transfers and Payments
We agreed that customers can make transfers between their own accounts without any limits. Transfers to third parties need to be capped — Sarah suggested $5,000 per transaction and $20,000 daily. James wants an additional rule that any transfer over $10,000 to an international account should be flagged and require manager approval. Priya noted that we should block all transactions from accounts that have been flagged for fraud review.

### Admin and Compliance
James said compliance officers need to be able to view any account and freeze accounts when needed. System administrators should have full access to everything but all their actions need to be logged. Sarah asked if we need a "break glass" emergency access procedure and James said yes, but we can work out the details later.

### API Access
Priya brought up that third-party apps connecting via API should only get access to what the customer has explicitly authorized via OAuth scopes. API rate limits should apply — 100 requests per minute for standard integrations, 1000 for premium partners.
