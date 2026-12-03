# Használat (a projekt gyökeréből, ahol a package.json van):
#   .\git-commits.ps1                  -> mind a 10 commit
#   .\git-commits.ps1 -Resz backend    -> csak az 1-5. (backend) commitok (+ kezdő sablon commit)
#   .\git-commits.ps1 -Resz frontend   -> csak a 6-10. (frontend) commitok
param([ValidateSet('mind','backend','frontend')][string]$Resz = 'mind')

$backend = @(
  @{ msg = 'Adatbázis séma: users, lessons, bookings táblák (Drizzle)';
     files = @('backend/src/db/schema.js', '.env.example') },
  @{ msg = 'Hitelesítés alapjai: jelszóhash, token, jogosultság-middleware';
     files = @('backend/src/middleware/auth.js') },
  @{ msg = 'Regisztráció és bejelentkezés API (/api/auth)';
     files = @('backend/src/routes/auth.js') },
  @{ msg = 'Órák API: listázás, létrehozás teremütközés-ellenőrzéssel, törlés';
     files = @('backend/src/routes/lessons.js') },
  @{ msg = 'Jelentkezés API kapacitásellenőrzéssel, admin seed, route-ok bekötése';
     files = @('backend/src/routes/bookings.js', 'backend/src/seed.js', 'backend/src/index.js') }
)

$frontend = @(
  @{ msg = 'Frontend alapok: API kliens, auth állapot, értesítések, egyszerű router';
     files = @('frontend/src/api.js', 'frontend/src/auth.js', 'frontend/src/toast.js', 'frontend/src/router.js') },
  @{ msg = 'Bejelentkezés és regisztráció oldal';
     files = @('frontend/src/views/LoginView.vue', 'frontend/src/views/RegisterView.vue') },
  @{ msg = 'Órák böngészése, jelentkezés, saját menetrend és visszamondás';
     files = @('frontend/src/views/LessonsView.vue', 'frontend/src/views/ScheduleView.vue') },
  @{ msg = 'Admin felület: óra meghirdetése és törlése';
     files = @('frontend/src/views/AdminView.vue') },
  @{ msg = 'App layout, mobilbarát menü, útvonalvédelem, README';
     files = @('frontend/src/App.vue', 'frontend/src/main.js', 'frontend/src/style.css', 'frontend/index.html', 'README.md') }
)

function Commit($c) {
  git add -- $c.files
  git commit -m $c.msg
}

if ($Resz -ne 'frontend') {
  if (-not (Test-Path .git)) { git init }
  # Kezdő commit: a sablon érintetlen fájljai (az alábbi 10 commit fájljai nélkül)
  $later = ($backend + $frontend) | ForEach-Object { $_.files } | ForEach-Object { $_ }
  git add .
  git rm --cached -q -- $later
  git commit -m "Kezdő commit: projekt sablon"
  foreach ($c in $backend) { Commit $c }
}

if ($Resz -ne 'backend') {
  foreach ($c in $frontend) { Commit $c }
}

git log --oneline
