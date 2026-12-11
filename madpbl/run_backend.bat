@echo off
echo ==============================================================================
echo HopeCare - AI Mental Health Screening and Support for Homeless Children
echo ==============================================================================
echo.
cd /d "%~dp0\backend"
echo Initializing database and synthetic data...
python seed_data.py
echo.
echo Starting Flask Web Server on http://localhost:5000 ...
echo Press Ctrl+C to stop the server.
python app.py
pause
