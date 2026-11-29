@echo off
setlocal enableextensions
REM ============================================================================
REM  Sube a GitHub (repo AppTaiTest):
REM    - IAGI.py                          -> rama master   (el codigo; Streamlit se reinicia solo)
REM  Cada commit se llama con la fecha de hoy en formato aaaammdd (por ejemplo 20261129).
REM    - apuntes.db, tests.db, CursoIA.db,
REM      Temario.db, glosario.txt,
REM      temario_tai.txt                  -> rama datos, carpeta datos/mike
REM  Pon este .bat en la MISMA carpeta donde estan IAGI.py y esos archivos y haz doble clic.
REM  Necesita Git instalado (https://git-scm.com/download/win). La primera vez te pedira
REM  iniciar sesion en GitHub en una ventana del navegador.
REM ============================================================================
set "REPO=https://github.com/libertad6080/AppTaiTest.git"
set "ORIGEN=%~dp0"
set "TMPD=%TEMP%\apptai_subida"
set "GITUSER=-c user.name=libertad6080 -c user.email=libertad6080@users.noreply.github.com"

REM Fecha de hoy en formato aaaammdd (sirve igual en cualquier idioma de Windows)
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd"') do set "FECHA=%%i"
if not defined FECHA set "FECHA=sin-fecha"

where git >nul 2>nul
if errorlevel 1 (
  echo No encuentro Git. Instalalo desde https://git-scm.com/download/win y vuelve a ejecutar.
  pause
  exit /b 1
)
if not exist "%ORIGEN%IAGI.py" (
  echo No encuentro IAGI.py en %ORIGEN%
  echo Pon este .bat en la misma carpeta que IAGI.py.
  pause
  exit /b 1
)

echo.
echo  ATENCION: esto SUSTITUYE los datos de Mike que hay ahora en la web
echo  (rama datos, carpeta datos/mike) por los archivos de este PC.
echo.
set /p OK=Escribe S y pulsa Enter para continuar (cualquier otra cosa cancela): 
if /i not "%OK%"=="S" (
  echo Cancelado.
  pause
  exit /b 0
)

rmdir /s /q "%TMPD%" 2>nul
mkdir "%TMPD%"

echo.
echo ============================================================
echo  1/2  Datos  --^>  rama datos, carpeta datos/mike
echo ============================================================
git clone --quiet --depth 1 --branch datos --single-branch "%REPO%" "%TMPD%\datos"
if errorlevel 1 goto :error
mkdir "%TMPD%\datos\datos\mike" 2>nul
for %%F in (apuntes.db tests.db CursoIA.db Temario.db glosario.txt temario_tai.txt) do (
  if exist "%ORIGEN%%%F" (
    copy /y "%ORIGEN%%%F" "%TMPD%\datos\datos\mike\%%F" >nul
    echo   copiado %%F
  ) else (
    echo   no existe %%F, se omite
  )
)
pushd "%TMPD%\datos"
git config core.autocrlf false
git add -A datos/mike
git diff --cached --quiet
if errorlevel 1 (
  git %GITUSER% commit -q -m "%FECHA%"
  if errorlevel 1 goto :error
  git push -q origin datos
  if errorlevel 1 goto :error
  echo   Datos subidos.
) else (
  echo   Sin cambios en los datos.
)
popd

echo.
echo ============================================================
echo  2/2  IAGI.py  --^>  rama master
echo ============================================================
git clone --quiet --depth 1 --branch master --single-branch "%REPO%" "%TMPD%\master"
if errorlevel 1 goto :error
copy /y "%ORIGEN%IAGI.py" "%TMPD%\master\IAGI.py" >nul
pushd "%TMPD%\master"
git config core.autocrlf false
git add IAGI.py
git diff --cached --quiet
if errorlevel 1 (
  git %GITUSER% commit -q -m "%FECHA%"
  if errorlevel 1 goto :error
  git push -q origin master
  if errorlevel 1 goto :error
  echo   IAGI.py subido. Streamlit reiniciara la app en un minuto.
) else (
  echo   IAGI.py no ha cambiado.
)
popd

rmdir /s /q "%TMPD%" 2>nul
echo.
echo  Todo listo.
pause
exit /b 0

:error
echo.
echo  Algo ha fallado. Si se abrio una ventana para iniciar sesion en GitHub, completala y vuelve a ejecutar.
echo  Si sigue fallando, copia el mensaje de arriba y pegamelo.
popd 2>nul
pause
exit /b 1
