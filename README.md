## Setup

Make sure to have read all the documents from Confluence!

Once you have clonned this repository on your machine:
1. Install VSCode.
2. Install on VSCode the "Flutter" extension.
3. Install FVM (Flutter Version Management):

### Linux 

On Linux, run:

```bash
curl -fsSL https://fvm.app/install.sh | bash
```

Then, you will need to add `/home/{user}/fvm/bin` to your PATH, by:

```bash
echo 'export PATH="/home/{user}/fvm/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

Check the instalation with `fvm --version`.

### Windows

Open a PowerShell as administrator and run:

```
iwr -useb https://fvm.app/install.ps1 | iex
```

Check the instalation with `fvm --version`.

### Continuing with the instalation

4. Open a terminal on the NPI-MV/npi folder and run:

```bash
fvm install
fvm use
```

5. Run:

```bash
fvm flutter doctor
```

in order to see what is missing.

### Lack of Android toolchain

[Install Android Studio](https://developer.android.com/codelabs/basic-android-kotlin-compose-install-android-studio?hl=es-419#0) or only [CLI command tools](https://developer.android.com/studio?hl=es-419#command-line-tools-only).

If you have installed CLI command tools, do the following:
- `mkdir -p ~/Android/Sdk/cmdline-tools/latest/`
- Move the downloaded folders `lib/` and `bin/` into the previous folder
- Run:
```bash
echo 'export ANDROID_HOME=$HOME/Android/Sdk' >> ~/.bashrc
echo 'export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin' >> ~/.bashrc
echo 'export PATH=$PATH:$ANDROID_HOME/platform-tools' >> ~/.bashrc
source ~/.bashrc
```

Run: 
```bash
android sdk --sdk_root=$HOME/Android/Sdk "platform-tools" "platforms;android-43" "build-tools;34.0.0"
```

Run: 
```bash
fvm flutter doctor --android-licenses
```
and accept (y) all the licenses.

Run: 
```bash
sudo apt install android-sdk-platform-tools-common
sudo usermod -aG plugdev $USER
sudo udevadm control --reload-rules
sudo udevadm trigger
```

Run: 
```bash
fvm flutter doctor
```

to see if is everything right.

### Lack of Linux tookchain

Install the required packages, in my case they were:

```bash
sudo apt install clang
sudo apt install ninja-build
sudo apt install pkg-config
sudo apt install libgtk-3-dev
```

Run 

```bash
fvm flutter doctor
```

to see if is everything right.

### Run

- Connect your Android device into the computer with USB.
- Enable Developer Options (I think it is on Xiaomi but it can work for several devices: press continously ~20 times your MIUI version)
- Settings -> Aditional Settings (bottom) -> Developer Options -> Enable USB Depuration, Install via USB and USB Depuration (Security)

```bash
fvm flutter run
```

