#!/usr/bin/env bash
# =============================================================================
# GitHub Projects v2 セットアップスクリプト
# =============================================================================
# 使用方法:
#   ./scripts/setup-project.sh
#
# 前提条件:
#   - gh CLI がインストール済みであること (brew install gh / winget install gh)
#   - gh auth login でログイン済みであること
#   - project スコープの権限があること
#       gh auth refresh -s project
# =============================================================================

set -euo pipefail

# ─────────────────────────────────────────────
# 設定（必要に応じて変更してください）
# ─────────────────────────────────────────────
PROJECT_TITLE="${PROJECT_TITLE:-"📋 Team Project Board"}"
OWNER="${OWNER:-}"  # 空の場合は自動検出

# ─────────────────────────────────────────────
# ヘルパー関数
# ─────────────────────────────────────────────
info()    { echo "ℹ️  $*"; }
success() { echo "✅ $*"; }
warn()    { echo "⚠️  $*"; }
error()   { echo "❌ $*" >&2; exit 1; }

# ─────────────────────────────────────────────
# 前提チェック
# ─────────────────────────────────────────────
check_prerequisites() {
  if ! command -v gh &>/dev/null; then
    error "gh CLI がインストールされていません。https://cli.github.com/ からインストールしてください。"
  fi

  if ! gh auth status &>/dev/null; then
    error "gh CLI でログインしていません。'gh auth login' を実行してください。"
  fi

  # project スコープの確認
  if ! gh auth status 2>&1 | grep -q "project"; then
    warn "project スコープがない可能性があります。"
    warn "'gh auth refresh -s project' を実行してから再試行してください。"
    read -r -p "続行しますか？ (y/N): " confirm
    [[ "$confirm" =~ ^[Yy]$ ]] || exit 0
  fi
}

# ─────────────────────────────────────────────
# オーナー解決
# ─────────────────────────────────────────────
resolve_owner() {
  if [[ -z "$OWNER" ]]; then
    # カレントディレクトリのリポジトリから取得を試みる
    if git remote get-url origin &>/dev/null; then
      OWNER=$(gh repo view --json owner -q '.owner.login' 2>/dev/null || true)
    fi

    # フォールバック: ログインユーザー
    if [[ -z "$OWNER" ]]; then
      OWNER=$(gh api user -q '.login')
    fi
  fi

  info "オーナー: $OWNER"
}

# ─────────────────────────────────────────────
# ラベルのセットアップ
# ─────────────────────────────────────────────
setup_labels() {
  local repo
  repo=$(gh repo view --json nameWithOwner -q '.nameWithOwner' 2>/dev/null || true)

  if [[ -z "$repo" ]]; then
    warn "リポジトリが特定できませんでした。ラベルのセットアップをスキップします。"
    return
  fi

  info "ラベルをセットアップ中: $repo"

  # 優先度ラベル
  gh label create "priority: high"   --color "B60205" --description "緊急度・重要度が高い"  --repo "$repo" --force
  gh label create "priority: medium" --color "FBCA04" --description "通常優先度"             --repo "$repo" --force
  gh label create "priority: low"    --color "0E8A16" --description "優先度低め"             --repo "$repo" --force

  # タイプラベル
  gh label create "type: feature"  --color "0075CA" --description "新機能"             --repo "$repo" --force
  gh label create "type: bug"      --color "D93F0B" --description "バグ・不具合"       --repo "$repo" --force
  gh label create "type: task"     --color "E4E669" --description "開発タスク"         --repo "$repo" --force
  gh label create "type: docs"     --color "0052CC" --description "ドキュメント"       --repo "$repo" --force
  gh label create "type: chore"    --color "BFD4F2" --description "雑務・依存関係更新" --repo "$repo" --force
  gh label create "type: refactor" --color "D4C5F9" --description "リファクタリング"   --repo "$repo" --force

  # ステータスラベル
  gh label create "status: blocked"     --color "B60205" --description "ブロック中"      --repo "$repo" --force
  gh label create "status: needs-info"  --color "D93F0B" --description "情報が必要"      --repo "$repo" --force
  gh label create "status: wontfix"     --color "EEEEEE" --description "対応しない"      --repo "$repo" --force

  # サイズラベル
  gh label create "size: XS" --color "C2E0C6" --description "数時間の作業"  --repo "$repo" --force
  gh label create "size: S"  --color "C2E0C6" --description "1日の作業"    --repo "$repo" --force
  gh label create "size: M"  --color "BFDADC" --description "数日の作業"   --repo "$repo" --force
  gh label create "size: L"  --color "BFD4F2" --description "1週間の作業"  --repo "$repo" --force
  gh label create "size: XL" --color "D4C5F9" --description "1週間超の作業" --repo "$repo" --force

  success "ラベルのセットアップ完了"
}

# ─────────────────────────────────────────────
# プロジェクト作成
# ─────────────────────────────────────────────
create_project() {
  info "プロジェクト「$PROJECT_TITLE」を作成中..."

  PROJECT_NUMBER=$(gh project create \
    --owner "$OWNER" \
    --title "$PROJECT_TITLE" \
    --format json | jq -r '.number')

  success "プロジェクト作成完了 (番号: $PROJECT_NUMBER)"
}

# ─────────────────────────────────────────────
# カスタムフィールドの追加
# ─────────────────────────────────────────────
setup_fields() {
  info "カスタムフィールドをセットアップ中..."

  # 優先度フィールド
  gh project field-create "$PROJECT_NUMBER" \
    --owner "$OWNER" \
    --name "Priority" \
    --data-type "SINGLE_SELECT" \
    --single-select-options "🔴 High,🟡 Medium,🟢 Low" \
    2>/dev/null && success "Priority フィールド作成" || warn "Priority フィールドは既に存在します"

  # タイプフィールド
  gh project field-create "$PROJECT_NUMBER" \
    --owner "$OWNER" \
    --name "Type" \
    --data-type "SINGLE_SELECT" \
    --single-select-options "🚀 Feature,🐛 Bug,📋 Task,📖 Docs,🔧 Chore,♻️ Refactor" \
    2>/dev/null && success "Type フィールド作成" || warn "Type フィールドは既に存在します"

  # サイズフィールド
  gh project field-create "$PROJECT_NUMBER" \
    --owner "$OWNER" \
    --name "Size" \
    --data-type "SINGLE_SELECT" \
    --single-select-options "XS,S,M,L,XL" \
    2>/dev/null && success "Size フィールド作成" || warn "Size フィールドは既に存在します"

  # スプリントフィールド
  gh project field-create "$PROJECT_NUMBER" \
    --owner "$OWNER" \
    --name "Sprint" \
    --data-type "ITERATION" \
    2>/dev/null && success "Sprint フィールド作成" || warn "Sprint フィールドは既に存在します"

  success "カスタムフィールドのセットアップ完了"
}

# ─────────────────────────────────────────────
# リポジトリ変数の設定
# ─────────────────────────────────────────────
setup_repo_variables() {
  local repo
  repo=$(gh repo view --json nameWithOwner -q '.nameWithOwner' 2>/dev/null || true)

  if [[ -z "$repo" ]]; then
    warn "リポジトリが特定できませんでした。変数のセットアップをスキップします。"
    info "手動で以下を設定してください:"
    info "  PROJECT_NUMBER = $PROJECT_NUMBER"
    info "  PROJECT_URL    = https://github.com/orgs/$OWNER/projects/$PROJECT_NUMBER"
    return
  fi

  local project_url="https://github.com/orgs/$OWNER/projects/$PROJECT_NUMBER"
  # 個人アカウントの場合
  if ! gh api "orgs/$OWNER" &>/dev/null 2>&1; then
    project_url="https://github.com/users/$OWNER/projects/$PROJECT_NUMBER"
  fi

  gh variable set PROJECT_NUMBER --body "$PROJECT_NUMBER" --repo "$repo"
  gh variable set PROJECT_URL    --body "$project_url"    --repo "$repo"

  success "リポジトリ変数を設定しました"
  info "  PROJECT_NUMBER = $PROJECT_NUMBER"
  info "  PROJECT_URL    = $project_url"
  info ""
  warn "ADD_TO_PROJECT_PAT (project スコープ付きPAT) はシークレットとして手動で設定してください:"
  info "  gh secret set ADD_TO_PROJECT_PAT --repo $repo"
}

# ─────────────────────────────────────────────
# メイン処理
# ─────────────────────────────────────────────
main() {
  echo "=================================================="
  echo "  GitHub Projects v2 セットアップ"
  echo "=================================================="
  echo ""

  check_prerequisites
  resolve_owner

  echo ""
  info "以下の設定でセットアップを行います:"
  info "  プロジェクト名: $PROJECT_TITLE"
  info "  オーナー:       $OWNER"
  echo ""
  read -r -p "続行しますか？ (y/N): " confirm
  [[ "$confirm" =~ ^[Yy]$ ]] || { info "キャンセルしました。"; exit 0; }
  echo ""

  setup_labels
  echo ""
  create_project
  echo ""
  setup_fields
  echo ""
  setup_repo_variables

  echo ""
  echo "=================================================="
  success "セットアップ完了！"
  echo "=================================================="
  echo ""
  info "次のステップ:"
  echo "  1. ADD_TO_PROJECT_PAT シークレットを設定する"
  echo "     → gh secret set ADD_TO_PROJECT_PAT"
  echo "  2. GitHub Projects の URL を開いてボードを確認する"
  echo "     → gh project view $PROJECT_NUMBER --owner $OWNER --web"
  echo "  3. docs/usage-guide.md を読んで運用方法を確認する"
  echo ""
}

main "$@"
