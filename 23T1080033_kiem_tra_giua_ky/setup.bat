@echo off
REM Chay 1 lan sau khi giai nen project (Windows)
call flutter create .
call flutter pub get
call dart run sqflite_common_ffi_web:setup
echo.
echo Xong! Mo project bang VS Code va nhan F5.
pause
