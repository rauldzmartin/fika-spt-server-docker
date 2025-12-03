# Fika SPT Server Docker - Multi-Arch + NarcoNet Support

Fork of [105PM/fika-spt-server-docker](https://github.com/105PM/fika-spt-server-docker) (ARM64) based on [zhliau/fika-spt-server-docker](https://github.com/zhliau/fika-spt-server-docker), with enhanced multi-architecture support and NarcoNet compatibility fixes.

## 🎯 Main Changes

### ✅ Multi-Architecture Support
- **AMD64** (local development on Windows/Linux)
- **ARM64** (deployment on Oracle Cloud / Raspberry Pi)
- Automatic architecture detection via `$TARGETARCH`
- Dynamic Runtime Identifier (RID) for .NET compilation

### ✅ NarcoNet Compatibility
- **Automatic symlink** `/opt/BepInEx` → `/opt/server/BepInEx`
- Fixes relative path resolution (`../BepInEx/plugins`) for NarcoNet mod
- Enables automatic client mod synchronization server → client
- **Note**: NarcoNet is **not included** - must be installed manually

### ✅ Dynamic Fika Updates
- `FIKA_VERSION=latest` automatically resolves latest version from GitHub API
- No need to manually update `docker-compose.yml`

## 🚀 Quick Start

### Local Build (AMD64)
```bash
docker build --build-arg SPT_VERSION=4.0.4 -t spt-server .
```

### ARM64 Build (Oracle Cloud)
```bash
docker buildx build --platform linux/arm64 --build-arg SPT_VERSION=4.0.4 -t spt-server .
```

### Docker Compose
```yaml
services:
  fika-server:
    image: spt-server
    container_name: syncmymods-fika-server-1
    environment:
      - UID=1000
      - GID=1000
      - SPT_VERSION=4.0.4
      - FORCE_SPT_VERSION=4.0.4-40087-b1d80b3
      - FIKA_VERSION=latest # ← Auto-update to latest
      - AUTO_UPDATE_SPT=false
      - AUTO_UPDATE_FIKA=true
      - INSTALL_FIKA=true
      - LISTEN_ALL_NETWORKS=true
      - TAKE_OWNERSHIP=true
      - CHANGE_PERMISSIONS=true
      - ENABLE_PROFILE_BACKUPS=true
    ports:
      - "6969:6969"
    volumes:
      - ./server:/opt/server
    restart: unless-stopped
```

### Start Server
```bash
docker-compose up -d
docker-compose logs -f
```

## 📦 NarcoNet Setup (Optional)

**Note**: This setup is only needed if you want to use the NarcoNet mod for automatic client-side mod synchronization.

### Server
1. Install NarcoNet mod in `server/SPT/user/mods/NarcoNet-Server/`
2. Symlink `/opt/BepInEx` is created automatically on startup

### Client (Windows)
1. Download [NarcoNet Release](https://github.com/madmanbeavisx/NarcoNet/releases/latest)
2. Install:
   - Plugin: `BepInEx/plugins/MadManBeavis-NarcoNet/`
   - Updater: `NarcoNet.Updater.exe` (game root)
3. Connect to server - NarcoNet will sync mods automatically

## 🔧 Technical Modifications

### `Dockerfile`
- Dynamic Runtime Identifier: `linux-${RID}` based on `TARGETARCH`
- Multi-arch base images: `mcr.microsoft.com/dotnet/sdk:9.0-bookworm-slim`
- CRLF fix for `entrypoint.sh`: `sed -i 's/\r$//'`

### `entrypoint.sh`
```bash
# Symlink for NarcoNet compatibility
if [ ! -L /opt/BepInEx ] && [ -d $mounted_dir/BepInEx ]; then
    echo "Creating BepInEx symlink for NarcoNet compatibility"
    ln -sf $mounted_dir/BepInEx /opt/BepInEx
fi

# Dynamic Fika latest resolution
if [ "$requested_fika_version" = "latest" ]; then
    fika_version=$(curl -s https://api.github.com/repos/project-fika/Fika-Server-CSharp/releases/latest | jq -r .tag_name | sed 's/^v//')
fi
```

## 🌍 Oracle Cloud Deployment (ARM64)

1. **Multi-arch build**:
   ```bash
   docker buildx create --use
   docker buildx build --platform linux/arm64 --build-arg SPT_VERSION=4.0.4 -t spt-server --load .
   ```

2. **Export image**:
   ```bash
   docker save spt-server:latest | gzip > spt-server-arm64.tar.gz
   ```

3. **Transfer to Oracle Cloud**:
   ```bash
   scp spt-server-arm64.tar.gz ubuntu@<ORACLE_IP>:/home/ubuntu/
   ```

4. **Load on Oracle Cloud**:
   ```bash
   ssh ubuntu@<ORACLE_IP>
   docker load < spt-server-arm64.tar.gz
   docker-compose up -d
   ```

## ✅ Verified

- ✅ SPT 4.0.4
- ✅ Fika 1.0.6 (auto-update)
- ✅ NarcoNet 1.0.2
- ✅ Windows client ↔ Docker Ubuntu ARM64 server synchronization
- ✅ Multi-architecture (AMD64 local, ARM64 cloud)

## 🔀 Differences from Upstream

This fork adds:
- ✅ Multi-architecture support (AMD64/ARM64)
- ✅ NarcoNet mod compatibility fix (BepInEx symlink) - **mod not included, install manually**
- ✅ Fika latest version auto-resolution via GitHub API

If you only need the base server without these features, use the [original repo](https://github.com/zhliau/fika-spt-server-docker).

## 📚 Original Documentation

For more details about the base project, see the [original README](https://github.com/zhliau/fika-spt-server-docker).

## 🙏 Credits

- [105PM/fika-spt-server-docker](https://github.com/105PM/fika-spt-server-docker) - ARM64 fork used as base
- [zhliau/fika-spt-server-docker](https://github.com/zhliau/fika-spt-server-docker) - Original project
- [SPT-AKI Team](https://dev.sp-tarkov.com/) - Single Player Tarkov
- [Project Fika](https://github.com/project-fika) - Multiplayer mod
- [MadManBeavis](https://github.com/madmanbeavisx) - NarcoNet mod
