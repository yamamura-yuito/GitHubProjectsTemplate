# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 概要

このリポジトリは GitHub Projects v2 を活用したチーム開発向けのテンプレートリポジトリです。Kanban ベースのプロジェクト管理を素早く始められるよう、Issue/PR テンプレート・自動化ワークフロー・セットアップスクリプトが含まれています。

## リポジトリ構造

```
.github/
  ISSUE_TEMPLATE/         # Issue テンプレート（yml 形式）
    feature_request.yml
    bug_report.yml
    task.yml
    config.yml            # blank issues 無効化
  workflows/
    project-automation.yml  # Issue/PR の Project への自動追加・ステータス更新
    auto-label.yml          # ファイル変更・テンプレート選択によるラベル自動付与
  labeler.yml               # actions/labeler の設定（変更ファイルとラベルのマッピング）
  pull_request_template.md

scripts/
  setup-project.sh        # gh CLI で Project・ラベル・フィールドを一括作成するスクリプト

docs/
  usage-guide.md          # 運用ガイド（スプリント運用・トラブルシューティング含む）
```

## 設定が必要なもの

GitHub Actions の自動化を動かすには以下が必要:

- **シークレット `ADD_TO_PROJECT_PAT`**: `project` スコープ付きの PAT
- **変数 `PROJECT_NUMBER`**: プロジェクト番号（setup スクリプトが自動設定）
- **変数 `PROJECT_URL`**: プロジェクトの URL（setup スクリプトが自動設定）

## GitHub Actions のアーキテクチャ

`project-automation.yml` は GraphQL API で Project v2 を操作する。Organization プロジェクトと個人プロジェクトの両方に対応するため、クエリで `organization` と `user` の両フィールドを試みる。

ステータス更新のロジック:
- `issues: opened/reopened` → Project に追加
- `issues: assigned` → In Progress
- `issues: closed` → Done
- `pull_request: opened/ready_for_review` → In Review
- `pull_request: converted_to_draft` → In Progress
- `pull_request: closed (merged)` → Done

## セットアップスクリプトの注意点

`scripts/setup-project.sh` は `gh project field-create` コマンドを使用する。このコマンドは gh CLI v2.40 以上が必要。`--single-select-options` はカンマ区切りで複数オプションを指定できる。

Kanban の Status フィールドはプロジェクト作成時にデフォルトで作成されるため、スクリプトでは追加フィールド（Priority/Type/Size/Sprint）のみ作成する。

## テンプレートの変更時の注意

Issue テンプレート（`.github/ISSUE_TEMPLATE/*.yml`）の `dropdown` の選択肢を変更した場合、`auto-label.yml` ワークフロー内の文字列マッチングも合わせて更新すること。
