#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

# 🔧 আপনার তথ্য (টোকেন বাদে)
GITHUB_USERNAME="computerking329-websecurity"
GITHUB_REPO="kano"

# 🔑 টোকেন ইনপুট নিন
echo "🔑 আপনার GitHub Personal Access Token দিন:"
read -s GITHUB_TOKEN
echo ""

# টোকেন চেক
if [ -z "$GITHUB_TOKEN" ]; then
  echo "❌ টোকেন দেওয়া হয়নি! আবার চেষ্টা করুন।"
  exit 1
fi

REPO_URL="https://$GITHUB_USERNAME:$GITHUB_TOKEN@github.com/$GITHUB_USERNAME/$GITHUB_REPO.git"

PROJECT_DIR="$PWD"

# ✅ Git ইনস্টল চেক
if ! command -v git >/dev/null 2>&1; then
  echo "📦 Git ইনস্টল করা হচ্ছে..."
  pkg update -y && pkg install git -y
else
  echo "✅ Git আগে থেকেই ইনস্টল আছে"
fi

# ✅ Git কনফিগ
git config --global user.name "$GITHUB_USERNAME"
git config --global user.email "$GITHUB_USERNAME@users.noreply.github.com"
git config --global credential.helper store

# ✅ পুরানো .git থাকলে মুছে ফেলুন
cd "$PROJECT_DIR"
if [ -d .git ]; then
  echo "🧹 আগের Git ইতিহাস মুছে ফেলা হচ্ছে..."
  rm -rf .git
fi

# ✅ নতুন Git শুরু করুন
git init

# ✅ বড় ফাইল চেক
echo "🔍 100MB+ ফাইল চেক করা হচ্ছে..."
find . -type f -size +100M | grep -v '\.git' > large_files.txt || true

if [ -s large_files.txt ]; then
  echo "⚠️ নিচের ফাইলগুলো 100MB এর বেশি, এগুলো GitHub-এ যাবে না:"
  cat large_files.txt
  echo "🛑 দয়া করে এগুলো মুছে ফেলুন বা .gitignore এ রাখুন"
  exit 1
fi

# ✅ push করুন
git remote add origin "$REPO_URL"
git add .
git commit -m "🚀 আপলোড: $(date '+%Y-%m-%d %H:%M:%S')"
git branch -M main
git push -u origin main --force

# টোকেন ক্লিয়ার করুন
unset GITHUB_TOKEN

echo ""
echo "✅ সফলভাবে GitHub-এ আপলোড হয়েছে!"
