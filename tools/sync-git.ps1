# TABLE FORGE: sync automatico PC -> GitHub (sem segredo no script; login fica no Git Credential Manager)
$ErrorActionPreference = "Continue"
$repo = "D:\BRENO\MAVESTDigital\jogo"
$git = "D:\BRENO\PortableGit\bin\git.exe"
Set-Location $repo
if (-not (Test-Path ".git")) { exit 0 }
& $git add -A
$mudou = & $git status --porcelain
if ($mudou) {
  & $git commit -m ("sync TABLE FORGE " + (Get-Date -Format "yyyy-MM-dd HH:mm"))
  & $git push origin main
}
