namespace Kito.Application.Contracts;

/// <summary>Sent the first time someone logs in.</summary>
/// <remarks>The email is NOT sent here: it comes from the Firebase token, so nobody can fake it.</remarks>
/// <param name="DisplayName">Your name, 1 to 100 characters.</param>
/// <param name="AppId">Your unique handle, like "myrsa101": 3 to 30 letters or numbers.</param>
public record CreateMeRequest(string DisplayName, string AppId);

/// <summary>My profile.</summary>
/// <param name="Id">Your Kito user id.</param>
/// <param name="DisplayName">Your name.</param>
/// <param name="AppId">Your unique handle.</param>
/// <param name="Memberships">The centres you belong to, and your role at each.</param>
/// <param name="Children">The children you are a parent of.</param>
/// <param name="Collectors">The people you asked to collect your children.</param>
public record MeResponse(Guid Id, string DisplayName, string AppId,
                         IReadOnlyList<MyMembership> Memberships,
                         IReadOnlyList<MyChild> Children,
                         IReadOnlyList<MyCollector> Collectors);

/// <summary>One role at one centre.</summary>
/// <param name="CentreId">The centre.</param>
/// <param name="CentreName">The centre's name.</param>
/// <param name="Role">Parent, Practitioner (teacher) or Admin.</param>
public record MyMembership(Guid CentreId, string CentreName, string Role);

/// <summary>One of my children.</summary>
/// <param name="Id">The child's id.</param>
/// <param name="FirstName">The child's first name.</param>
/// <param name="CentreId">The centre the child attends.</param>
/// <param name="CheckedInAt">When the child last arrived today. Null if not yet.</param>
/// <param name="CheckedOutAt">When the child left after that. Null while the child is there.</param>
public record MyChild(Guid Id, string FirstName, Guid CentreId,
                      DateTimeOffset? CheckedInAt = null, 
                      DateTimeOffset? CheckedOutAt = null);

/// <summary>One of my collectors.</summary>
/// <param name="Id">The collector's id. Use it when creating a pickup code.</param>
/// <param name="FirstName">First name.</param>
/// <param name="LastName">Last name.</param>
/// <param name="Status">Pending, Accepted, Declined or EmailOnly (no Kito account).</param>
public record MyCollector(Guid Id, string FirstName, string LastName, string Status);
