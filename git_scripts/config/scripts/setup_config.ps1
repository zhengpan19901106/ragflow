# Configuration Management Script

Write-Host "=== Configuration Management Script ==="

# Create directory structure
Write-Host "Creating configuration directory structure..."
New-Item -ItemType Directory -Path "$PSScriptRoot\..\..\..\.vscode" -ErrorAction SilentlyContinue

# Copy environment variable configuration
Write-Host "\nCopying environment variable configuration..."
if (-Not (Test-Path "$PSScriptRoot\..\..\..\.env")) {
    Copy-Item -Path "$PSScriptRoot\..\..\env\.env.template" -Destination "$PSScriptRoot\..\..\..\.env"
    Write-Host "Created .env file, please modify configuration according to your environment"
} else {
    Write-Host ".env file already exists, skipping copy"
}

# Copy VS Code configuration
Write-Host "\nCopying VS Code configuration..."
if (-Not (Test-Path "$PSScriptRoot\..\..\..\.vscode\launch.json")) {
    New-Item -ItemType Directory -Path "$PSScriptRoot\..\..\..\.vscode" -ErrorAction SilentlyContinue
    Copy-Item -Path "$PSScriptRoot\..\..\ide\vscode.template.json" -Destination "$PSScriptRoot\..\..\..\.vscode\launch.json"
    Write-Host "Created VS Code launch configuration"
} else {
    Write-Host "VS Code launch configuration already exists, skipping copy"
}

Write-Host "\n=== Configuration setup completed ==="
Write-Host "Please modify configuration items in .env file according to your actual environment"
