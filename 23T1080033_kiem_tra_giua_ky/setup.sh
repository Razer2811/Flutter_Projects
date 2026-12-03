#!/bin/bash
# Chay 1 lan sau khi giai nen project (Linux/macOS)
flutter create .
flutter pub get
dart run sqflite_common_ffi_web:setup
echo "Xong! Mo project bang VS Code va nhan F5."
