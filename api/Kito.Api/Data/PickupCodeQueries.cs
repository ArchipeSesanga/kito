namespace Kito.Api.Data;

public static class PickupCodeQueries
{
    // Cancelled codes that somebody could still try to use: the teacher's phone must refuse these.
    // Used by both the sync download and the cancelled list, so they always agree.
    public static IQueryable<Guid> CancelledCodeIds(this KitoDbContext db, Guid centreId, DateTimeOffset now) =>
        db.PickupCodes
            .Where(p => p.CentreId == centreId && p.CancelledAt != null && p.ValidUntil > now)
            .Select(p => p.Id);
}
