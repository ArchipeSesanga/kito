using Kito.Infrastructure.Persistence;
using Kito.Domain;

public record Seeded(Centre Centre, Child Child, User Parent, User Teacher, User Stranger);

public static class TestData
{
    public static async Task<Seeded> SeedAsync(KitoDbContext db)
    {
        var tag = Guid.NewGuid().ToString("N")[..8]; // makes emails/ids unique per test
        var centre = new Centre { Id = Guid.NewGuid(), Name = "Test Crèche" };
        var cls = new ClassGroup { Id = Guid.NewGuid(), CentreId = centre.Id, Name = "Sunflowers" };
        var child = new Child { Id = Guid.NewGuid(), CentreId = centre.Id, ClassGroupId = cls.Id,
                                FirstName = "Test", LastName = "Child" };
        User U(string role) => new() { Id = Guid.NewGuid(), FirebaseUid = $"{role}-{tag}",
            Email = $"{role}-{tag}@example.com", DisplayName = role, AppId = $"{role}{tag}" };
        var parent = U("parent"); var teacher = U("teacher"); var stranger = U("stranger");

        db.AddRange(centre, cls, child, parent, teacher, stranger,
            new Guardian { ChildId = child.Id, UserId = parent.Id },
            new Membership { Id = Guid.NewGuid(), UserId = teacher.Id, CentreId = centre.Id, Role = Role.Practitioner });
        await db.SaveChangesAsync();
        return new Seeded(centre, child, parent, teacher, stranger);
    }
}