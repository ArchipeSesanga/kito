using System.Text.RegularExpressions;
using Kito.Application.Abstractions;
using Kito.Application.Common;
using Kito.Application.Contracts;
using Kito.Domain;

namespace Kito.Application.Services;

public partial class MeService(
    IUserRepository users, IMembershipRepository memberships, IChildRepository children,
    ICollectorRepository collectors, IUnitOfWork unitOfWork,
    IAttendanceRepository attendance, IReleaseRepository releaseStore,
    TimeProvider clock)
{
    public async Task<Result<MeResponse>> GetAsync(string? uid, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return Error.NotFound;

        return await ProfileAsync(user, ct);
    }

    public async Task<Result<MeResponse>> RegisterAsync(Login login, CreateMeRequest req, CancellationToken ct)
    {
        var (uid, rawEmail, verified) = login;
        var email = rawEmail?.ToLowerInvariant();

        // Already have an account? Then only refresh "email verified".
        var existing = await users.FindByFirebaseUidAsync(uid, ct);
        if (existing is not null)
        {
            // The token speaks about ITS email, so it only counts if we saved that same email
            existing.EmailVerified = verified && email == existing.Email;
            await unitOfWork.SaveChangesAsync(ct);
            return await ProfileAsync(existing, ct);
        }

        if (uid is null || email is null)
            return Error.Invalid("Your login has no email address. Sign in with email.");

        var displayName = req.DisplayName.Trim();
        var appId = req.AppId.Trim().ToLowerInvariant(); // so "Thandi1" and "thandi1" are the same ID
        if (displayName.Length is 0 or > 100)
            return Error.Invalid("Your name must be 1 to 100 characters.");
        if (!AppIdRule().IsMatch(appId))
            return Error.Invalid("Your App ID must be 3 to 30 letters or numbers.");

        // If two requests arrive together, the database keeps one and skips the other
        await users.AddIfNewAsync(new User
        {
            Id = Guid.NewGuid(),
            FirebaseUid = uid,
            Email = email,
            EmailVerified = verified,
            DisplayName = displayName,
            AppId = appId,
        }, ct);

        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is not null) return await ProfileAsync(user, ct);

        // Nothing was saved for me, so someone else has this App ID or email
        if (await users.IsAppIdTakenAsync(appId, ct))
            return Error.Conflict("App ID is taken", "Choose a different App ID.");

        return Error.Conflict("Email already in use", "Another Kito account uses this email.");
    }

    // Builds the profile that both GET and POST return
    private async Task<MeResponse> ProfileAsync(User user, CancellationToken ct)
    {
        var myMemberships = await memberships.ListForUserAsync(user.Id, ct);
        var myChildren = await ChildrenTodayAsync(user.Id, ct);
        var myCollectors = (await collectors.ListForParentAsync(user.Id, ct))
            .Select(c => new MyCollector(c.Id, c.FirstName, c.LastName, c.Status.ToString())).ToList();

        return new MeResponse(user.Id, user.DisplayName, user.AppId, myMemberships, myChildren, myCollectors);
    }

    // My children, with the times they arrived and left today
    private async Task<List<MyChild>> ChildrenTodayAsync(Guid userId, CancellationToken ct)
    {
        // "Today" means the South African day, from midnight to midnight
        var today = SaTime.Today(clock);
        var dayStart = SaTime.ToUtc(today, TimeOnly.MinValue);
        var dayEnd = SaTime.ToUtc(today.AddDays(1), TimeOnly.MinValue);

        var myChildren = await children.ListForGuardianAsync(userId, ct);
        var events = await attendance.ListForGuardianAsync(userId, dayStart, dayEnd, ct);
        // A release also means the child went home, even if no check-out arrived
        var releases = await releaseStore.ListForGuardianAsync(userId, dayStart, dayEnd, ct);

        var movements = events
            .Select(e => (e.ChildId, Movement: new Movement(e.OccurredAt, e.Type == AttendanceType.CheckIn)))
            .Concat(releases.Select(r => (r.ChildId, Movement: new Movement(r.ReleasedAt, Arrived: false))))
            .ToLookup(m => m.ChildId, m => m.Movement);

        return myChildren.Select(c =>
        {
            var (checkedIn, checkedOut) = ChildDay.Times(movements[c.Id]);
            return c with { CheckedInAt = checkedIn, CheckedOutAt = checkedOut };
        }).ToList();
    }

    // Small letters and numbers only, like "myrsa101"
    [GeneratedRegex("^[a-z0-9]{3,30}$")]
    private static partial Regex AppIdRule();
}
