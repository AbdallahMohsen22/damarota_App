#!/bin/bash

# سكريبت للحصول على بصمات SHA-1 و SHA-256

echo "🔍 جاري الحصول على بصمات SHA..."
echo ""

# الحصول على بصمات Debug Keystore
echo "📱 Debug Keystore Fingerprints:"
echo "--------------------------------"
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android 2>/dev/null | grep -E "(SHA1|SHA256)" || echo "❌ لم يتم العثور على Debug Keystore"

echo ""
echo "--------------------------------"
echo ""

# إذا كان لديك Release Keystore، قم بإلغاء التعليق عن الأسطر التالية
# وأدخل مسار keystore الخاص بك

# echo "📦 Release Keystore Fingerprints:"
# echo "--------------------------------"
# read -p "أدخل مسار Release Keystore: " KEYSTORE_PATH
# read -p "أدخل Alias: " KEY_ALIAS
# read -sp "أدخل كلمة المرور: " KEYSTORE_PASSWORD
# echo ""
# keytool -list -v -keystore "$KEYSTORE_PATH" -alias "$KEY_ALIAS" -storepass "$KEYSTORE_PASSWORD" | grep -E "(SHA1|SHA256)"

echo ""
echo "✅ انتهى!"
echo ""
echo "📋 انسخ البصمات وأضفها في Firebase Console:"
echo "   Firebase Console → Project Settings → Your apps → Android app → SHA certificate fingerprints"


