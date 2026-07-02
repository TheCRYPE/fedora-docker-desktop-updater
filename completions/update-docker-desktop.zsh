#compdef update-docker-desktop

_update_docker_desktop() {
    local -a opts
    opts=(
        '-c[Check if a new version is available without updating]'
        '--check[Check if a new version is available without updating]'
        '-f[Force download and update, skipping the check]'
        '--force[Force download and update, skipping the check]'
        '-h[Show help message and exit]'
        '--help[Show help message and exit]'
        '-v[Show version information and exit]'
        '--version[Show version information and exit]'
        '-y[Assume yes to all prompts]'
        '--yes[Assume yes to all prompts]'
        '--check-system[Run pre-flight system compatibility checks]'
        '--uninstall[Uninstall Docker Desktop and clean all configs/data]'
        '--uninstall-script[Uninstall this update script, completions, cache, and logs]'
        '--install-completions[Install Bash and Zsh tab completions from GitHub]'
        '--no-restart[Do not restart Docker Desktop after the update]'
        '--restart[Force restart Docker Desktop after the update]'
        '--no-self-update[Skip checking and updating this script from GitHub]'
    )
    _arguments : $opts
}

_update_docker_desktop "$@"
