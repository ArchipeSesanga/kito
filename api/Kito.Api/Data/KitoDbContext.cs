using Microsoft.EntityFrameworkCore;

namespace Kito.Api.Data;

public class KitoDbContext(DbContextOptions<KitoDbContext> options) : DbContext(options)
{
    // Tables come here in the next step, e.g.:
    // public DbSet<Child> Children => Set<Child>();
}