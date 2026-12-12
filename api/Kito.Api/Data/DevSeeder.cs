using Kito.Api.Domain;
using Microsoft.EntityFrameworkCore;

namespace Kito.Api.Data;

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

        var centre = new Centre { Id = Guid.NewGuid(), Name = "Sunshine Crèche" };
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

        db.AddRange(centre, cls, parent, teacher, child1, child2, collector,
            new Guardian { ChildId = child1.Id, UserId = parent.Id },
            new Guardian { ChildId = child2.Id, UserId = parent.Id },
            new Membership { Id = Guid.NewGuid(), UserId = parent.Id, CentreId = centre.Id, Role = Role.Parent },
            new Membership { Id = Guid.NewGuid(), UserId = teacher.Id, CentreId = centre.Id, Role = Role.Practitioner });
        await db.SaveChangesAsync();
    }
}