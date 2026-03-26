# GitHub Projects Template

チーム開発向け GitHub Projects v2 のテンプレートリポジトリです。
Kanban ボード・Issue テンプレート・自動化ワークフローがすぐに使える状態で含まれています。

## 含まれているもの

| 種類 | 内容 |
|------|------|
| **Issue テンプレート** | Feature Request / Bug Report / Task の 3 種類 |
| **PR テンプレート** | チェックリスト付きの標準フォーマット |
| **GitHub Actions** | プロジェクトへの自動追加・ステータス自動更新・自動ラベル付け |
| **セットアップスクリプト** | Project ボード・ラベル・フィールドを一括作成 |

## クイックスタート

### 1. テンプレートからリポジトリを作成

```bash
gh repo create MY_ORG/my-project \
  --template YOUR_ORG/GitHubProjectsTemplate \
  --private
```

または Web UI の「Use this template」から作成。

### 2. プロジェクトをセットアップ

```bash
# project スコープでログイン
gh auth refresh -s project

# セットアップ実行（Project ボード・ラベル・フィールドを自動作成）
bash scripts/setup-project.sh
```

### 3. PAT をシークレットに登録

[GitHub Settings > Personal access tokens](https://github.com/settings/tokens) で `project` スコープ付きの PAT を作成し:

```bash
gh secret set ADD_TO_PROJECT_PAT --repo YOUR_ORG/YOUR_REPO
```

これで Issue/PR の作成・クローズ・マージ時に Project ステータスが自動更新されます。

## Kanban ステータス

```
📋 Backlog  →  🔲 Todo  →  🔄 In Progress  →  👀 In Review  →  ✅ Done
```

## 自動化

- Issue 作成 → Project に自動追加
- Issue アサイン → **In Progress** へ
- PR オープン → **In Review** へ
- PR マージ → **Done** へ・関連 Issue を自動クローズ
- PR の変更ファイルに基づいてラベル自動付与

## ドキュメント

詳しい運用方法は [docs/usage-guide.md](docs/usage-guide.md) を参照してください。

## 必要なもの

- [gh CLI](https://cli.github.com/) v2.40 以上
- `project` スコープ付きの Personal Access Token
