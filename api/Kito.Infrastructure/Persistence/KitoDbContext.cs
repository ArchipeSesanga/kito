using Kito.Domain;
using Microsoft.EntityFrameworkCore;

namespace Kito.Infrastructure.Persistence;

/// <summary>
/// The database. One DbSet per table, and the rules the database itself enforces.
/// The unique indexes below are what make retries and double use safe, so think before removing one.
/// After changing a model, add a migration (see api/README.md).
/// </summary>
public class KitoDbContext(DbContextOptions<KitoDbContext> options) : DbContext(options)
{
    public DbSet<Centre> Centres => Set<Centre>();
    public DbSet<User> Users => Set<User>();
    public DbSet<Membership> Memberships => Set<Membership>();
    public DbSet<ClassGroup> ClassGroups => Set<ClassGroup>();
    public DbSet<Child> Children => Set<Child>();
    public DbSet<Guardian> Guardians => Set<Guardian>();

    public DbSet<Collector> Collectors => Set<Collector>();
    public DbSet<PickupCode> PickupCodes => Set<PickupCode>();
    public DbSet<AttendanceEvent> AttendanceEvents => Set<AttendanceEvent>();
    public DbSet<Release> Releases => Set<Release>();
    public DbSet<FeeCharge> FeeCharges => Set<FeeCharge>();

    protected override void OnModelCreating(ModelBuilder b)
    {
        // No two users with the same Firebase account, email or App ID
        b.Entity<User>().HasIndex(u => u.FirebaseUid).IsUnique();
        b.Entity<User>().HasIndex(u => u.Email).IsUnique();
        b.Entity<User>().HasIndex(u => u.AppId).IsUnique();

        // A user can't have the same role twice at the same centre
        b.Entity<Membership>().HasIndex(m => new { m.UserId, m.CentreId, m.Role }).IsUnique();
        b.Entity<Membership>().Property(m => m.Role).HasConversion<string>();

        // A parent is linked to a child only once
        b.Entity<Guardian>().HasKey(g => new { g.ChildId, g.UserId });

        b.Entity<Collector>().Property(d => d.Status).HasConversion<string>();
        b.Entity<AttendanceEvent>().Property(e => e.Type).HasConversion<string>();

        // A parent has each collector only once. Removed ones don't count, so they can be added again.
        b.Entity<Collector>().HasIndex(c => new { c.ParentUserId, c.CollectorUserId })
            .IsUnique().HasFilter("\"RemovedAt\" IS NULL");
        b.Entity<Collector>().HasIndex(c => new { c.ParentUserId, c.Email })
            .IsUnique().HasFilter("\"RemovedAt\" IS NULL");

        // The id comes from the phone, never from the database
        b.Entity<AttendanceEvent>().Property(e => e.Id).ValueGeneratedNever();
        b.Entity<Release>().Property(r => r.Id).ValueGeneratedNever();

        // A pickup code can be used for only ONE release, ever
        b.Entity<Release>().HasIndex(r => r.PickupCodeId).IsUnique();

        // Backup codes must be unique so the teacher can type one in
        b.Entity<PickupCode>().HasIndex(p => p.BackupCode).IsUnique();
    }
}