using Microsoft.EntityFrameworkCore;
using SimpleRDBMSRestfulAPI.Settings;

namespace SimpleRDBMSRestfulAPI;

public sealed class DbFactory(IEnvReader environment, ILoggerFactory loggerFactory)
{
    public ApplicationDbContext CreateMetadataContext(bool read = false)
    {
        var options = new DbContextOptionsBuilder<ApplicationDbContext>()
            .UseNpgsql(MetadataDbConnectionString.Build(environment, read))
            .UseLoggerFactory(loggerFactory)
            .Options;
        return new ApplicationDbContext(options);
    }
}
