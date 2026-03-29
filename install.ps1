Set-ExecutionPolicy Bypass -Scope Process -Force

# Install Chocolatey if not present
if (!(Get-Command choco -ErrorAction SilentlyContinue)) {
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
    iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
}

# Install git and nodejs
choco install git nodejs -y

# Refresh PATH
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

# Install pnpm globally
npm i -g pnpm

# Clone Vencord into Downloads
$downloads = "$env:USERPROFILE\Downloads"
Set-Location $downloads
git clone https://github.com/Vendicated/Vencord.git
Set-Location "$downloads\Vencord"

# Install dependencies
pnpm install

# Create userplugins folder and clone spoofer
$pluginsDir = "$downloads\Vencord\src\userplugins"
New-Item -ItemType Directory -Force -Path $pluginsDir | Out-Null
Set-Location $pluginsDir
git clone https://github.com/wensleep/spoofer.git
Remove-Item "$pluginsDir\spoofer\README.md" -ErrorAction SilentlyContinue

# Build
Set-Location "$downloads\Vencord"
pnpm build

# Inject into all Discord installs
pnpm inject
