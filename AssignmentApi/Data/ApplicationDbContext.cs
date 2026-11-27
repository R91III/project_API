using AssignmentApi.Models;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace AssignmentApi.Data;

public sealed class ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
    : IdentityDbContext<ApplicationUser>(options)
{
    public DbSet<Item> Items => Set<Item>();

    protected override void OnModelCreating(ModelBuilder builder)
    {
        base.OnModelCreating(builder);

        builder.Entity<Item>(entity =>
        {
            entity.Property(item => item.Name).IsRequired().HasMaxLength(200);
            entity.Property(item => item.Description).HasMaxLength(2000);
            entity.Property(item => item.Price).HasPrecision(18, 2);
            entity.Property(item => item.CreatedAt).HasDefaultValueSql("GETUTCDATE()");
        });

        builder.Entity<ApplicationUser>()
            .Property(user => user.FullName)
            .HasMaxLength(150)
            .IsRequired();
    }
}
