@echo off
rem ---------------------------------------------------------------------------
rem  Compilation des diapositives CORESA'09
rem
rem  Usage : build [cible]
rem    presentation  (par defaut) pdflatex x2  -> coresa2009-presentation-tournier.pdf
rem    resultats     latex + dvips + ps2pdf    -> coresa2009-extra-tournier.pdf
rem    all           les deux
rem    clean         supprime build\ et les PDF generes
rem
rem  Les fichiers intermediaires (.aux, .log, .nav, ...) vont dans build\ ;
rem  seuls les PDF finaux sont copies a la racine.
rem ---------------------------------------------------------------------------
setlocal
cd /d "%~dp0"

set "BUILD=build"
set "TEXOPTS=-interaction=nonstopmode -halt-on-error -file-line-error -output-directory=%BUILD%"
set "PDF_PRESENTATION=coresa2009-presentation-tournier.pdf"
set "PDF_RESULTATS=coresa2009-extra-tournier.pdf"

set "TARGET=%~1"
if "%TARGET%"=="" set "TARGET=presentation"

if /i "%TARGET%"=="presentation" goto :t_presentation
if /i "%TARGET%"=="resultats"    goto :t_resultats
if /i "%TARGET%"=="all"          goto :t_all
if /i "%TARGET%"=="clean"        goto :t_clean
echo Cible inconnue : "%TARGET%"
echo Usage : build [presentation^|resultats^|all^|clean]
exit /b 2

:t_presentation
call :presentation || exit /b 1
exit /b 0

:t_resultats
call :resultats || exit /b 1
exit /b 0

:t_all
call :presentation || exit /b 1
call :resultats    || exit /b 1
exit /b 0

:t_clean
if exist "%BUILD%" rmdir /s /q "%BUILD%"
if exist "%PDF_PRESENTATION%" del /q "%PDF_PRESENTATION%"
if exist "%PDF_RESULTATS%"    del /q "%PDF_RESULTATS%"
echo [clean] OK
exit /b 0

rem ---------------------------------------------------------------------------
:presentation
if not exist "%BUILD%" mkdir "%BUILD%"
echo [presentation] pdflatex, passe 1/2...
pdflatex %TEXOPTS% presentation.tex >nul || goto :fail_presentation
echo [presentation] pdflatex, passe 2/2 (sommaire et navigation)...
pdflatex %TEXOPTS% presentation.tex >nul || goto :fail_presentation
copy /y "%BUILD%\presentation.pdf" "%PDF_PRESENTATION%" >nul
echo [presentation] OK : %PDF_PRESENTATION%
exit /b 0
:fail_presentation
call :show_errors presentation
exit /b 1

rem ---------------------------------------------------------------------------
:resultats
if not exist "%BUILD%" mkdir "%BUILD%"
echo [resultats] latex, passe 1/2...
latex %TEXOPTS% resultats.tex >nul || goto :fail_resultats
echo [resultats] latex, passe 2/2...
latex %TEXOPTS% resultats.tex >nul || goto :fail_resultats
echo [resultats] dvips...
dvips -q -o "%BUILD%\resultats.ps" "%BUILD%\resultats.dvi" || goto :fail_resultats
echo [resultats] ps2pdf...
ps2pdf "%BUILD%\resultats.ps" "%BUILD%\resultats.pdf" || goto :fail_resultats
copy /y "%BUILD%\resultats.pdf" "%PDF_RESULTATS%" >nul
echo [resultats] OK : %PDF_RESULTATS%
exit /b 0
:fail_resultats
call :show_errors resultats
exit /b 1

rem ---------------------------------------------------------------------------
:show_errors
echo [%1] ERREUR de compilation, journal complet : %BUILD%\%1.log
if exist "%BUILD%\%1.log" findstr /r /c:"^\..*:[0-9][0-9]*: " "%BUILD%\%1.log"
exit /b 0
