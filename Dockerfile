# Build the Vue/Vite dashboard
FROM node:22-alpine AS spa-build
WORKDIR /src/SimpleRDBMSRestfulAPI/wwwroot/dashboard
COPY src/SimpleRDBMSRestfulAPI/wwwroot/dashboard/package*.json ./
RUN npm ci --no-audit --no-fund
COPY src/SimpleRDBMSRestfulAPI/wwwroot/dashboard ./
RUN npm run build-only

# Build and publish the .NET API (with the dashboard included)
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
ARG BUILD_CONFIGURATION=Release
WORKDIR /src
COPY src/SimpleRDBMSRestfulAPI/SimpleRDBMSRestfulAPI.csproj src/SimpleRDBMSRestfulAPI/nuget.config SimpleRDBMSRestfulAPI/
RUN dotnet restore SimpleRDBMSRestfulAPI/SimpleRDBMSRestfulAPI.csproj
COPY src/SimpleRDBMSRestfulAPI ./SimpleRDBMSRestfulAPI
COPY --from=spa-build /src/SimpleRDBMSRestfulAPI/wwwroot/dashboard/dist ./SimpleRDBMSRestfulAPI/wwwroot/dashboard/dist
RUN dotnet publish SimpleRDBMSRestfulAPI/SimpleRDBMSRestfulAPI.csproj -c $BUILD_CONFIGURATION -o /app/publish /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app
ENV ASPNETCORE_ENVIRONMENT=Production \
    RDBMS_API_DATA_DIR=/app/data \
    ASPNETCORE_URLS=http://+:5000
EXPOSE 5000
VOLUME ["/app/data"]
COPY --from=build --chown=$APP_UID /app/publish .
# Writable folder for logs, credentials.enc, secret.key and the generated api-key.txt (mount a volume here)
RUN mkdir -p /app/data && chown $APP_UID /app/data
USER $APP_UID
ENTRYPOINT ["dotnet", "SimpleRDBMSRestfulAPI.dll"]
