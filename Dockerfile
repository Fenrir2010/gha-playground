# Keep the SDK tag in step with global.json; see "Upgrading the .NET SDK" in README.md.
FROM mcr.microsoft.com/dotnet/sdk:10.0.405 AS build
WORKDIR /source

# Restore in its own layer, so it's only repeated when packages or build settings change.
COPY global.json Directory.Build.props ./
COPY src/Playground.Api/Playground.Api.csproj src/Playground.Api/packages.lock.json src/Playground.Api/
RUN dotnet restore src/Playground.Api --locked-mode

COPY src/ src/
# Set by release.yml. Declared after the restore so a new version doesn't repeat it.
ARG VERSION=0.0.0-local
RUN dotnet publish src/Playground.Api --no-restore -c Release -o /app -p:UseAppHost=false -p:Version=$VERSION

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app .
# Non-root user provided by the base image, which also sets the port to 8080.
USER $APP_UID
EXPOSE 8080
ENTRYPOINT ["dotnet", "Playground.Api.dll"]
