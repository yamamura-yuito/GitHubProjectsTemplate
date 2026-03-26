# GitHub Projects 運用ガイド

## 概要

このガイドでは、GitHub Projects v2 を使ったチーム開発の運用方法を説明します。

---

## 1. 初期セットアップ

### 1-1. このテンプレートリポジトリを使う

新しいリポジトリを作成する際に、このリポジトリをテンプレートとして使用します。

```bash
# GitHub CLI でリポジトリを作成する場合
gh repo create MY_ORG/my-project \
  --template YOUR_ORG/GitHubProjectsTemplate \
  --private
```

または GitHub の Web UI から:
1. このリポジトリの「Use this template」ボタンをクリック
2. 新しいリポジトリ名・オーナーを設定して作成

### 1-2. プロジェクトをセットアップする

セットアップスクリプトを実行して、Project ボード・ラベル・フィールドを自動で作成します。

```bash
# gh CLI のインストール (未インストールの場合)
# macOS:   brew install gh
# Windows: winget install --id GitHub.cli

# ログイン (project スコープが必要)
gh auth login
gh auth refresh -s project

# セットアップ実行
bash scripts/setup-project.sh
```

### 1-3. PAT（個人アクセストークン）の設定

GitHub Actions の自動化に必要な PAT を設定します。

1. [GitHub Settings > Developer settings > Personal access tokens](https://github.com/settings/tokens) を開く
2. 「Generate new token (classic)」をクリック
3. **`project`** スコープにチェックを入れて生成
4. リポジトリのシークレットに登録:

```bash
gh secret set ADD_TO_PROJECT_PAT --repo YOUR_ORG/YOUR_REPO
```

---

## 2. Kanban ボードの運用

### ステータス一覧

| ステータス | 意味 | 遷移タイミング |
|-----------|------|----------------|
| 📋 **Backlog** | 将来対応予定の積み残し | Issue 作成時（デフォルト） |
| 🔲 **Todo** | 次のスプリントで着手予定 | スプリント計画時に手動で移動 |
| 🔄 **In Progress** | 作業中 | Issue をアサインした時に自動 |
| 👀 **In Review** | レビュー待ち | PR をオープンした時に自動 |
| ✅ **Done** | 完了 | Issue クローズ / PR マージ時に自動 |

### 自動化されているアクション

| トリガー | アクション |
|---------|-----------|
| Issue を作成 | Project に追加（Backlog） |
| Issue にアサイン | ステータスを **In Progress** へ |
| Issue をクローズ | ステータスを **Done** へ |
| PR をオープン | Project に追加、ステータスを **In Review** へ |
| PR をドラフトに変換 | ステータスを **In Progress** へ |
| PR をマージ | ステータスを **Done** へ |

---

## 3. Issue の作成

### テンプレートの使い方

Issue 作成時に以下のテンプレートから選択します:

- **🚀 Feature Request** — 新機能・改善の提案
- **🐛 Bug Report** — バグ・不具合の報告
- **📋 Task** — 開発タスク・作業項目

### ラベル体系

| カテゴリ | ラベル | 説明 |
|---------|--------|------|
| **優先度** | `priority: high` | 緊急・重要 |
| | `priority: medium` | 通常優先度 |
| | `priority: low` | 優先度低め |
| **タイプ** | `type: feature` | 新機能 |
| | `type: bug` | バグ |
| | `type: task` | タスク |
| | `type: docs` | ドキュメント |
| | `type: chore` | 依存関係更新等 |
| | `type: refactor` | リファクタリング |
| **サイズ** | `size: XS/S/M/L/XL` | 作業量の見積もり |
| **ステータス** | `status: blocked` | ブロック中 |
| | `status: needs-info` | 情報が必要 |
| | `status: wontfix` | 対応しない |

---

## 4. PR の作成とレビュー

### PR テンプレート

PR 作成時にテンプレートが自動で読み込まれます。必ず以下を記載してください:

1. **概要** — 変更の目的と内容
2. **Closes #番号** — 関連 Issue との紐付け（マージ時に自動クローズ）
3. **変更の種類** — 該当するものをチェック
4. **テスト内容** — 動作確認の内容

### レビューフロー

```
1. PR 作成          → ステータスが自動で "In Review" に
2. レビュアーを指定  → GitHub がレビューリクエストを送信
3. レビュー対応      → コメントへの返答・修正
4. 承認             → LGTM / Approve
5. マージ           → 関連 Issue が自動でクローズ・Done へ
```

---

## 5. スプリント運用

### スプリントの流れ（2週間スプリントの例）

```
月曜（スプリント開始）
  └─ スプリント計画
       ├─ Backlog から Todo へ Issue を移動
       ├─ 各 Issue の Size・担当者を設定
       └─ Sprint フィールドを設定

毎日
  └─ デイリースタンドアップ（ボードを見ながら）
       ├─ 昨日やったこと
       ├─ 今日やること
       └─ ブロッカー

金曜（スプリント終了）
  └─ スプリントレビュー
       ├─ Done の Issue を確認・デモ
       └─ 残った Issue の扱いを決定（次 Sprint / Backlog 戻し）
```

### フィルタリング活用例

Project ボードの Filter 機能で絞り込みができます:

```
# 自分のタスクだけ表示
assignee:@me

# 高優先度のみ
label:"priority: high"

# 特定のスプリントのみ
sprint:"Sprint 1"

# バグのみ
label:"type: bug"
```

---

## 6. ロードマップの管理

Project の **Roadmap** ビューを使ってマイルストーン単位の計画を可視化します。

### ビューの追加方法

1. Project を開く
2. 「+ New view」をクリック
3. 「Roadmap」を選択
4. `Milestone` でグループ化するとスプリント/リリース単位で整理できる

### マイルストーンの活用

```bash
# マイルストーンを作成
gh api repos/OWNER/REPO/milestones \
  --method POST \
  --field title="v1.0.0" \
  --field description="初回リリース" \
  --field due_on="2024-03-31T00:00:00Z"
```

---

## 7. トラブルシューティング

### 自動化が動作しない

1. `ADD_TO_PROJECT_PAT` シークレットが設定されているか確認
   ```bash
   gh secret list --repo OWNER/REPO
   ```

2. PAT に `project` スコープがあるか確認
   - GitHub Settings > Developer settings > Personal access tokens で確認

3. `PROJECT_URL` 変数が正しいか確認
   ```bash
   gh variable list --repo OWNER/REPO
   ```

4. Actions のログを確認
   ```bash
   gh run list --repo OWNER/REPO --workflow project-automation.yml
   gh run view RUN_ID --log
   ```

### Project に自動追加されない

Organization のプロジェクトの場合、PAT ではなく Organization の OAuth App 承認が必要なことがあります。Organization の Settings > OAuth App access restrictions を確認してください。
