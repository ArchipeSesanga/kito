using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Kito.Application.Contracts;
using Kito.Domain;
using Kito.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

public class ManageEndpointTests(KitoApiFactory factory) : IClassFixture<KitoApiFactory>
{
    private HttpClient As(User user)
    {
        var c = factory.CreateClient();
        c.DefaultRequestHeaders.Add("X-Test-User", user.FirebaseUid);
        return c;
    }

    private async Task<T> InDb<T>(Func<KitoDbContext, Task<T>> work)
    {
        using var scope = factory.Services.CreateScope();
        return await work(scope.ServiceProvider.GetRequiredService<KitoDbContext>());
    }

    // The usual crèche, plus an admin. The parent also gets the Parent role, as a real one would have.
    private record Centre(Seeded S, User Admin)
    {
        public Guid ClassId => S.Child.ClassGroupId;
        public string Url(string path) => $"/api/v1/centres/{S.Centre.Id}/{path}";
    }

    private Task<Centre> Seed() => InDb(async db =>
    {
        var s = await TestData.SeedAsync(db);
        var admin = NewUser("admin");
        db.AddRange(admin,
            new Membership { Id = Guid.NewGuid(), UserId = admin.Id, CentreId = s.Centre.Id, Role = Role.Admin },
            new Membership { Id = Guid.NewGuid(), UserId = s.Parent.Id, CentreId = s.Centre.Id, Role = Role.Parent });
        await db.SaveChangesAsync();
        return new Centre(s, admin);
    });

    private static User NewUser(string name)
    {
        var tag = Guid.NewGuid().ToString("N")[..8];
        return new User { Id = Guid.NewGuid(), FirebaseUid = $"{name}-{tag}", Email = $"{name}-{tag}@example.com",
                          DisplayName = name, AppId = $"{name}{tag}".ToLowerInvariant() };
    }

    private Task<List<Role>> RolesOf(Centre c, User user) => InDb(db => db.Memberships
        .Where(m => m.UserId == user.Id && m.CentreId == c.S.Centre.Id)
        .OrderBy(m => m.Role).Select(m => m.Role).ToListAsync());

    private static object NewChild(Centre c, User parent, Guid? id = null, string firstName = "New") =>
        new { id = id ?? Guid.NewGuid(), firstName, lastName = "Child", classGroupId = c.ClassId, parentUserId = parent.Id };

    private static async Task<T> Read<T>(HttpResponseMessage response)
    {
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<T>())!;
    }

    private static async Task AssertProblem(HttpStatusCode status, HttpResponseMessage response)
    {
        Assert.Equal(status, response.StatusCode);
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);
    }

    private static HttpRequestMessage Request(HttpMethod method, string url, object? body)
    {
        var request = new HttpRequestMessage(method, url);
        if (body is not null) request.Content = JsonContent.Create(body);
        return request;
    }

    // Every route, with a request that would work for the right person
    private static (HttpMethod Method, string Path, object? Body)[] StaffRoutes(Centre c) =>
    [
        (HttpMethod.Get, "users", null),
        (HttpMethod.Post, "children", NewChild(c, c.S.Stranger)),
        (HttpMethod.Post, $"children/{c.S.Child.Id}/parents", new { parentUserId = c.S.Stranger.Id }),
        (HttpMethod.Delete, $"parents/{c.S.Parent.Id}", null),
        (HttpMethod.Get, "families", null),
        (HttpMethod.Get, "classes", null),
    ];

    private static (HttpMethod Method, string Path, object? Body)[] AdminRoutes(Centre c) =>
    [
        (HttpMethod.Post, "staff", new { userId = c.S.Stranger.Id }),
        (HttpMethod.Delete, $"staff/{c.S.Teacher.Id}", null),
    ];

    [Fact]
    public async Task A_practitioner_and_an_admin_can_use_every_staff_route()
    {
        foreach (var who in new Func<Centre, User>[] { c => c.S.Teacher, c => c.Admin })
        {
            var c = await Seed();   // a fresh centre each time, as the routes change things
            foreach (var (method, path, body) in StaffRoutes(c))
            {
                var response = await As(who(c)).SendAsync(Request(method, c.Url(path), body));
                Assert.True(response.IsSuccessStatusCode, $"{method} {path} gave {response.StatusCode}");
            }
        }
    }

    [Fact]
    public async Task Only_an_admin_can_make_or_remove_staff()
    {
        var c = await Seed();

        foreach (var (method, path, body) in AdminRoutes(c))
            await AssertProblem(HttpStatusCode.NotFound,
                await As(c.S.Teacher).SendAsync(Request(method, c.Url(path), body)));
        Assert.Empty(await RolesOf(c, c.S.Stranger));
        Assert.Equal([Role.Practitioner], await RolesOf(c, c.S.Teacher));

        foreach (var (method, path, body) in AdminRoutes(c))
            Assert.Equal(HttpStatusCode.NoContent,
                (await As(c.Admin).SendAsync(Request(method, c.Url(path), body))).StatusCode);
        Assert.Equal([Role.Practitioner], await RolesOf(c, c.S.Stranger));
        Assert.Empty(await RolesOf(c, c.S.Teacher));
    }

    [Fact]
    public async Task A_parent_a_stranger_and_another_centres_admin_get_404_and_nothing_changes()
    {
        var c = await Seed();
        var other = await Seed();

        foreach (var user in new[] { c.S.Parent, c.S.Stranger, other.Admin, other.S.Teacher })
        foreach (var (method, path, body) in StaffRoutes(c).Concat(AdminRoutes(c)))
            await AssertProblem(HttpStatusCode.NotFound,
                await As(user).SendAsync(Request(method, c.Url(path), body)));

        Assert.Empty(await RolesOf(c, c.S.Stranger));
        Assert.Equal([Role.Parent], await RolesOf(c, c.S.Parent));
        Assert.Equal([Role.Practitioner], await RolesOf(c, c.S.Teacher));
        Assert.Equal(1, await InDb(db => db.Children.CountAsync(x => x.CentreId == c.S.Centre.Id)));
    }

    [Fact]
    public async Task An_admin_cannot_remove_their_own_roles()
    {
        var c = await Seed();

        await AssertProblem(HttpStatusCode.Conflict, await As(c.Admin).DeleteAsync(c.Url($"staff/{c.Admin.Id}")));

        Assert.Equal([Role.Admin], await RolesOf(c, c.Admin));
    }

    [Fact]
    public async Task Adding_a_child_for_a_plain_user_makes_them_a_parent_here()
    {
        var c = await Seed();

        var child = await Read<FamilyChild>(await As(c.S.Teacher)
            .PostAsJsonAsync(c.Url("children"), NewChild(c, c.S.Stranger, firstName: "Amo")));

        var me = await Read<MeResponse>(await As(c.S.Stranger).GetAsync("/api/v1/me"));
        var membership = Assert.Single(me.Memberships);
        Assert.Equal((c.S.Centre.Id, "Parent"), (membership.CentreId, membership.Role));
        Assert.Equal(new MyChild(child.Id, "Amo", c.S.Centre.Id), Assert.Single(me.Children));
        Assert.Equal("Sunflowers", child.ClassName);
    }

    [Fact]
    public async Task The_same_child_id_twice_saves_one_child_one_membership_and_one_link()
    {
        var c = await Seed();
        var body = NewChild(c, c.S.Stranger);
        var teacher = As(c.S.Teacher);

        // At the same time, then once more later
        var both = await Task.WhenAll(teacher.PostAsJsonAsync(c.Url("children"), body),
                                      teacher.PostAsJsonAsync(c.Url("children"), body));
        var again = await Read<FamilyChild>(await teacher.PostAsJsonAsync(c.Url("children"), body));

        var first = await Read<FamilyChild>(both[0]);
        Assert.Equal(first, await Read<FamilyChild>(both[1]));
        Assert.Equal(first, again);
        Assert.Equal(1, await InDb(db => db.Children.CountAsync(x => x.Id == first.Id)));
        Assert.Equal(1, await InDb(db => db.Guardians.CountAsync(g => g.ChildId == first.Id)));
        Assert.Equal([Role.Parent], await RolesOf(c, c.S.Stranger));
    }

    [Fact]
    public async Task A_child_needs_a_name_a_class_here_and_a_real_user()
    {
        var c = await Seed();
        var other = await Seed();
        var teacher = As(c.S.Teacher);

        await AssertProblem(HttpStatusCode.BadRequest,
            await teacher.PostAsJsonAsync(c.Url("children"), NewChild(c, c.S.Stranger, firstName: " ")));
        await AssertProblem(HttpStatusCode.NotFound, await teacher.PostAsJsonAsync(c.Url("children"),
            new { id = Guid.NewGuid(), firstName = "A", lastName = "B", classGroupId = other.ClassId, parentUserId = c.S.Stranger.Id }));
        await AssertProblem(HttpStatusCode.NotFound, await teacher.PostAsJsonAsync(c.Url("children"),
            new { id = Guid.NewGuid(), firstName = "A", lastName = "B", classGroupId = c.ClassId, parentUserId = Guid.NewGuid() }));
        // An id that is already a child at another centre
        await AssertProblem(HttpStatusCode.NotFound,
            await teacher.PostAsJsonAsync(c.Url("children"), NewChild(c, c.S.Stranger, id: other.S.Child.Id)));

        Assert.Empty(await RolesOf(c, c.S.Stranger));
    }

    [Fact]
    public async Task Linking_another_parent_makes_them_a_parent_and_can_be_repeated()
    {
        var c = await Seed();
        var url = c.Url($"children/{c.S.Child.Id}/parents");

        for (var i = 0; i < 2; i++)
            Assert.Equal(HttpStatusCode.NoContent,
                (await As(c.S.Teacher).PostAsJsonAsync(url, new { parentUserId = c.S.Stranger.Id })).StatusCode);

        Assert.Equal([Role.Parent], await RolesOf(c, c.S.Stranger));
        var families = await Read<List<Family>>(await As(c.S.Teacher).GetAsync(c.Url("families")));
        Assert.Equal(new[] { c.S.Parent.Id, c.S.Stranger.Id }.Order(), families.Select(f => f.ParentId).Order());
        Assert.All(families, f => Assert.Equal(c.S.Child.Id, Assert.Single(f.Children).Id));
    }

    [Fact]
    public async Task Removing_a_parent_keeps_the_child_unlinks_them_and_cancels_their_valid_codes()
    {
        var c = await Seed();
        var now = DateTimeOffset.UtcNow;
        PickupCode Code(int validHours) => new()
        {
            Id = Guid.NewGuid(), ChildId = c.S.Child.Id, CentreId = c.S.Centre.Id, CollectorName = "Test Collector",
            BackupCode = "KT-" + Guid.NewGuid().ToString("N")[..6].ToUpper(),
            ValidFrom = now.AddHours(-5), ValidUntil = now.AddHours(validHours),
            CreatedByUserId = c.S.Parent.Id, CreatedAt = now,
        };
        var open = Code(2);
        var expired = Code(-1);
        await InDb(db => { db.AddRange(open, expired); return db.SaveChangesAsync(); });
        var url = c.Url($"parents/{c.S.Parent.Id}");

        Assert.Equal(HttpStatusCode.NoContent, (await As(c.S.Teacher).DeleteAsync(url)).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await As(c.S.Teacher).DeleteAsync(url)).StatusCode); // repeat

        Assert.True(await InDb(db => db.Children.AnyAsync(x => x.Id == c.S.Child.Id)));
        Assert.False(await InDb(db => db.Guardians.AnyAsync(g => g.UserId == c.S.Parent.Id)));
        Assert.Empty(await RolesOf(c, c.S.Parent));
        var codes = await InDb(db => db.PickupCodes.Where(p => p.ChildId == c.S.Child.Id).ToListAsync());
        Assert.NotNull(codes.Single(p => p.Id == open.Id).CancelledAt);
        Assert.Null(codes.Single(p => p.Id == expired.Id).CancelledAt);
        Assert.True(await InDb(db => db.Users.AnyAsync(u => u.Id == c.S.Parent.Id)));   // the account stays
    }

    [Fact]
    public async Task The_users_list_has_roles_and_children_here_but_never_an_email()
    {
        var c = await Seed();
        var other = await Seed();

        // Other tests add users too, so read every page
        var users = new List<CentreUser>();
        var json = "";
        for (var number = 1; ; number++)
        {
            var response = await As(c.S.Teacher).GetAsync(c.Url($"users?page={number}"));
            json += await response.Content.ReadAsStringAsync();
            var page = await Read<CentreUserPage>(response);
            users.AddRange(page.Users);
            if (!page.HasMore) break;
        }

        var byId = users.ToDictionary(u => u.Id);
        Assert.Equal(["Parent"], byId[c.S.Parent.Id].RolesHere);
        Assert.Equal(1, byId[c.S.Parent.Id].ChildrenHere);
        Assert.Equal(["Practitioner"], byId[c.S.Teacher.Id].RolesHere);
        Assert.Equal(["Admin"], byId[c.Admin.Id].RolesHere);
        Assert.Empty(byId[c.S.Stranger.Id].RolesHere);
        Assert.Equal(0, byId[other.S.Parent.Id].ChildrenHere);   // their child is at the other centre
        Assert.DoesNotContain("email", json, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("@example.com", json);
    }

    [Fact]
    public async Task Users_can_be_searched_filtered_and_paged()
    {
        var c = await Seed();
        var tag = Guid.NewGuid().ToString("N")[..8];
        var many = Enumerable.Range(1, 51).Select(i => NewUser($"Page{tag} {i:00}")).ToList();
        await InDb(db => { db.AddRange(many); return db.SaveChangesAsync(); });
        Task<CentreUserPage> Get(string query) =>
            As(c.S.Teacher).GetFromJsonAsync<CentreUserPage>(c.Url($"users?{query}"))!;

        var first = await Get($"search=page{tag}");
        var second = await Get($"search=PAGE{tag}&page=2");
        Assert.Equal((50, true), (first.Users.Count, first.HasMore));
        Assert.Equal((1, false, 2), (second.Users.Count, second.HasMore, second.Page));
        Assert.Equal($"Page{tag} 51", Assert.Single(second.Users).DisplayName);

        Assert.Equal(c.S.Teacher.Id, Assert.Single((await Get($"search=@{c.S.Teacher.AppId}")).Users).Id);
        var staff = await Get("filter=Staff");
        Assert.Contains(staff.Users, u => u.Id == c.Admin.Id);
        Assert.Contains(staff.Users, u => u.Id == c.S.Teacher.Id);
        Assert.DoesNotContain(staff.Users, u => u.Id == c.S.Parent.Id);
        Assert.Contains((await Get("filter=Parents")).Users, u => u.Id == c.S.Parent.Id);
        Assert.All((await Get($"search=page{tag}&filter=NotLinked")).Users, u => Assert.Empty(u.RolesHere));
        await AssertProblem(HttpStatusCode.BadRequest, await As(c.S.Teacher).GetAsync(c.Url("users?page=0")));
    }

    [Fact]
    public async Task Classes_are_only_this_centres()
    {
        var c = await Seed();
        await Seed();

        var classes = await Read<List<CentreClass>>(await As(c.S.Teacher).GetAsync(c.Url("classes")));

        Assert.Equal(new CentreClass(c.ClassId, "Sunflowers"), Assert.Single(classes));
    }
}
