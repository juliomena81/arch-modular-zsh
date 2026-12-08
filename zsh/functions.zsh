## pacman functions
## https://github.com/ohmyzsh/ohmyzsh/blob/master/plugins/archlinux/archlinux.plugin.zsh

function pacdisowned() {
    local tmp_dir db fs
    tmp_dir=$(mktemp --directory)
    db=$tmp_dir/db
    fs=$tmp_dir/fs

    trap "rm -rf $tmp_dir" EXIT

    pacman -Qlq | sort -u >"$db"

    find /etc /usr ! -name lost+found \
        \( -type d -printf '%p/\n' -o -print \) | sort >"$fs"

    comm -23 "$fs" "$db"

    rm -rf $tmp_dir
}

function pacmansignkeys() {
    local key
    for key in $@; do
        sudo pacman-key --recv-keys $key
        sudo pacman-key --lsign-key $key
        printf 'trust\n3\n' | sudo gpg --homedir /etc/pacman.d/gnupg \
            --no-permission-warning --command-fd 0 --edit-key $key
    done
}

if (($+commands[xdg - open])); then
    function pacweb() {
        if [[ $# = 0 || "$1" =~ '--help|-h' ]]; then
            local underline_color="\e[${color[underline]}m"
            echo "$0 - open the website of an ArchLinux package"
            echo
            echo "Usage:"
            echo "    $bold_color$0$reset_color ${underline_color}target${reset_color}"
            return 1
        fi

        local pkg="$1"
        local infos="$(LANG=C pacman -Si "$pkg")"
        if [[ -z "$infos" ]]; then
            return
        fi
        local repo="$(grep -m 1 '^Repo' <<<"$infos" | grep -oP '[^ ]+$')"
        local arch="$(grep -m 1 '^Arch' <<<"$infos" | grep -oP '[^ ]+$')"
        xdg-open "https://www.archlinux.org/packages/$repo/$arch/$pkg/" &>/dev/null
    }
fi

function paclist() {
    pacman -Qqe | xargs -I{} -P0 --no-run-if-empty pacman -Qs --color=auto "^{}\$"
}

# Check Arch Linux PGP Keyring before System Upgrade to prevent failure.
function upgrade() {
    sudo pacman -Sy
    echo ":: Checking Arch Linux PGP Keyring..."
    local installedver="$(LANG= sudo pacman -Qi archlinux-keyring | grep -Po '(?<=Version         : ).*')"
    local currentver="$(LANG= sudo pacman -Si archlinux-keyring | grep -Po '(?<=Version         : ).*')"
    if [ $installedver != $currentver ]; then
        echo " Arch Linux PGP Keyring is out of date."
        echo " Updating before full system upgrade."
        sudo pacman -S --needed --noconfirm archlinux-keyring
    else
        echo " Arch Linux PGP Keyring is up to date."
        echo " Proceeding with full system upgrade."
    fi
    if (($+commands[yay])); then
        yay -Su
    elif (($+commands[trizen])); then
        trizen -Su
    elif (($+commands[paru])); then
        paru -Su
    elif (($+commands[pacaur])); then
        pacaur -Su
    elif (($+commands[aura])); then
        sudo aura -Su
    else
        sudo pacman -Su
    fi
}

## Create directory and go to new directory

mkcd() {
    (($#)) || {
        print -u2 'uso: mkcd <directorio>'
        return 1
    }
    command mkdir -p -- "$1" && cd "$1"
}

## List archives and edit

fe() {
    local f
    f=$(fd -t f | fzf --height=~60% --reverse) || return
    ${EDITOR:-nvim} "$f"
}

## Copy content archive

cpfile() {
    (($#)) || {
        print -u2 'uso: cpfile <archivo>'
        return 1
    }
    if ! command -v wl-copy >/dev/null 2>&1; then
        print -u2 'wl-copy no disponible (instala wl-clipboard)'
        return 1
    fi
    bat -p -- "$1" | wl-copy
    print "'$1' copiado al portapapeles"
}

## Uncompress

x() {
    local f
    for f in "$@"; do
        [[ -f $f ]] || {
            print -u2 "no existe: $f"
            continue
        }
        local d=${f%.*}
        [[ -d $d ]] || command mkdir -p -- "$d"
        bsdtar -xf "$f" -C "$d" && print "→ $d/"
    done
}

## List process and kill

fkill() {
    local pid
    pid=$(ps -eo pid,comm --no-headers | fzf --height=~60% --reverse | awk '{print $1}') || return
    [[ -n $pid ]] && kill -"${1:-TERM}" "$pid"
}

## Cheat.sh

chtsh() {
    (($#)) || {
        print -u2 'uso: chtsh <tema>'
        return 1
    }
    curl -fsS --max-time 5 "https://cheat.sh/$*" | bat --style=plain ||
        print -u2 'Sin conexión a cheat.sh'
}

## Cheatsheets

cs() {
    local f
    f=$(cd ~/.config/cheatsheets && fd -e md | fzf --height=~60% --reverse) || return
    glow -p ~/.config/cheatsheets/"$f"
}

## Yazi

y() {
    if (($#)); then
        command yazi "$@"
    else
        command yazi
    fi
}

## Zellij

zj() {
    (($+commands[zellij])) || {
        print -u2 'zellij no está instalado'
        return 1
    }

    local line name choice action target laydir
    local -a rows f layouts

    laydir="${ZELLIJ_LAYOUT_DIR:-$HOME/.config/zellij/layouts}"
    layouts=(${laydir}/*.kdl(N:t:r))
    [[ -d /usr/share/zellij/layouts ]] && layouts+=(${/usr/share/zellij/layouts}/*.kdl(N:t:r))
    layouts=(${(u)layouts})

    # List of live sessions (names only)
    local -a sesiones
    sesiones=(${(f)"$(zellij list-sessions --short 2>/dev/null)"})

    if [[ $1 == (-l|--list) ]]; then
        print -r -- 'Layouts:'
        print -rl -- ${layouts/#/  }
        print -r -- 'Sesiones:'
        print -rl -- ${sesiones/#/  }
        ((${#layouts})) || print -r -- '  (ninguno)'
        ((${#sesiones})) || print -r -- '  (ninguna)'
        return 0
    fi

    if (($#)); then
        target=$1
        if ((${layouts[(Ie)$target]})) || [[ -f $target ]]; then
            if ((${sesiones[(Ie)$target]})); then
                zellij attach "$target"
            else
                zellij --layout "$target"
            fi
        elif ((${sesiones[(Ie)$target]})); then
            zellij attach "$target"
        else
            print -u2 "zj: no existe el layout ni la sesión '$target'"
            print -u2 "layouts disponibles: ${(j:, :)layouts}"
            return 1
        fi
        return
    fi

    # --- zj: menu -----------------------------------------------------
    # list-sessions format (0.46): "name with spaces [Created 2m ago] (current)"
    for line in "${(@f)$(zellij list-sessions --no-formatting 2>/dev/null)}"; do
        [[ -n $line ]] || continue
        name=${line%% \[*}
        [[ $name == $line ]] && name=${line%% \(*}
        [[ -n $name ]] || continue
        if [[ $line == *EXITED* ]]; then
            rows+=("attach"$'\t'"$name"$'\t'"$name"$' (exited)')
        else
            rows+=("attach"$'\t'"$name"$'\t'"$name")
        fi
    done

    for name in $layouts; do
        rows+=("new"$'\t'"$name"$'\t'"Layout: $name")
    done
    rows+=("new"$'\t'""$'\t'"Sesión limpia")
    rows+=("shell"$'\t'""$'\t'"Salir sin hacer nada")

    choice=$(print -rl -- "${rows[@]}" | fzf --delimiter='\t' --with-nth='3..' \
        --height=~60% --reverse --header='Zellij  (zj -l para listar)' --prompt='> ') || return 0
    f=("${(@ps:\t:)choice}")
    action=$f[1]
    target=$f[2]

    case $action in
    attach)
        zellij attach "$target"
        ;;
    new)
        if [[ -n $target ]]; then
            if ((${sesiones[(Ie)$target]})); then
                zellij attach "$target"
            else
                zellij --layout "$target"
            fi
        else
            zellij
        fi
        ;;
    shell) return 0 ;;
    esac
}
