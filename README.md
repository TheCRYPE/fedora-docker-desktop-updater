# DNF Docker Desktop Updater

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Bash Shell](https://img.shields.io/badge/shell-bash-blue.svg)](https://www.gnu.org/software/bash/)

Docker Desktop for Linux on DNF-based distributions (Fedora, RHEL, Rocky Linux, AlmaLinux, CentOS Stream, etc.) does not have an official DNF repository. To update it, users must manually download the large (~400MB) RPM package and run `dnf install` on it.

This bash script automates that entire process safely, checking if a new version is actually available before downloading, handling process stopping/starting, and providing standard CLI flags.

---

## Features

- ⚡ **Bandwidth Friendly (ETag Caching)**: Performs a lightweight `HEAD` request to check if the remote installer has changed since the last update. Avoids downloading the ~400MB RPM if you are already up to date.
- 🔄 **Smart Service Restart**: Accurately tracks if Docker Desktop was open or closed prior to the update. If Docker Desktop was open (via systemd or GUI/backend processes), it is automatically reopened after updating. If it was closed, it remains closed.
- ⌨️ **Automatic Tab Completions**: Automatically configures Bash and Zsh autocompletions out-of-the-box upon script execution.
- ⚙️ **Lingering Process Cleanup**: Force-kills hung `com.docker.backend` and related processes to prevent DNF installation locks or runtime issues.
- 🔄 **Self Updater**: Automatically checks if a new version of the updater script is available on GitHub and updates itself before executing (can be bypassed with `--no-self-update`).
- 🧹 **Clean Uninstaller (`--uninstall`)**: Completely removes the Docker Desktop RPM, cleans up systemd service configuration, and deletes config/data directories and VMs.
- 🩺 **System Pre-flight Checks (`--check-system`)**: Checks KVM/nested virtualization kernel modules, user permissions for `/dev/kvm`, and total system RAM to ensure compatibility.
- 📝 **File Logging**: Automatically logs all update status details to a local log file (`~/.local/state/update-docker-desktop/updater.log`), stripping terminal escape codes.
- 🌐 **Offline Protection**: Gracefully detects if the system is offline and skips the update checks cleanly without interrupting running services.
- 🛠️ **CLI Flags**: Support for update checking, forced updates, help screens, uninstalls, virtualization diagnostics, and custom service-restart behaviors.
- 🔒 **User/Root Safety**: Handles execution as both a normal user (requesting `sudo` only for DNF installation) and as root (adjusting cache directory paths and skipping user-level systemd restarts with a warning).

---

## Installation

### Method 1: Local User Installation (Recommended)

Install the script to your local user binary directory. This is recommended since the script manages your user-level `docker-desktop` systemd service:

```bash
# 1. Create the bin directory if it doesn't exist
mkdir -p ~/.local/bin

# 2. Download the script
curl -sSL https://raw.githubusercontent.com/TheCRYPE/dnf-docker-desktop-updater/main/update-docker-desktop -o ~/.local/bin/update-docker-desktop

# 3. Make it executable
chmod +x ~/.local/bin/update-docker-desktop
```

*Note: Ensure `~/.local/bin` is in your `$PATH` environment variable.*

### Method 2: System-wide Installation

```bash
# 1. Download to /usr/local/bin
sudo curl -sSL https://raw.githubusercontent.com/TheCRYPE/dnf-docker-desktop-updater/main/update-docker-desktop -o /usr/local/bin/update-docker-desktop

# 2. Make it executable
sudo chmod +x /usr/local/bin/update-docker-desktop
```

---

## Usage

Simply run the script to check and perform updates:

```bash
update-docker-desktop
```

### Options

```text
Usage: update-docker-desktop [OPTIONS]

Updater script for Docker Desktop on DNF-based Linux (Fedora, RHEL, Rocky, Alma, etc.).

Options:
  -c, --check          Check if a new version is available without updating.
                       Exits with 0 if up to date, 2 if an update is available.
  -f, --force          Force download and update, skipping the update check.
  -h, --help           Show this help message and exit.
  -v, --version        Show version information and exit.
  -y, --yes            Assume yes to all prompts (useful for automation).
  --check-system       Run pre-flight system compatibility checks and exit.
  --uninstall          Uninstall Docker Desktop and clean up all configs/data.
  --uninstall-script   Uninstall this update script, completions, cache, and logs from the system.
  --install-completions Install Bash and Zsh tab completions.
  --no-restart         Do not restart Docker Desktop after the update.
  --restart            Force restart Docker Desktop after the update, even if it wasn't running.
  --no-self-update     Skip checking and applying updates to this script itself from GitHub.
```

---

## Automatic / Scheduled Updates

Since the script requires root privileges to install the RPM package via `dnf`, automating it requires handling `sudo` password prompts.

### 1. Enable Passwordless Sudo for the Updater (Recommended)

You can allow your user to run the updater script without a password prompt.

Run `sudo visudo -f /etc/sudoers.d/docker-desktop-updater` and add the following line (replace `yourusername` with your Fedora username):

```text
yourusername ALL=(ALL) NOPASSWD: /usr/local/bin/update-docker-desktop
```
*(If you installed it locally, replace `/usr/local/bin/update-docker-desktop` with `/home/yourusername/.local/bin/update-docker-desktop`)*

### 2. Configure a Cron Job

With passwordless sudo configured, you can set up a user cron job to automatically check and update Docker Desktop every day at 12:00 PM.

Open your user crontab:
```bash
crontab -e
```

Add the following line:
```text
0 12 * * * sudo /usr/local/bin/update-docker-desktop --no-restart > /dev/null 2>&1
```

*(Note: We use `--no-restart` in background automated jobs to prevent sudden VM interruptions while you might be actively using Docker containers, or you can omit it if you prefer automatic restarts.)*
---

## Tab Completions

Tab completions for both `bash` and `zsh` are **automatically configured out-of-the-box** whenever `update-docker-desktop` executes.

If you ever need to explicitly reinstall or refresh autocompletions, simply run:

```bash
update-docker-desktop --install-completions
```

### Manual Installation

If you prefer to configure completions manually:

#### Bash
Copy the completion file into your bash completion directory:
```bash
sudo cp completions/update-docker-desktop.bash /etc/bash_completion.d/update-docker-desktop
source ~/.bashrc
```

#### Zsh
Copy the completion script into your `$fpath` as `_update-docker-desktop`:
```bash
mkdir -p ~/.zsh/completions
cp completions/update-docker-desktop.zsh ~/.zsh/completions/_update-docker-desktop
```
Then add the folder to your `~/.zshrc` (before `compinit` is called):
```zsh
fpath=(~/.zsh/completions $fpath)
autoload -U compinit && compinit
```
---

## Uninstalling the Updater Script

To completely remove the updater script, completions, cache files, and logs from your system, run:

```bash
update-docker-desktop --uninstall-script
```

To skip the interactive confirmation prompt (e.g. in scripts):

```bash
update-docker-desktop --uninstall-script --yes
```

---

## License

This project is licensed under the [MIT License](LICENSE).
