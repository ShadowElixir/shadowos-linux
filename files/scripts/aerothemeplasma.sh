#!/usr/bin/env bash
set -oue pipefail

mkdir -p /tmp/win7theme/
cd /tmp/win7theme/

# fonts (script by github.com/winblues)
git clone --depth=1 --single-branch https://github.com/mrbvrz/segoe-ui-linux
mkdir -p /usr/share/fonts/Microsoft/TrueType/SegoeUI/
mv segoe-ui-linux/font/* /usr/share/fonts/Microsoft/TrueType/SegoeUI
fc-cache -f /usr/share/fonts/Microsoft/TrueType/SegoeUI/

# plymouth
git clone --depth=1 --single-branch https://github.com/furkrn/PlymouthVista
cd PlymouthVista

bash compile.sh

## force it to use windows 7 theme
bash pv_conf.sh -s UseLegacyBootScreen -v 0
bash pv_conf.sh -s UseShadow -v 1
bash pv_conf.sh -s AuthuiStyle -v 7
bash pv_conf.sh -s Pref -v 2

bash gen_blur.sh
bash install.sh -s -n -o -q
plymouth-set-default-theme PlymouthVista

## fixes copyright symbol
mkdir -p /etc/dracut.conf.d/
echo 'omit_dracutmodules+=" plymouth "' > /etc/dracut.conf.d/omit-plymouth.conf

cd ..

# theme
## theme dependencies
# fetch -devel packages matching the image's exact builds from Fedora Koji
# install kvantum first so it and its dependencies are kept
dnf install -y kvantum --setopt=disable_excludes=* --setopt=best=False
rpm -qa --qf '%{NAME}.%{ARCH}\n' | sort -u > /tmp/win7theme/before.txt
dnf install -y createrepo_c koji
KOJI=/tmp/koji; mkdir -p "$KOJI"; ARCH=$(uname -m)
# Fedora's signing key, so downloaded packages are verified
KEYFILE=/usr/share/pki/rpm-gpg/RPM-GPG-KEY-fedora-$(rpm -E %fedora)-primary
KEY=$(gpg --show-keys --with-colons "$KEYFILE" | awk -F: '/^pub/ && !k {k=tolower(substr($5,9))} END {print k}')
DEVELS=$(dnf -q repoquery --setopt=disable_excludes=* --qf '%{name} %{sourcerpm}\n' '*-devel' |
    sed -E 's/-[^-]+-[^-]+\.src\.rpm$//' | sort -u)
while read -r srpm; do
    nvr=${srpm%.src.rpm}; rel=${nvr##*-}; nv=${nvr%-*}; ver=${nv##*-}; src=${nv%-*}
    for pkg in $(awk -v s="$src" '$2 == s {print $1}' <<< "$DEVELS"); do
        (cd "$KOJI" && { koji download-build --key="$KEY" --rpm "$pkg-$ver-$rel.$ARCH" ||
            koji download-build --key="$KEY" --rpm "$pkg-$ver-$rel.noarch"; }) ||
        echo "not on Koji: $pkg-$ver-$rel"
    done
done < <(rpm -qa --qf '%{SOURCERPM}\n' | grep -E '^(kf6|qt6|plasma|libplasma|kwin|kdecoration|layer-shell-qt|libksysguard|kglobalacceld|kscreenlocker)-' | sort -u)
createrepo_c "$KOJI"

# list installed KF6/Qt/Plasma packages so dnf keeps their versions
mapfile -t PIN < <(rpm -qa --qf '%{NAME}-%{VERSION}\n' 'kf6-*' 'qt6-*' 'plasma-*' 'libplasma*' 'kwin*')

dnf install -y gcc gcc-c++ cmake make extra-cmake-modules plasma-workspace-devel libksysguard-devel unzip kvantum qt6-qtmultimedia-devel qt6-qt5compat-devel libplasma-devel qt6-qtbase-devel qt6-qtwayland-devel plasma-activities-devel kf6-kpackage-devel kf6-kglobalaccel-devel qt6-qtsvg-devel wayland-devel plasma-wayland-protocols kf6-ksvg-devel kf6-kcrash-devel kf6-kguiaddons-devel kf6-kcmutils-devel kf6-kio-devel kdecoration-devel kf6-ki18n-devel kf6-knotifications-devel kf6-kirigami-devel kf6-kiconthemes-devel gmp-ecm-devel kf5-plasma-devel libepoxy-devel kwin-devel kf6-karchive kf6-karchive-devel plasma-wayland-protocols-devel qt6-qtbase-private-devel qt6-qtbase-devel kf6-knewstuff-devel kf6-knotifyconfig-devel kf6-attica-devel kf6-krunner-devel kf6-kdbusaddons-devel kf6-sonnet-devel plasma5support-devel plasma-activities-stats-devel polkit-qt6-1-devel qt-devel libdrm-devel kf6-kitemmodels-devel kf6-kstatusnotifieritem-devel kf6-frameworkintegration-devel wayland-protocols-devel kscreenlocker-devel ninja-build layer-shell-qt-devel kf6-kglobalaccel-devel kglobalacceld-devel "${PIN[@]}" --setopt=disable_excludes=* --setopt=best=False --repofrompath=koji,/tmp/koji --setopt=koji.priority=1 --setopt=koji.gpgcheck=1 --setopt=koji.gpgkey=file://$KEYFILE

git clone https://gitgud.io/aeroshell/atp/aerothemeplasma.git aerothemeplasma
cd aerothemeplasma

## install a different version of the theme depending on the plasma version
PLASMA_VER=$(rpm -q --qf '%{VERSION}' plasma-workspace | cut -d. -f1,2)
if git checkout "Plasma/${PLASMA_VER}"; then
    echo "Using Plasma/${PLASMA_VER}"
else
    echo "No Plasma/${PLASMA_VER} ref found, staying on default branch" >&2
fi

## fake sudo
function sudo() { "$@"; }
export -f sudo

CMAKE_GENERATOR=Ninja LIBEXEC_DIR=libexec UAC_LIBEXEC_DIR=libexec/kf6 bash install.sh --skip-x11

cd ..

# execbin
git clone --depth=1 --single-branch https://gitgud.io/catpswin56/execbin
cd execbin
bash install.sh --ninja
bash add_rule.sh
cd ..

## removing fake sudo
unset -f sudo

# gtk theme
git clone --depth=1 --single-branch https://gitgud.io/Gamer95875/Windows-7-Better /etc/skel/.themes/Windows-7-Better
ln -s ../.themes/Windows-7-Better/gtk-4.0 /etc/skel/.config/gtk-4.0
chmod +x /usr/libexec/topgrade/windows-7-gtk-theme-update
mkdir -p /etc/ublue-os
[ -f /etc/ublue-os/topgrade.toml ] || touch /etc/ublue-os/topgrade.toml
echo '"Windows 7 GTK Theme" = "/usr/libexec/topgrade/windows-7-gtk-theme-update"' >> /etc/ublue-os/topgrade.toml

CONFIG=""
for f in /usr/share/bazzite-updater/config.ini /etc/bazzite-updater/config.ini; do
    [[ -f "$f" ]] && CONFIG="$f" && break
done
APPEND=" \&\& /usr/libexec/topgrade/windows-7-gtk-theme-update"

if [[ -z "$CONFIG" ]]; then
    echo "WARNING: bazzite-updater config.ini not found, skipping." >&2
elif grep -qP "^systemUpdateCommand=.*windows-7-gtk-theme-update" "$CONFIG"; then
    echo "Already patched, skipping."
elif grep -qP "^systemUpdateCommand=" "$CONFIG"; then
    sed -i "s#^\(systemUpdateCommand=.*\)#\1${APPEND}#" "$CONFIG"
    echo "Patched systemUpdateCommand in $CONFIG"
else
    echo "WARNING: systemUpdateCommand not found in $CONFIG, skipping." >&2
fi

# remove build packages that weren't there before
mapfile -t NEW < <(comm -13 /tmp/win7theme/before.txt <(rpm -qa --qf '%{NAME}.%{ARCH}\n' | sort -u))
if ((${#NEW[@]})); then
    dnf remove -y --no-autoremove --setopt=disable_excludes=* "${NEW[@]}"
fi

rm -rf /tmp/koji /tmp/win7theme
