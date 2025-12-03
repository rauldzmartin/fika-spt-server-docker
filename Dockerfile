FROM mcr.microsoft.com/dotnet/sdk:9.0-bookworm-slim AS build
ARG TARGETARCH

USER root
RUN apt update && apt install -y --no-install-recommends \
    curl \
    ca-certificates \
    git \
    git-lfs && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /tmp

ARG SPT_VERSION=4.0.2
ARG FIKA_VERSION=1.0.4
ENV SPT_VERSION=$SPT_VERSION
ENV FIKA_VERSION=$FIKA_VERSION

ARG SPT_BUILD_TYPE=RELEASE
ARG SPT_BUILD_CONFIG=Release

RUN git clone --depth 1 --branch $SPT_VERSION https://github.com/sp-tarkov/server-csharp.git spt
WORKDIR /tmp/spt
RUN git lfs pull

RUN if [ "$TARGETARCH" = "amd64" ]; then \
        RID=linux-x64; \
    elif [ "$TARGETARCH" = "arm64" ]; then \
        RID=linux-arm64; \
    else \
        echo "Unsupported architecture: $TARGETARCH" && exit 1; \
    fi && \
    dotnet publish ./SPTarkov.Server/SPTarkov.Server.csproj \
    -c $SPT_BUILD_CONFIG \
    -f net9.0 \
    -r $RID \
    -p:IncludeNativeLibrariesForSelfExtract=true \
    --self-contained false \
    -p:SptBuildType=$SPT_BUILD_TYPE \
    -p:SptVersion=$SPT_VERSION \
    -p:SptBuildTime=$( date +%Y%m%d ) \
    -p:SptCommit=$(git rev-parse --short HEAD) \
    -p:IsPublish=true
    
RUN rm -f SPTarkov.Server/bin/$SPT_BUILD_CONFIG/net9.0/*/publish/*.pdb && \
    mv SPTarkov.Server/bin/$SPT_BUILD_CONFIG/net9.0/*/publish /opt/build && \
    rm -rf /tmp/spt

FROM mcr.microsoft.com/dotnet/aspnet:9.0-bookworm-slim
COPY --from=build /opt/build /opt/build/SPT

RUN apt update && apt install -y --no-install-recommends \
    curl \
    aria2 \
    ca-certificates \
    unzip \
    7zip \
    vim \
    cron \
    exiftool \
    jq && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /opt/build

COPY entrypoint.sh /usr/bin/entrypoint
RUN sed -i 's/\r$//' /usr/bin/entrypoint
COPY scripts/backup.sh /usr/bin/backup
COPY scripts/download_unzip_install_mods.sh /usr/bin/download_unzip_install_mods
COPY data/cron/cron_backup_spt /etc/cron.d/cron_backup_spt

EXPOSE 6969
ENTRYPOINT ["/usr/bin/entrypoint"]
