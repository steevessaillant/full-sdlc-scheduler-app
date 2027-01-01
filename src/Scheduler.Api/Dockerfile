# Build context: the repository root (see docker-compose.yml).
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /repo
COPY global.json Directory.Build.props Directory.Packages.props ./
COPY src/Scheduler.Domain/*.csproj src/Scheduler.Domain/
COPY src/Scheduler.Application/*.csproj src/Scheduler.Application/
COPY src/Scheduler.Contracts/*.csproj src/Scheduler.Contracts/
COPY src/Scheduler.Infrastructure/*.csproj src/Scheduler.Infrastructure/
COPY src/Scheduler.Api/*.csproj src/Scheduler.Api/
RUN dotnet restore src/Scheduler.Api
COPY src/ src/
RUN dotnet publish src/Scheduler.Api --no-restore -c Release -o /app

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app .
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080
ENTRYPOINT ["dotnet", "Scheduler.Api.dll"]
