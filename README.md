# syncthingez

A lightweight helper script to simplify common **Syncthing CLI** workflows, such as sharing folders between devices using predefined device aliases.

## 💡 Why make this tool?
The Syncthing CLI is so verbose! Also there is no easy way to setup an alias for different devices in the CLI. I wanted to easily add folders and share them out to different devices to sync files between my Windows/Linux/Steam Deck gaming machines.

Example cli usage:
```bash
syncthing cli config folders add --id PS2-States --path /home/USERNAME/Documents/Syncthing/PS2-States --label PS2-States
syncthing cli config folders Dolphin-Saves devices add --device-id Q7M9D2K-LA4X5PV-8RZFTQN-JE6W3KS-BN0P7A2-YVMDX4H-TKQ9L5E-C8R6ZPW
```

---

## 📦 Prerequisites

- **Syncthing** installed and running
- Access to the `syncthing` CLI
- Bash-compatible shell

---

## ⚙️ Initial Setup

### 1️⃣ Create the configuration directory
```bash
# Setup devices ID aliases in devices.conf.example first
mkdir -p ~/.config/syncthingez
cp devices.conf.example ~/.config/syncthingez/devices.conf
nano ~/.config/syncthingez/devices.conf

# Make executable
chmod +x ./syncthingez

# (Optional) Add it to your PATH:
mkdir -p ~/.local/bin
cp syncthingez ~/.local/bin/
```

## 🚀 Usage
```bash
Usage:
  ./syncthingez --id

  Folders commands:
    ./syncthingez folders list
    ./syncthingez folders -l

    ./syncthingez folders add "{PATH/TO/FOLDER}" {FOLDER_ID}
    ./syncthingez folders -a "{PATH/TO/FOLDER}" {FOLDER_ID}

    ./syncthingez folders share {FOLDER_ID} {DEVICE_ID_OR_ALIAS}
    ./syncthingez folders rm {FOLDER_ID}

  Devices commands:
    ./syncthingez devices list
    ./syncthingez devices -l
```

## 🧪 Example Runs

```bash
# Create new folder in Syncthing
# Set path to target folder
# Set folder label to PS2-Saves
./syncthingez folders add /home/USERNAME/Documents/Syncthing/PS2-Saves PS2-Saves

# Share PS2-Saves folder to Steam Deck machine 
# Devices are set in ~/.config/syncthingez/devices.conf
./syncthingez folders share PS2-Saves steamdeck

# List folders setup in Syncthing
./syncthingez devices list

# Remove folder from Syncthing
./syncthingez folders rm PS2-Saves
```

