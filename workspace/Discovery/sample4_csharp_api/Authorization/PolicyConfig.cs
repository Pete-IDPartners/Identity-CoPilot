using Microsoft.AspNetCore.Authorization;

namespace BankingApi.Authorization;

public static class PolicyConfig
{
    public static void ConfigureAuthorizationPolicies(AuthorizationOptions options)
    {
        // Teller or any role above in the hierarchy
        options.AddPolicy("TellerOrAbove", policy =>
            policy.RequireRole("Teller", "RelationshipManager", "BranchManager", "ComplianceOfficer", "SeniorComplianceOfficer", "ChiefComplianceOfficer"));

        // Compliance team members at any level
        options.AddPolicy("ComplianceTeam", policy =>
            policy.RequireRole("ComplianceOfficer", "SeniorComplianceOfficer", "ChiefComplianceOfficer"));

        // Audit access - compliance team plus external auditors
        options.AddPolicy("AuditAccess", policy =>
            policy.RequireRole("ComplianceOfficer", "SeniorComplianceOfficer", "ChiefComplianceOfficer", "ExternalAuditor"));

        // Wire transfer - must have completed wire transfer enrollment
        options.AddPolicy("WireTransferEnabled", policy =>
        {
            policy.RequireAuthenticatedUser();
            policy.RequireClaim("wire_transfer_enabled", "true");
        });

        // IP restriction for admin operations - only from internal network
        options.AddPolicy("InternalNetworkOnly", policy =>
        {
            policy.RequireAuthenticatedUser();
            policy.AddRequirements(new InternalNetworkRequirement());
        });
    }
}
