# 3D Printing Lab

3Dプリント学習・実験の記録用リポジトリ。

## 背景

3Dプリント用の設計手法をキャッチアップするのが目的。特に **寸法重視の実用部品** を作りたい。

GUI CAD と コードファースト CAD を実際に試して比較し、自分に合うワークフローを見つける。

## 検証対象ツール

| ツール                    | 種別                        | 位置づけ                                                           |
| ------------------------- | --------------------------- | ------------------------------------------------------------------ |
| **OpenSCAD**              | コードファースト / メッシュ | 枯れていて情報豊富。`cube()`/`difference()` でコード記述。本命候補 |
| **Fusion 360 (Personal)** | GUI / パラメトリック        | 業界定番。情報最多。無料(個人・非商用、3年更新)                    |
| **ForgeCAD.io**           | コードファースト / JS・TS   | 新興(2026〜)。CAD-as-code。実験的に触る                            |

詳細な比較観点は [`docs/tool-comparison.md`](docs/tool-comparison.md) を参照。

## プリンタ

**Bambu Lab A1 Mini** — スペックと制約は [`docs/printer-profile.md`](docs/printer-profile.md) にまとめてある。
スライサーは **Bambu Studio**。

## リポジトリ構成

```
.
├── README.md               このファイル
├── docs/                   恒久的なナレッジ・ガイド
│   ├── printer-profile.md  A1 Mini のスペック・制約・運用メモ
│   ├── design-rules.md     3Dプリント設計のチェックリスト(FDM/A1 Mini向け)
│   ├── tool-comparison.md  CADツール比較の評価軸と所感
│   ├── workflow.md         モデリング→スライス→印刷の標準手順
│   └── glossary.md         用語集(CAD/プリント用語)
├── experiments/            個々の実験ログ(1実験=1ファイル)
│   ├── README.md           実験ログの書き方・インデックス
│   └── TEMPLATE.md         実験ログのテンプレート
├── models/                 CADソースファイル(ツール別)
│   ├── blender/
│   ├── openscad/
│   ├── fusion/
│   └── forgecad/
├── slices/                 スライス済みデータ・印刷設定メモ(.gcode等)
├── reference/              外部資料・リンク・データシート保管
├── scripts/                補助スクリプト(変換・バッチ処理など)
└── .github/                Issueテンプレート等(任意)
```

## 運用ルール

- **1つの実験 = `experiments/` に1ファイル**。`TEMPLATE.md` をコピーして使う。
- 失敗も必ず記録する。失敗の記録が一番価値がある。
- モデルのソース(.scad / .f3d / .forge.js)は必ずコミットする。エクスポートした STL/3MF は再生成可能なので任意。
- 印刷設定(ノズル温度・レイヤー高・サポート有無など)は実験ログに必ず残す。同じ結果を再現できるように。

## クイックスタート

1. [`docs/printer-profile.md`](docs/printer-profile.md) と [`docs/design-rules.md`](docs/design-rules.md) に目を通す
2. 各ツールをセットアップ([`docs/tool-comparison.md`](docs/tool-comparison.md) のセットアップ節)
3. 最初の課題: 同じ簡単な部品を3ツールそれぞれで作り、印刷して比較する
4. 結果を `experiments/` に記録
