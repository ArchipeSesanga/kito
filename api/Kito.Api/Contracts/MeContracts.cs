namespace Kito.Api.Contracts;

// What the app sends the first time someone logs in.
// The email is NOT sent here: we take it from the Firebase token, so nobody can fake it.
public record CreateMeRequest(string DisplayName, string AppId);

// "My profile": who am I, and which centres, children and collectors do I have?
public record MeResponse(Guid Id, string DisplayName, string AppId,
                         IReadOnlyList<MyMembership> Memberships,
                         IReadOnlyList<MyChild> Children,
                         IReadOnlyList<MyCollector> Collectors);

public record MyMembership(Guid CentreId, string CentreName, string Role);
public record MyChild(Guid Id, string FirstName, Guid CentreId);
public record MyCollector(Guid Id, string FirstName, string LastName, string Status);
