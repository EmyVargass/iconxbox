@echo off
echo ========================================
echo OBTENIENDO CERTIFICADO SHA-1 PARA ANDROID
echo ========================================
echo.

cd /d "C:\Users\lenovo\Downloads\tareacuatroj\flutter_application_1\android"

echo Generando reporte de certificado...
echo.

call gradlew signingReport

echo.
echo ========================================
echo BUSCA LA LINEA QUE DICE:
echo SHA1: XX:XX:XX:XX:XX:XX:XX:XX:XX:XX...
echo ========================================
echo.
echo Copia ese SHA1 y agregalo en Google Cloud Console:
echo 1. Ve a APIs ^& Services ^> Credentials
echo 2. Edita tu Android OAuth 2.0 Client ID  
echo 3. Agrega el SHA1 fingerprint
echo.

pause