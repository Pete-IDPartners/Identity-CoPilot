# Legacy Insurance Claims System — Access Control Extraction
## Source: Database stored procedures and business analyst notes

---

## Business Analyst Notes (from migration planning session)

The claims system has been running since 2008 and the access control is mostly handled through stored procedures and database roles. Here's what we've mapped out so far:

### Claims Processing
- Claims adjusters can only view and work on claims assigned to them. The assignment is done by the team lead.
- Senior adjusters (Grade 3 and above) can handle claims up to $500,000. Junior adjusters (Grade 1-2) are limited to claims under $50,000.
- Any claim over $100,000 requires a second adjuster to review and approve the assessment before it can be settled.
- Claims related to bodily injury or death are automatically escalated to the Special Investigations Unit (SIU) regardless of amount.
- Adjusters cannot process claims where the policyholder is a family member (conflict of interest check — matched on surname and address, which is honestly pretty crude).

### Approvals and Settlements
- Team leads can approve settlements up to $250,000 without further escalation.
- Regional managers must approve any settlement between $250,000 and $1,000,000.
- Settlements over $1,000,000 require VP-level approval plus board notification.
- Once a claim is settled, it becomes read-only. Nobody except the legal team can reopen a settled claim.

### Data Access
- Customer service reps can look up claim status and basic policy info but can't see the adjuster's notes, investigation details, or settlement amounts.
- The fraud investigation team can access any claim regardless of assignment, but their access is logged separately and reviewed weekly by the CISO.
- External auditors get read-only access to claims data but personal information (SSN, medical records) is redacted. They access through a separate reporting database that's refreshed nightly.
- Actuaries can run aggregate queries on claims data for statistical analysis but cannot access individual claim records.

---

## Key Stored Procedures (relevant excerpts)

```sql
-- sp_ViewClaim: Main claim viewing procedure
-- Checks: user must be assigned adjuster, team lead of assigned adjuster,
--         member of SIU, or have ViewAllClaims permission
CREATE PROCEDURE sp_ViewClaim
    @ClaimID INT,
    @UserID INT
AS
BEGIN
    -- Check if user has any access to this claim
    IF NOT EXISTS (
        SELECT 1 FROM ClaimAssignments WHERE ClaimID = @ClaimID AND AdjusterID = @UserID
        UNION
        SELECT 1 FROM TeamMembers tm
            JOIN ClaimAssignments ca ON tm.TeamLeadID = @UserID AND tm.AdjusterID = ca.AdjusterID AND ca.ClaimID = @ClaimID
        UNION
        SELECT 1 FROM UserRoles WHERE UserID = @UserID AND RoleID IN ('SIU', 'FRAUD_TEAM')
        UNION
        SELECT 1 FROM UserPermissions WHERE UserID = @UserID AND PermissionID = 'ViewAllClaims'
    )
    BEGIN
        RAISERROR('Access denied', 16, 1)
        RETURN
    END
    -- ... return claim data
END

-- sp_SettleClaim: Settlement processing
-- Enforces dollar-amount authorization levels
CREATE PROCEDURE sp_SettleClaim
    @ClaimID INT,
    @UserID INT,
    @SettlementAmount DECIMAL(18,2),
    @ApproverID INT = NULL
AS
BEGIN
    -- Check user is assigned adjuster
    IF NOT EXISTS (SELECT 1 FROM ClaimAssignments WHERE ClaimID = @ClaimID AND AdjusterID = @UserID)
    BEGIN
        RAISERROR('Only assigned adjuster can settle', 16, 1)
        RETURN
    END

    -- Check claim is not already settled
    IF EXISTS (SELECT 1 FROM Claims WHERE ClaimID = @ClaimID AND Status = 'Settled')
    BEGIN
        RAISERROR('Claim already settled', 16, 1)
        RETURN
    END

    -- Check grade-based limits
    DECLARE @UserGrade INT
    SELECT @UserGrade = Grade FROM Adjusters WHERE AdjusterID = @UserID

    IF @UserGrade <= 2 AND @SettlementAmount >= 50000
    BEGIN
        RAISERROR('Junior adjusters limited to claims under $50,000', 16, 1)
        RETURN
    END

    IF @UserGrade >= 3 AND @SettlementAmount >= 500000
    BEGIN
        RAISERROR('Claim amount exceeds adjuster authority', 16, 1)
        RETURN
    END

    -- Claims over $100K need secondary review
    IF @SettlementAmount >= 100000
    BEGIN
        IF @ApproverID IS NULL
        BEGIN
            RAISERROR('Claims over $100,000 require secondary review', 16, 1)
            RETURN
        END
        -- Verify approver is a different adjuster with sufficient grade
        IF @ApproverID = @UserID
        BEGIN
            RAISERROR('Approver must be different from settling adjuster', 16, 1)
            RETURN
        END
    END

    -- ... process settlement
END

-- sp_ReopenClaim: Only legal team can reopen
CREATE PROCEDURE sp_ReopenClaim
    @ClaimID INT,
    @UserID INT,
    @Reason NVARCHAR(500)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM UserRoles WHERE UserID = @UserID AND RoleID = 'LEGAL')
    BEGIN
        RAISERROR('Only legal team can reopen settled claims', 16, 1)
        RETURN
    END
    -- ... reopen logic
END
```

---

## Known Issues / Tech Debt
- The "family member" conflict check is fragile — it only matches surname + address, missing cases where family members have different surnames or addresses
- There's no time-based access restriction; adjusters can work on claims 24/7 which makes it hard to detect unauthorized after-hours access
- The external auditor redaction is done at the reporting database level, not in the application — if someone gets direct DB access, the PII is exposed
- Actuaries technically can access individual records through ad-hoc SQL if they have database credentials, even though the app restricts them to aggregate views
