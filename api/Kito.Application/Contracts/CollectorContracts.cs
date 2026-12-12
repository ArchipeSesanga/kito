namespace Kito.Application.Contracts;

/// <summary>Search for one Kito user.</summary>
/// <param name="Query">Their whole email or App ID. Part of one does not match.</param>
public record CollectorLookupRequest(string Query);

/// <summary>The result of a search. Nothing else about the person is shared.</summary>
/// <param name="Found">Was there a match?</param>
/// <param name="DisplayName">Their name, if found.</param>
/// <param name="AppId">Their App ID, if found.</param>
public record CollectorLookupResponse(bool Found, string? DisplayName, string? AppId);

/// <summary>Add a collector. Fill in EITHER AppIdOrEmail, OR the other three.</summary>
/// <param name="AppIdOrEmail">For someone with a Kito account.</param>
/// <param name="FirstName">For someone without an account.</param>
/// <param name="LastName">For someone without an account.</param>
/// <param name="Email">For someone without an account: their codes are sent here.</param>
public record CreateCollectorRequest(string? AppIdOrEmail, string? FirstName, string? LastName, string? Email);

/// <summary>Someone asking me to be a collector for their children.</summary>
/// <param name="Id">Use it to accept or decline.</param>
/// <param name="ParentName">The parent who asked.</param>
/// <param name="CreatedAt">When they asked, in UTC.</param>
public record CollectorRequestResponse(Guid Id, string ParentName, DateTimeOffset CreatedAt);
