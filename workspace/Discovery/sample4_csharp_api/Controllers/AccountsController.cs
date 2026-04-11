using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace BankingApi.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize] // All endpoints require authentication
public class AccountsController : ControllerBase
{
    private readonly IAccountService _accountService;
    private readonly IAuthorizationService _authService;

    public AccountsController(IAccountService accountService, IAuthorizationService authService)
    {
        _accountService = accountService;
        _authService = authService;
    }

    // Any authenticated user can view their own accounts
    [HttpGet("me")]
    public async Task<IActionResult> GetMyAccounts()
    {
        var userId = User.FindFirst("sub")?.Value;
        var accounts = await _accountService.GetAccountsByOwner(userId);
        return Ok(accounts);
    }

    // Tellers and above can search any customer's accounts
    [HttpGet("search")]
    [Authorize(Policy = "TellerOrAbove")]
    public async Task<IActionResult> SearchAccounts([FromQuery] string customerId)
    {
        var accounts = await _accountService.GetAccountsByOwner(customerId);
        return Ok(accounts);
    }

    // Only relationship managers can view high-net-worth accounts (balance > 1M)
    [HttpGet("{accountId}")]
    public async Task<IActionResult> GetAccount(string accountId)
    {
        var account = await _accountService.GetAccount(accountId);
        if (account == null) return NotFound();

        // High-net-worth accounts require RM role
        if (account.Balance > 1_000_000 && !User.IsInRole("RelationshipManager") && !User.IsInRole("BranchManager"))
        {
            return Forbid();
        }

        // Regular accounts - owner or staff can view
        var isOwner = account.OwnerId == User.FindFirst("sub")?.Value;
        var isStaff = User.IsInRole("Teller") || User.IsInRole("RelationshipManager") || User.IsInRole("BranchManager");

        if (!isOwner && !isStaff)
            return Forbid();

        return Ok(account);
    }

    // Only branch managers can close accounts
    [HttpPost("{accountId}/close")]
    [Authorize(Roles = "BranchManager")]
    public async Task<IActionResult> CloseAccount(string accountId)
    {
        var account = await _accountService.GetAccount(accountId);
        if (account == null) return NotFound();

        // Cannot close accounts with positive balance
        if (account.Balance > 0)
            return BadRequest("Account must have zero balance before closing");

        // Cannot close accounts with pending transactions
        if (account.HasPendingTransactions)
            return BadRequest("Account has pending transactions");

        await _accountService.CloseAccount(accountId, User.FindFirst("sub")?.Value);
        return Ok();
    }

    // Compliance can freeze/unfreeze any account
    [HttpPost("{accountId}/freeze")]
    [Authorize(Policy = "ComplianceTeam")]
    public async Task<IActionResult> FreezeAccount(string accountId, [FromBody] FreezeRequest request)
    {
        // Freezing requires a reason and case reference
        if (string.IsNullOrEmpty(request.Reason) || string.IsNullOrEmpty(request.CaseReference))
            return BadRequest("Reason and case reference are required");

        await _accountService.FreezeAccount(accountId, request.Reason, request.CaseReference);
        return Ok();
    }

    [HttpPost("{accountId}/unfreeze")]
    [Authorize(Policy = "ComplianceTeam")]
    public async Task<IActionResult> UnfreezeAccount(string accountId)
    {
        await _accountService.UnfreezeAccount(accountId);
        return Ok();
    }
}
