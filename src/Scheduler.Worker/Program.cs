using Scheduler.Application;
using Scheduler.Infrastructure;

var builder = Host.CreateApplicationBuilder(args);

builder.Services.AddApplication();
builder.Services.AddInfrastructure();

builder.Build().Run();
