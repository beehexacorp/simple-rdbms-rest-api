using System;
using System.Reflection;
using SimpleRDBMSRestfulAPI.Settings;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;

namespace SimpleRDBMSRestfulAPI
{
    public class ApplicationDbContext : DbContext
    {
        //Vault
        //End Vault
        public DbSet<ConnectionInfoModel> ConnectionInfo { get; set; }
        public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
        : base(options)
        {
        }
        protected override void OnModelCreating(ModelBuilder builder)
        {
            base.OnModelCreating(builder);
            builder.ApplyConfigurationsFromAssembly(Assembly.GetExecutingAssembly());

            builder.Entity<ConnectionInfoModel>()
                .Property(x => x.Id)
                .HasColumnType("uuid")
                .ValueGeneratedOnAdd()
                .HasDefaultValueSql("uuid_generate_v4()")
                .IsRequired();
            builder.Entity<ConnectionInfoModel>()
                .Property(x => x.CreatedAt)
                .HasColumnType("int8")
                .ValueGeneratedOnAdd()
                .HasDefaultValueSql("FLOOR(EXTRACT(EPOCH FROM NOW()) * 1000)")
                .IsRequired();
            builder.Entity<ConnectionInfoModel>()
                .Property(x => x.UpdatedAt)
                .HasColumnType("int8")
                .ValueGeneratedOnAddOrUpdate()
                .HasDefaultValueSql("FLOOR(EXTRACT(EPOCH FROM NOW()) * 1000)")
                .IsRequired();
            builder.Entity<ConnectionInfoModel>()
                .Property(x => x.DbType)
                .HasConversion<string>()
                .IsRequired();
        }
    }
    public class DesignTimeDbContextFactory : IDesignTimeDbContextFactory<ApplicationDbContext>
    {
        ApplicationDbContext IDesignTimeDbContextFactory<ApplicationDbContext>.CreateDbContext(string[] args)
        {
            DotNetEnv.Env.Load();
            var connectionString = MetadataDbConnectionString.Build(new EnvReader());

            var optionsBuilder = new DbContextOptionsBuilder<ApplicationDbContext>();
            optionsBuilder.UseNpgsql(connectionString);
            return new ApplicationDbContext(optionsBuilder.Options);
        }
    }
}