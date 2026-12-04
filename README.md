<div align="center">
<table>
<tr>
<td align="center" valign="middle">

<p align="center">
    <img src="files/base/usr/share/pixmaps/fedora_whitelogo.svg" 
         alt="ShadowOS" 
         style="height: 140px; width: auto;" />
</p>

<p align="center">
  <a href="https://github.com/ShadowElixir/shadowos-linux/actions/workflows/build.yml"><img src="https://github.com/ShadowElixir/shadowos-linux/actions/workflows/build.yml/badge.svg" alt="image build badge" height="28"/></a>
  <a href="https://github.com/ShadowElixir/shadowos-linux/actions/workflows/build-iso.yml"><img src="https://github.com/ShadowElixir/shadowos-linux/actions/workflows/build-iso.yml/badge.svg" alt="iso build badge" height="28"/></a>
</p>

<p align="center">
  <a href="https://shadowelixir.github.io/linux">
    <img src="https://raw.githubusercontent.com/ShadowElixir/linux/refs/heads/main/images/Download.svg" alt="Download ShadowOS" style="height: 52px; width: auto;" />
  </a>
</p>

</td>
<td align="center" valign="middle">

<img src="files/base/usr/share/pixmaps/poweredby.png" alt="Powered by ShadowOS" width="240" />
<br>
<sub>sticker by u/dereckgcc</sub>

</td>
</tr>
</table>
</div>

<h1 align="center">Overview</h1>

- All the benefits of [Bazzite](https://github.com/ublue-os/bazzite#about--features), [Universal Blue](https://github.com/ublue-os/bazzite#universal-blue) and [Fedora Atomic](https://github.com/ublue-os/bazzite#features-from-fedora-linux-kinoite--silverblue).
- 5 choices of Desktop Environments (Cosmic, XFCE, KDE, Gnome and [Cutefish](https://github.com/cutefishos)) instead of just 2 (KDE/Gnome)
- ShadowOS Lite option based on [BlueBuild Fedora Base](https://github.com/blue-build/base-images) with LXQt, IceWM and Openbox for old computers, includes x86-64 and arm64 builds.
- Windows 7 theme included in KDE Plasma *([AeroThemePlasma](https://gitgud.io/aeroshell/atp/aerothemeplasma))*
- Windows XP theme included in XFCE *(slightly tweaked [xfce-winxp-tc](https://github.com/rozniak/xfce-winxp-tc))*
- Gnome pre-configured with extensions
- Windows-like configuration for Cosmic
- Always have the latest version of Cosmic thanks to the `ryanabx/cosmic-epoch` copr repo
- Firefox replaced by LibreWolf *(with user-friendly settings applied)*
- [Firefox Gnome theme](https://github.com/rafaelmardojai/firefox-gnome-theme) and [compact extensions panel](https://github.com/MrOtherGuy/firefox-csshacks/blob/master/chrome/compact_extensions_panel.css) from [firefox-csshacks](https://github.com/MrOtherGuy/firefox-csshacks) applied by default with auto-updates
- Replaced Lutris with a [custom build](https://github.com/ShadowElixir/HeroicGamesLauncher) of [Heroic Games Launcher](https://github.com/Heroic-Games-Launcher/HeroicGamesLauncher) that [fixes console mode](https://github.com/Heroic-Games-Launcher/HeroicGamesLauncher/pull/5620).
- Have an android phone? ADB, Heimdall (+frontend), [scrcpy](https://github.com/Genymobile/scrcpy) and [Universal Android Debloater](https://github.com/Universal-Debloater-Alliance/universal-android-debloater-next-generation) are included in ShadowOS
- `ujust scrcpy-cam` command included if you want to use your phone's camera as your camera *(you might want to run `ujust scrcpy-cam edit` first)*
- `ujust toggle-autologin` command included in Cosmic/XFCE/Cutefish/Lite variants if you prefer to auto-login into your desktop *(KDE/Gnome should have the option in settings)*
- Automatic system, flatpak, appimage, brew and theme updates
- Replaced Bazaar with Gnome Software *(Cosmic Store in the Cosmic variant)*
- Run MangoHUD in any game out-of-the-box just by pressing the `END` key
- Automatic DLSS upgrades in all games
- Steam is optional

<h1 align="center">Screenshots</h1>

<table>
  <tr>
    <td align="center" valign="top" width="50%">
      <img src="https://raw.githubusercontent.com/ShadowElixir/linux/refs/heads/main/images/cosmic.png" alt="Cosmic" width="100%"/>
      <br />
      <b>Cosmic</b>
    </td>
    <td align="center" valign="top" width="50%">
      <img src="https://raw.githubusercontent.com/ShadowElixir/linux/refs/heads/main/images/gnome.png" alt="Gnome" width="100%"/>
      <br />
      <b>Gnome</b>
    </td>
  </tr>
  <tr>
    <td align="center" valign="top" width="50%">
      <img src="https://raw.githubusercontent.com/ShadowElixir/linux/refs/heads/main/images/kde.png" alt="KDE Plasma" width="100%"/>
      <br />
      <b>KDE Plasma</b>
    </td>
    <td align="center" valign="top" width="50%">
      <img src="https://raw.githubusercontent.com/ShadowElixir/linux/refs/heads/main/images/xfce.png" alt="XFCE" width="100%"/>
      <br />
      <b>XFCE</b>
    </td>
  </tr>
</table>
</div>

<h1 align="center">Installation</h1>

<h2 align="center">ISO</h2>

You can download the latest ISO file from:
- **[The official website](https://shadowelixir.github.io/linux/)** *([Source Code](https://github.com/ShadowElixir/linux))*
- **[The official SourceForge](https://sourceforge.net/projects/shadowos-linux/files/)**
- The '[Actions](https://github.com/ShadowElixir/shadowos-linux/actions/workflows/build-iso.yml)' page

*credits to [nightly.link](https://github.com/oprypin/nightly.link) for allowing artifact downloads without needing an account*

<h2 align="center">Rebase</h2>

> [!WARNING]  
> [This is an experimental feature](https://fedoraproject.org/wiki/Changes/OstreeNativeContainer), try at your own discretion.

<details>
<summary><b>First, make an environment variable for the variant of your choice</b></summary>

- First, select your gpu:

<details>
<summary><b>AMD/Intel</b></summary>

```bash
GPU=
```
</details>

<details>
<summary><b>NVIDIA (GTX 16xx and RTX series)</b></summary>

```bash
GPU=-nvidia
```
</details>

<details>
<summary><b>NVIDIA Legacy (GTX 745 and later)</b></summary>

```bash
GPU=-nvidia-legacy
```
</details>

- Then, pick your base:

<details>
<summary><b>Bazzite-based (Recommended, supports only x86-64)</b></summary>

- Now, pick a desktop environment:

<details>
<summary><b>Cosmic (Recommended)</b></summary>

```bash
DE=linux
```
</details>
  
<details>
<summary><b>Gnome</b></summary>

```bash
DE=gnome
```
</details>

<details>
<summary><b>KDE Plasma</b></summary>

```bash
DE=kde
```
</details>

<details>
<summary><b>XFCE</b></summary>

```bash
DE=xfce
```
</details>

- After that, choose if you would like steam or not:

<details>
<summary><b>Steam</b></summary>

```bash
STEAM=-steam
```
</details>

<details>
<summary><b>No Steam</b></summary>

```bash
STEAM=
```
</details>

- Then, pick your release channel:

<details>
<summary><b>Stable</b></summary>

```bash
RELEASE=latest
```
</details>

<details>
<summary><b>Beta</b></summary>

```bash
RELEASE=beta
```
</details>

- Then, run this command:
```bash
VARIANT="shadowos-${DE}${GPU}${STEAM}:${RELEASE}"
```

</details>

<details>
<summary><b>Fedora-based (Lite version, made for old or slow computers, supports x86-64/arm64)</b></summary>

- Run this command:
```bash
VARIANT="shadowos-lite${GPU}:latest"
```

</details>

</details>

- After that, either:

<details>
<summary><b>Rebase an existing atomic Fedora installation to the latest build</b></summary>

- Rebase to the unsigned image, to get the proper signing keys and policies installed:
  ```
  rpm-ostree rebase ostree-unverified-registry:ghcr.io/shadowelixir/$VARIANT
  ```
- Reboot to complete the rebase:
  ```
  systemctl reboot
  ```
- Then rebase to the signed image, like so:
  ```
  (source /etc/os-release && rpm-ostree rebase ostree-image-signed:docker://ghcr.io/shadowelixir/$VARIANT_ID:$RELEASE_TYPE)
  ```
- Reboot again to complete the installation
  ```
  systemctl reboot
  ```
  
</details>

<details>
<summary><b>Rebase an existing ShadowOS Linux installation to another variant</b></summary>
    
- Run this command:
    
  ```
  rpm-ostree rebase ostree-image-signed:docker://ghcr.io/shadowelixir/$VARIANT
  ```
- Reboot to complete the rebase:
  ```
  systemctl reboot
  ```
</details>

<h1 align="center">Verification</h1>

These images are signed with [Sigstore](https://www.sigstore.dev/)'s [cosign](https://github.com/sigstore/cosign). You can verify the signature by downloading the `cosign.pub` file from this repo and running the following command:

```bash
cosign verify --key cosign.pub ghcr.io/shadowelixir/shadowos-linux
```

<h1 align="center">Disclaimer</h1>

> [!WARNING]
> *I prohibit the usage of this software in areas where age verification is required by law.*
> 
> *I am therefore not responsible if you downloaded ShadowOS Linux in those areas.*
