using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace BankingApi.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class TransactionsController : ControllerBase
{
    private readonly ITransactionService _txnService;
    private readonly IAccountService _accountService;
    private readonly IFraudService _fraudService;

    public TransactionsController(
        ITransactionService txnService,
        IAccountService accountService,
        IFraudService fraudService)
    {
        _txnService = txnService;
        _accountService = accountService;
        _fraudService = fraudService;
    }

    // Account owners can view their own transaction history
    [HttpGet("account/{accountId}")]
    public async Task<IActionResult> GetTransactions(string accountId)
    {
        var account = await _accountService.GetAccount(accountId);
        if (account == null) return NotFound();

        var userId = User.FindFirst("sub")?.Value;
        var isOwner = account.OwnerId == userId;
        var isStaff = User.IsInRole("Teller") || User.IsInRole("RelationshipManager") || User.IsInRole("BranchManager");

        if (!isOwner && !isStaff)
            return Forbid();

        var transactions = await _txnService.GetTransactions(accountId);
        return Ok(transactions);
    }

    // Internal transfers between own accounts - no limits
    [HttpPost("transfer/internal")]
    public async Task<IActionResult> InternalTransfer([FromBody] InternalTransferRequest request)
    {
        var userId = User.FindFirst("sub")?.Value;
        var sourceAccount = await _accountService.GetAccount(request.SourceAccountId);
        var destAccount = await _accountService.GetAccount(request.DestinationAccountId);

        // Both accounts must belong to the user
        if (sourceAccount?.OwnerId != userId || destAccount?.OwnerId != userId)
            return Forbid();

        // Cannot transfer from frozen accounts
        if (sourceAccount.IsFrozen)
            return BadRequest("Source account is frozen");

        await _txnService.Transfer(request.SourceAccountId, request.DestinationAccountId, request.Amount);
        return Ok();
    }

    // External transfers - subject to limits and fraud checks
    [HttpPost("transfer/external")]
    public async Task<IActionResult> ExternalTransfer([FromBody] ExternalTransferRequest request)
    {
        var userId = User.FindFirst("sub")?.Value;
        var sourceAccount = await _accountService.GetAccount(request.SourceAccountId);

        if (sourceAccount?.OwnerId != userId)
            return Forbid();

        if (sourceAccount.IsFrozen)
            return BadRequest("Source account is frozen");

        // Per-transaction limit: $25,000
        if (request.Amount > 25_000)
            return BadRequest("External transfers are limited to $25,000 per transaction");

        // Daily limit check: $100,000
        var dailyTotal = await _txnService.GetDailyExternalTotal(userId);
        if (dailyTotal + request.Amount > 100_000)
            return BadRequest("Daily external transfer limit of $100,000 would be exceeded");

        // Fraud screening
        var fraudResult = await _fraudService.ScreenTransaction(request);
        if (fraudResult.IsBlocked)
            return BadRequest("Transaction blocked by fraud screening");

        // Transfers over $10,000 require additional verification (CTR reporting)
        if (request.Amount > 10_000 && !request.AdditionalVerificationProvided)
            return BadRequest("Transfers over $10,000 require additional verification");

        await _txnService.ExternalTransfer(request);
        return Ok();
    }

    // Wire transfers require elevated privileges
    [HttpPost("transfer/wire")]
    [Authorize(Policy = "WireTransferEnabled")]
    public async Task<IActionResult> WireTransfer([FromBody] WireTransferRequest request)
    {
        var userId = User.FindFirst("sub")?.Value;
        var sourceAccount = await _accountService.GetAccount(request.SourceAccountId);

        if (sourceAccount?.OwnerId != userId)
            return Forbid();

        // Wire transfers require two-factor authentication in this session
        if (!User.HasClaim("amr", "mfa"))
            return Unauthorized("Wire transfers require multi-factor authentication");

        // International wires over $50,000 need manager approval
        if (request.IsInternational && request.Amount > 50_000)
        {
            if (!request.ManagerApprovalId.HasValue)
                return BadRequest("International wire transfers over $50,000 require manager approval");

            // Verify the approval is valid
            var approval = await _txnService.GetApproval(request.ManagerApprovalId.Value);
            if (approval == null || approval.IsExpired)
                return BadRequest("Manager approval is invalid or expired");
        }

        await _txnService.WireTransfer(request);
        return Ok();
    }

    // Staff can reverse transactions with proper authorization
    [HttpPost("{transactionId}/reverse")]
    [Authorize(Roles = "BranchManager,ComplianceOfficer")]
    public async Task<IActionResult> ReverseTransaction(string transactionId, [FromBody] ReversalRequest request)
    {
        // Reversals older than 90 days require compliance officer
        var txn = await _txnService.GetTransaction(transactionId);
        if (txn == null) return NotFound();

        if (txn.Date < DateTime.UtcNow.AddDays(-90) && !User.IsInRole("ComplianceOfficer"))
            return Forbid("Reversals older than 90 days require a compliance officer");

        if (string.IsNullOrEmpty(request.Reason))
            return BadRequest("Reversal reason is required");

        await _txnService.ReverseTransaction(transactionId, request.Reason, User.FindFirst("sub")?.Value);
        return Ok();
    }
}
