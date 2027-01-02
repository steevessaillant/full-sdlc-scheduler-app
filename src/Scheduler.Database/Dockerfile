# One-shot job: builds the .dacpac and publishes it to the SQL Server in $SQL_SERVER.
# Build context: the repository root (see docker-compose.yml).
FROM mcr.microsoft.com/dotnet/sdk:10.0
WORKDIR /repo
RUN dotnet tool install --global microsoft.sqlpackage
ENV PATH="$PATH:/root/.dotnet/tools"
COPY global.json Directory.Build.props Directory.Packages.props ./
COPY src/Scheduler.Database/ src/Scheduler.Database/
RUN dotnet build src/Scheduler.Database -c Release
# The server certificate is a self-signed development one.
CMD ["sh", "-c", "sqlpackage /Action:Publish /SourceFile:src/Scheduler.Database/bin/Release/Scheduler.Database.dacpac /TargetConnectionString:\"Server=$SQL_SERVER;Database=scheduler;User Id=sa;Password=$MSSQL_SA_PASSWORD;TrustServerCertificate=True\""]
