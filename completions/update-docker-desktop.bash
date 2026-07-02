# update-docker-desktop bash completion

_update_docker_desktop() {
    local cur prev opts
    COMPREPLY=()
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"
    opts="-c --check -f --force -h --help -v --version -y --yes --check-system --uninstall --uninstall-script --install-completions --no-restart --restart --no-self-update"

    if [[ ${cur} == -* ]] ; then
        COMPREPLY=( $(compgen -W "${opts}" -- ${cur}) )
        return 0
    fi
}
complete -F _update_docker_desktop update-docker-desktop
