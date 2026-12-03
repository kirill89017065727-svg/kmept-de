$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    python -m PyInstaller --clean --noconfirm --onefile --windowed --name Tropa --icon assets/app.ico `
        --add-data 'assets;assets' --add-data 'database/tropa.sql;database' --distpath release app.py
    if ($LASTEXITCODE -ne 0) { throw 'Сборка приложения завершилась с ошибкой.' }
}
finally {
    Pop-Location
}
