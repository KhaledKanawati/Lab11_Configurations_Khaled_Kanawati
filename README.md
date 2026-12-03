# Lab 11 Configuration and Deployment

Khaled Kanawati

A Hello World application packaged as an MSI for Windows and a DEB for
Debian-based Linux. Both packages include the application, README, help file
and user guide.

## Build

Windows needs .NET Framework's C# compiler and WiX Toolset 3.14.1:

```powershell
.\scripts\build_windows.ps1 -WixBin C:\tools\wix314
```

On Debian with GCC and dpkg-deb installed:

```sh
sh scripts/build_deb.sh
```

Packages are written to `packages/`. Install the MSI with `msiexec /i` and
the DEB with `sudo dpkg -i`. Run `HelloWorld.exe` from the Windows installation
folder or `helloworld_khaled_kanawati` on Linux.

Expected output: `Hello, World from Khaled_Kanawati!`

The Windows installer uses the current user's LocalAppData folder and does
not require a machine-wide installation. See `docs/user_guide.txt` for paths
and uninstall commands.
