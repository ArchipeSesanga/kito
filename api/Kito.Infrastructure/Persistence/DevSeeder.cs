using Kito.Domain;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace Kito.Infrastructure.Persistence;

// Runs ONLY in Development. Applies migrations, then fills an empty database with fake test data.
// Nothing is added if a centre already exists, so after changing DevSeed settings
// you must reset the database: docker compose down -v
public static class DevSeeder
{
    public static async Task SeedAsync(IServiceProvider services)
    {
        using var scope = services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<KitoDbContext>();
        var config = scope.ServiceProvider.GetRequiredService<IConfiguration>();

        await db.Database.MigrateAsync();          // create/update the tables
        if (await db.Centres.AnyAsync()) return;   // already seeded, do nothing

        var parentUid = config["DevSeed:ParentUid"];
        var teacherUid = config["DevSeed:TeacherUid"];
        if (parentUid is null || teacherUid is null) return;   // no Firebase test users set up: tables only

        // For now there is one centre, "Kito". Its id is fixed in appsettings.json (Kito:CentreId),
        // so it is the same on every machine. The tables still allow more centres later.
        if (!Guid.TryParse(config["Kito:CentreId"], out var centreId))
            throw new InvalidOperationException("Kito:CentreId in appsettings.json is missing or not a valid id.");

        var centre = new Centre { Id = centreId, Name = "Kito" };
        var cls = new ClassGroup { Id = Guid.NewGuid(), CentreId = centre.Id, Name = "Sunflowers" };
        var parent = new User { Id = Guid.NewGuid(), FirebaseUid = parentUid, Email = "parent@kito.test",
                                DisplayName = "Test Parent", AppId = "testparent" };
        var teacher = new User { Id = Guid.NewGuid(), FirebaseUid = teacherUid, Email = "teacher@kito.test",
                                 DisplayName = "Test Teacher", AppId = "testteacher" };
        var child1 = new Child { Id = Guid.NewGuid(), CentreId = centre.Id, ClassGroupId = cls.Id,
                                 FirstName = "Amo", LastName = "Test" };
        var child2 = new Child { Id = Guid.NewGuid(), CentreId = centre.Id, ClassGroupId = cls.Id,
                                 FirstName = "Lebo", LastName = "Test" };
        var collector = new Collector { Id = Guid.NewGuid(), ParentUserId = parent.Id,
                                        FirstName = "Thandi", LastName = "Example", Email = "thandi@kito.test",
                                        Status = CollectorStatus.EmailOnly, CreatedAt = DateTimeOffset.UtcNow };

        // One paid fee and one still owed, both for the first child
        var today = SaTime.Today(TimeProvider.System);
        var paidFee = new FeeCharge { Id = Guid.NewGuid(), ChildId = child1.Id, AmountCents = 35000,
                                      Description = "School fees (last month)", DueDate = today.AddDays(-30),
                                      PaidAt = DateTimeOffset.UtcNow.AddDays(-28) };
        var owedFee = new FeeCharge { Id = Guid.NewGuid(), ChildId = child1.Id, AmountCents = 35000,
                                      Description = "School fees (this month)", DueDate = today.AddDays(7) };

        db.AddRange(centre, cls, parent, teacher, child1, child2, collector, paidFee, owedFee,
            new Guardian { ChildId = child1.Id, UserId = parent.Id },
            new Guardian { ChildId = child2.Id, UserId = parent.Id },
            new Membership { Id = Guid.NewGuid(), UserId = parent.Id, CentreId = centre.Id, Role = Role.Parent },
            new Membership { Id = Guid.NewGuid(), UserId = teacher.Id, CentreId = centre.Id, Role = Role.Practitioner });

        // Optional: the developer's own admin account. It is both Admin and Practitioner,
        // so it can manage the centre and also use the teacher screens.
        var adminUid = config["DevSeed:AdminUid"];
        if (adminUid is not null)
        {
            var admin = new User { Id = Guid.NewGuid(), FirebaseUid = adminUid, Email = "admin@kito.test",
                                   DisplayName = "Test Admin", AppId = "testadmin" };
            db.AddRange(admin,
                new Membership { Id = Guid.NewGuid(), UserId = admin.Id, CentreId = centre.Id, Role = Role.Admin },
                new Membership { Id = Guid.NewGuid(), UserId = admin.Id, CentreId = centre.Id, Role = Role.Practitioner });
        }

        await db.SaveChangesAsync();
    }
}