@echo off
title Preview of the table
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build.ps1" -Preview
pause
