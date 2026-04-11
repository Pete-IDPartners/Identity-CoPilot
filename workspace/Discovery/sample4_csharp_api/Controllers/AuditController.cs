using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace BankingApi.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Policy = "AuditAccess")]
public class AuditController : ControllerBase
{
    private readonly IAuditService _auditService;

    public AuditController(IAuditService auditService)
    {
        _auditService = auditService;
    }

    // Compliance and audit team can view all audit logs
    [HttpGet("logs")]
    public async Task<IActionResult> GetAuditLogs([FromQuery] AuditLogQuery query)
    {
        var logs = await _auditService.QueryLogs(query);
        return Ok(logs);
    }

    // Only senior compliance officers can export audit data
    [HttpGet("export")]
    [Authorize(Roles = "SeniorComplianceOfficer")]
    public async Task<IActionResult> ExportAuditData([FromQuery] DateRange range)
    {
        // Export is limited to 1 year of data at a time
        if ((range.End - range.Start).TotalDays > 365)
            return BadRequest("Export is limited to 1 year of data per request");

        var export = await _auditService.Export(range);
        return File(export, "application/zip", "audit_export.zip");
    }

    // Compliance officers can annotate audit entries with investigation notes
    [HttpPost("logs/{logId}/annotate")]
    [Authorize(Policy = "ComplianceTeam")]
    public async Task<IActionResult> AnnotateLog(string logId, [FromBody] AnnotationRequest request)
    {
        await _auditService.AddAnnotation(logId, request.Note, User.FindFirst("sub")?.Value);
        return Ok();
    }

    // Only the Chief Compliance Officer can purge audit logs (regulatory hold expired)
    [HttpDelete("logs/purge")]
    [Authorize(Roles = "ChiefComplianceOfficer")]
    public async Task<IActionResult> PurgeAuditLogs([FromBody] PurgeRequest request)
    {
        // Cannot purge logs less than 7 years old (regulatory requirement)
        if (request.OlderThan < DateTime.UtcNow.AddYears(-7))
            return BadRequest("Cannot purge audit logs less than 7 years old");

        // Requires a regulatory reference number
        if (string.IsNullOrEmpty(request.RegulatoryReference))
            return BadRequest("Regulatory reference number is required for audit log purging");

        await _auditService.PurgeLogs(request.OlderThan, request.RegulatoryReference);
        return Ok();
    }
}
