# Push CampusPlacement Project to GitHub Script
# Run this script in PowerShell to automate pushing this project to GitHub.

# 1. Check if Git is installed
$gitCheck = Get-Command git -ErrorAction SilentlyContinue
if (-not $gitCheck) {
    Write-Host "❌ Git is not installed or not in your system PATH." -ForegroundColor Red
    Write-Host "Please download and install Git from: https://git-scm.com/download/win" -ForegroundColor Yellow
    Write-Host "After installing Git, restart your terminal/VS Code and run this script again." -ForegroundColor Yellow
    Exit
}

# 2. Check if .git repository exists, if not initialize it
if (-not (Test-Path ".git")) {
    Write-Host "Initializing a new Git repository..." -ForegroundColor Cyan
    git init
} else {
    Write-Host "Git repository already initialized." -ForegroundColor Cyan
}

# 3. Add files to staging
Write-Host "Adding files to staging..." -ForegroundColor Cyan
git add .

# 4. Check if there are changes to commit
$status = git status --porcelain
if ($status) {
    Write-Host "Committing files..." -ForegroundColor Cyan
    git commit -m "Initial commit - Campus Placement Salesforce Project"
} else {
    Write-Host "No changes to commit." -ForegroundColor Yellow
}

# 5. Ask for the GitHub repository URL
Write-Host ""
Write-Host "Please enter your GitHub repository URL (e.g., https://github.com/username/repository.git):" -ForegroundColor Cyan
$repoUrl = Read-Host "URL"

if ([string]::IsNullOrWhiteSpace($repoUrl)) {
    Write-Host "❌ Repository URL cannot be empty. Exiting." -ForegroundColor Red
    Exit
}

# 6. Set main branch name
Write-Host "Setting main branch..." -ForegroundColor Cyan
git branch -M main

# 7. Add or update remote origin
$remoteExists = git remote | Where-Object { $_ -eq "origin" }
if ($remoteExists) {
    Write-Host "Updating existing origin remote URL..." -ForegroundColor Cyan
    git remote set-url origin $repoUrl
} else {
    Write-Host "Adding origin remote URL..." -ForegroundColor Cyan
    git remote add origin $repoUrl
}

# 8. Push to GitHub
Write-Host "Pushing code to GitHub main branch..." -ForegroundColor Cyan
Write-Host "Note: You might be prompted to log in to GitHub in a browser window." -ForegroundColor Yellow
git push -u origin main

if ($LASTEXITCODE -eq 0) {
    Write-Host "🎉 Project successfully pushed to GitHub!" -ForegroundColor Green
} else {
    Write-Host "❌ Failed to push to GitHub. Please check your internet connection, repository permissions, and try again." -ForegroundColor Red
}
