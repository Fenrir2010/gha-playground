# gha-playground

A small ASP.NET Core minimal API used as a playground for GitHub Actions.

## Layout

```
Playground.slnx                 Solution
Directory.Build.props           Shared MSBuild settings (NuGet lock files)
global.json                     Pinned .NET SDK version
Dockerfile                      Container image for the API
src/Playground.Api/             Minimal API
tests/Playground.Api.Tests/     xUnit integration tests (WebApplicationFactory)
web/                            Static front end (GitHub Pages)
```

## Prerequisites

- [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0)

## Run

```sh
dotnet run --project src/Playground.Api
```

The API listens on `http://localhost:5031` (or `https://localhost:7162` with `--launch-profile https`).

| Endpoint               | Description                                |
| ---------------------- | ------------------------------------------ |
| `GET /health`          | Health check; returns `200` with `Healthy` |
| `GET /weatherforecast` | Sample data from the project template      |
| `GET /openapi/v1.json` | OpenAPI document (Development only)        |

`src/Playground.Api/Playground.Api.http` has ready-made requests for the endpoints.

## Test

```sh
dotnet test Playground.slnx
```

The tests host the API in memory with `WebApplicationFactory<Program>`, so nothing needs to be running.

## Front end

`web/` is plain HTML, CSS and JavaScript with no build step. Changes merged to `main` are deployed to GitHub Pages by `.github/workflows/pages.yml`. To preview it locally, open `web/index.html` in a browser.

## NuGet lock files

Every project has a committed `packages.lock.json`, so restores are reproducible.

- After adding or updating a package, run `dotnet restore` and commit the updated `packages.lock.json`.
- When `CI=true` (GitHub Actions sets it), restore runs in locked mode and fails if a lock file is out of date.

## Upgrading the .NET SDK

The SDK version is written in two places, because a Dockerfile can't read `global.json`. Change both together:

1. `global.json`: `sdk.version`, which local builds and CI use.
2. `Dockerfile`: the `mcr.microsoft.com/dotnet/sdk` tag.

Then install that SDK locally and check both builds:

```sh
dotnet test Playground.slnx
docker build -t gha-playground:local .
```

If the image's SDK is older than `global.json` asks for, or from a different feature band (10.0.4xx and 10.0.5xx are different bands), the image build fails with an SDK not found error.

For a new major version of .NET, also update `TargetFramework` in both projects, the `mcr.microsoft.com/dotnet/aspnet` tag in the `Dockerfile` and the `Microsoft.AspNetCore.*` packages. Then run `dotnet restore` and commit the updated lock files.
