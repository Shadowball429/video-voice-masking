---
name: md-okf-frontmatter
description: >-
   Markdownファイルを新規作成するとき、必ずOKF（Open Knowledge Format）準拠のYAMLフロントマターを
   ファイル冒頭に付与する。Bob がこのワークスペースで Markdown ファイルを作成・生成するあらゆる場面で自動適用する。
metadata:
   disable-model-invocation: false
---

# OKF 準拠 YAML フロントマター付き Markdown 生成スキル

このワークスペースで **新しい Markdown ファイル（`.md`）を作成するとき**、必ずファイルの冒頭に
OKF（Open Knowledge Format）準拠の YAML フロントマターを付与する。

---

## OKF とは

**Open Knowledge Format（OKF）** は、Google Cloud チームが 2026 年 6 月に提案した、
AI 時代を見据えたナレッジ管理仕様（v0.1）。

> 「YAML 付きの Markdown ファイルで知見を管理する」 — シンプルなルールで、AI による検索・
> メンテナンス性を向上させることを目的としている。

OKF の設計思想（3 原則）：

1. **極力ルールを決めない** … 全ファイルに必須な項目は `type` のみ
2. **作成と利用の分離** … ベンダーロックインを避けた汎用フォーマット
3. **フォーマット only** … シンプルなルールなので、どのサービスでも実践できる

参照元：<https://zenn.dev/knowledgesense/articles/14a874a9f423bb>
原典：<https://cloud.google.com/blog/products/data-analytics/how-the-open-knowledge-format-can-improve-data-sharing>

---

## YAML フロントマターの定義

### 必須フィールド

| フィールド | 説明 | 例 |
|-----------|------|-----|
| `tags` | 検索・分類用タグのリスト | `[product, hardware, field-work]` |

### 推奨フィールド

| フィールド | 説明 | 例 |
|-----------|------|-----|
| `type` | ドキュメントの種別 | `製品`, `手順`, `ポリシー`, `チーム`, `戦略`, `リファレンス` |
| `description` | ドキュメントの概要（1〜2 文） | `現場作業者向けスマートグラスの製品概念。` |
| `timestamp` | 作成または最終更新日時（ISO 8601） | `2026-06-21T00:00:00+09:00` |
| `owner` | このドキュメントのオーナー（チーム名・個人名） | `hardware-product` |

### オプションフィールド

| フィールド | 説明 | 例 |
|-----------|------|-----|
| `resource` | URN 形式によるリソース識別子 | `urn:company:org:category:concept-name` |
| `visibility` | 公開範囲 | `internal`, `public`, `restricted` |
| `review_status` | レビュー状態 | `draft`, `approved`, `archived` |
| `reviewed_by` | レビュアー | `product-lead` |
| `freshness_sla` | 鮮度 SLA（更新サイクルの目安） | `monthly`, `weekly`, `yearly` |

---

## フロントマターのテンプレート

新しい Markdown ファイルを作成するとき、以下のテンプレートをファイルの冒頭に配置すること。

```yaml
---
tags: [<tag1>, <tag2>]            # 必須
type: <ドキュメント種別>          # 推奨 — 例: 手順 / ポリシー / 製品 / チーム / 戦略
description: <1〜2文の概要>
timestamp: <YYYY-MM-DDTHH:MM:SS+09:00>
owner: <オーナーチーム or 個人>
---
```

必要に応じて `resource`, `visibility`, `review_status`, `reviewed_by`, `freshness_sla` を追加する。

---

## 手順

1. Markdown ファイルの作成が必要なタスクを受けたとき、まずコンテキストから以下を判断する：
   - `tags`（関連タグ。必ず 1 つ以上設定する）
   - `type`（ドキュメント種別。コンテキストから推測できる場合は設定する）
   - `description`（概要）
   - `owner`（オーナー。不明なら省略可）

2. `timestamp` は **実行時点の現在日時** を ISO 8601 形式で生成する。

3. `write_file` でファイルを作成するとき、必ずフロントマターを **ファイルの 1 行目** から配置する。
   フロントマターより前にコンテンツを書かない。

4. `type` の選択ガイド（代表例）：

   | ドキュメントの内容 | 推奨 `type` 値 |
   |-----------------|--------------|
   | 製品・機能の定義 | `製品` / `product` |
   | 操作・作業手順 | `手順` / `playbook` |
   | ルール・方針 | `ポリシー` / `policy` |
   | チーム・組織情報 | `チーム` / `team` |
   | 計画・戦略 | `戦略` / `strategy` |
   | 設計・仕様書 | `設計` / `design` |
   | 参考資料・用語集 | `リファレンス` / `reference` |
   | テスト・品質管理 | `テスト` / `test` |
   | タスク・作業記録 | `タスク` / `task` |

5. ユーザーが明示的に type を指定した場合はその値を尊重する。

---

## 注意事項

- このスキルは **新規作成時のみ** 適用する。既存ファイルの編集・追記では自動でフロントマターを変更しない。
- ただし既存ファイルにフロントマターが**存在しない**場合に追記を求められたときは付与してよい。
- `.bob/skills/` 配下の SKILL.md など、Bob 自身の設定ファイルには適用しない（スキルファイルは別の frontmatter スキーマを持つため）。
- `tags` は最低限必ず埋める。他のフィールドはコンテキストから推測できる範囲で埋め、不明な値は省略する。
