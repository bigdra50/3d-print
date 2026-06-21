# CLAUDE.md

Claude Code 用のプロジェクトコンテキスト。作業前にこれを読むこと。

## このリポジトリは何か

3Dプリント学習・実験の記録用リポジトリ。**CADツールの比較検証**と、**Bambu Lab A1 Mini での造形ノウハウ蓄積**が目的。

3Dプリント向けの設計手法をキャッチアップ中。特に **寸法重視の実用部品** を作りたい。

## 検証中のツール

- **OpenSCAD** — コードファースト/メッシュ。本命候補。`.scad` は `models/openscad/`
- **Fusion 360 (Personal)** — GUI/パラメトリック。`.f3d` は `models/fusion/`
- **ForgeCAD.io** — 新興のコードファースト(JS/TS)。`.forge.js` は `models/forgecad/`

## プリンタ

Bambu Lab A1 Mini。詳細は `docs/printer-profile.md`。要点だけ:

- ビルドボリューム **180×180×180mm**
- 標準ノズル **0.4mm**(最小壁厚は実用上0.8mm以上)
- **エンクロージャー非対応 → 当面 PLA 主軸**(ABS/ASA/PC/Nylonは非推奨)
- スライサーは **Bambu Studio**

## 作業時の指針

- **設計タスクでは必ず `docs/design-rules.md` のチェックリストに従う**(水密性、最小壁厚、オーバーハング、公差など)
- **OpenSCAD/ForgeCADのコードを書くときはパラメータを変数化する**(寸法の一括変更ができるように)。オーナーはエンジニアなので、パラメトリックで再利用可能な設計を好む
- **実験を実施・記録するときは `experiments/TEMPLATE.md` をコピー**してフォーマットを守る。スライス設定は再現できるよう必ず記録
- **失敗も必ず記録する**。失敗の記録が最も価値がある
- 一般化できる知見が出たら、対応する `docs/` ファイルにも反映する
- モデルのソース(.scad/.f3d/.forge.js)は必ずコミット。エクスポートしたSTL/3MFは再生成可能なので任意

## ディレクトリ

- `docs/` — 恒久ナレッジ(printer-profile / design-rules / tool-comparison / workflow / glossary)
- `experiments/` — 個別の実験ログ(1実験1ファイル、TEMPLATEベース)
- `models/{openscad,fusion,forgecad}/` — CADソース
- `slices/` — スライス済みデータ・印刷設定メモ
- `reference/` — 外部資料・データシート
- `scripts/` — 補助スクリプト

## 当面の進め方

最初の課題は「同じ較正用パーツを3ツールで作り、A1 Miniで印刷して比較する」。詳細は `experiments/README.md` の推奨3実験を参照。最初の一歩は **公差較正キューブ(OpenSCAD)**。

## 注意

- ForgeCAD は同名別製品が複数ある。本プロジェクトで扱うのは **forgecad.io / GitHub: KoStard/ForgeCAD** のコードファースト版。混同しないこと(詳細 `docs/tool-comparison.md`)
- 寸法部品では**公差較正が最重要**。樹脂は膨張するので理論値と実寸がズレる。テストピースで自分の機体の実値を掴むことを最優先する
