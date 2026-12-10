@echo off
REM Démarrage 1 clic Windows (DAT §7). Installe et compile au premier lancement.
setlocal
cd /d "%~dp0"
if "%PORT%"=="" set PORT=3000

if not exist data\backups mkdir data\backups

REM Installation AVEC les dépendances de développement (Tailwind, TypeScript, CLI Prisma).
REM NODE_ENV ne doit pas être défini à ce stade : npm omettrait les devDependencies.
if not exist node_modules\tailwindcss call npm ci --include=dev || goto :erreur

REM Passage en production seulement après l'installation.
set NODE_ENV=production
if not exist .next\BUILD_ID call npm run build || goto :erreur
call npx prisma db push --skip-generate >nul 2>&1

start "" cmd /c "timeout /t 3 >nul & start http://localhost:%PORT%"
node server.mjs
goto :fin

:erreur
echo Echec de l'installation ou de la compilation. Verifiez la connexion et Node.js 20+.
pause

:fin
endlocal
