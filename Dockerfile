# syntax=docker/dockerfile:1
FROM node:22-bookworm-slim AS dashboard
WORKDIR /build/dashboard
COPY src/SimpleRDBMSRestfulAPI/wwwroot/dashboard/package*.json ./
RUN npm ci
COPY src/SimpleRDBMSRestfulAPI/wwwroot/dashboard/ ./
RUN npm run build

FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /build
COPY global.json ./
COPY src/SimpleRDBMSRestfulAPI/SimpleRDBMSRestfulAPI.csproj src/SimpleRDBMSRestfulAPI/nuget.config ./
RUN dotnet restore --configfile nuget.config
COPY src/SimpleRDBMSRestfulAPI/ ./
COPY --from=dashboard /build/dashboard/dist/ ./wwwroot/dashboard/dist/
RUN dotnet publish --no-restore -c Release -o /publish

FROM mcr.microsoft.com/dotnet/aspnet:11.0 AS runtime
USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends unixodbc \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir /data \
    && chown "$APP_UID" /data
WORKDIR /data
COPY --from=build /publish/ /app/
USER $APP_UID
ENV ASPNETCORE_URLS=http://+:5000
EXPOSE 5000
ENTRYPOINT ["dotnet", "/app/SimpleRDBMSRestfulAPI.dll", "--contentRoot", "/app"]
