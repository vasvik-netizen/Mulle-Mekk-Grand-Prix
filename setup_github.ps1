param(
    [string]$RepoName = "mulle-mekk-grand-prix",
    [switch]$Public
)

$ErrorActionPreference = "Stop"

git init -b main
if (Get-Command git-lfs -ErrorAction SilentlyContinue) {
    git lfs install
}
git add .
git commit -m "chore(T0.1-T0.4): initialize audited Godot 4.3+ Mulle Mekk project v2"

if (Get-Command gh -ErrorAction SilentlyContinue) {
    $vis = if ($Public) { "--public" } else { "--private" }
    gh repo create $RepoName $vis --source=. --remote=origin --push
    Write-Host "Ferdig! Pushet til GitHub som $RepoName."
} else {
    Write-Host "GitHub CLI (gh) ikke funnet. Opprett et tomt repo på github.com og kjør:"
    Write-Host "  git remote add origin https://github.com/<BRUKER>/$RepoName.git"
    Write-Host "  git push -u origin main"
}
