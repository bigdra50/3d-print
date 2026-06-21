// 001 公差較正ゲージ (スロット + タブ) — OpenSCAD
// Project: 3d-print / 実験 001
//
// 目的: Bambu Lab A1 Mini + PLA の「寸法精度」と「直線勘合クリアランス」を較正する。
//   - ブロック外形を測れば収縮/膨張(寸法精度)が分かる
//   - 各スロットへ基準タブを差し込めば、すきま/中間/しまり/圧入になる
//     設計クリアランスが分かる
//
// 単位はすべて mm。寸法は下のパラメータで一括変更できる(パラメトリック設計)。
// クリアランスの定義: slot_width - tab_width(幅方向の総隙間。片側はその半分)。

/* ===================== パラメータ ===================== */
// --- 勘合 ---
tab_width      = 10;    // 公称勘合寸法 X (基準タブの幅)
tab_length     = 12;    // タブ Y
slot_depth     = 8;     // スロット深さ = 係合長 Z
tab_grip       = 4;     // 掴み代 (スロット上に出すタブ高さ)
clearance_min  = 0.00;  // 最小クリアランス
clearance_max  = 0.30;  // 最大クリアランス
clearance_step = 0.05;  // 刻み
slot_len_clear = 0.6;   // Y 固定クリアランス (勘合変数を X 一軸に限定)

// --- ブロック ---
floor_th       = 2;     // スロット床厚 (>= 0.8)
wall_between   = 3;     // スロット間の壁
wall_end       = 3;     // X 端マージン
wall_y         = 4;     // Y マージン

// --- ラベル (各段の天面に彫り込み) ---
emboss_labels  = true;
label_size     = 4;     // 文字高
label_depth    = 0.6;   // 彫り込み深さ (≒ 3 層 @0.2)
label_strip    = 6;     // ラベル用の天面フラット帯 (Y, スロット手前)

// --- レイアウト / その他 ---
gap_block_tab  = 8;     // プレート上のブロック-タブ間隔
part           = "all"; // "all" | "block" | "tab"
$fn            = 64;

// 象の足(elephant's foot)対策の底面面取りは v1 では入れない。
// まず素の状態でタブ底の膨らみが勘合に出るかを観察する(experiments/001 参照)。

eps = 0.05;             // ブーリアン用の微小オーバーラップ

/* ===================== 派生値 ===================== */
function clearance(i)  = clearance_min + i * clearance_step;
function slot_w(i)     = tab_width + clearance(i);
function n_steps()     = round((clearance_max - clearance_min) / clearance_step) + 1;
function sum_slot_w(i) = i <= 0 ? 0 : slot_w(i - 1) + sum_slot_w(i - 1); // j=0..i-1
function slot_x0(i)    = wall_end + sum_slot_w(i) + i * wall_between;     // スロット i 左端 X
function slot_cx(i)    = slot_x0(i) + slot_w(i) / 2;                      // スロット i 中心 X

n       = n_steps();
slot_y  = tab_length + slot_len_clear;
block_x = 2 * wall_end + sum_slot_w(n) + (n - 1) * wall_between;
block_y = wall_y + label_strip + slot_y + wall_y;
block_z = floor_th + slot_depth;
slot_y0 = wall_y + label_strip;          // スロットの Y 開始 (手前にラベル帯)
label_y = wall_y + label_strip / 2;      // ラベル中心 Y

// ラベル文字列: クリアランスを 1/100 mm 整数で表示 (例 0.15 -> "15", 0.05 -> "05")
function hund(i) = round(clearance(i) * 100);
function pad2(v) = v < 10 ? str("0", v) : str(v);
function clab(i) = pad2(hund(i));

/* ===================== モジュール ===================== */
module slot_cut(i) {
    translate([slot_x0(i), slot_y0, floor_th])
        cube([slot_w(i), slot_y, slot_depth + eps + 1]); // 上面を突き抜けるよう +1
}

module label_solid(txt, size) {
    linear_extrude(label_depth + eps)
        text(txt, size = size, halign = "center", valign = "center");
}

module test_block() {
    difference() {
        cube([block_x, block_y, block_z]);
        for (i = [0 : n - 1]) slot_cut(i);
        if (emboss_labels)
            for (i = [0 : n - 1])
                translate([slot_cx(i), label_y, block_z - label_depth])
                    label_solid(clab(i), label_size);
    }
}

module tab() {
    th = slot_depth + tab_grip;          // タブ高さ
    difference() {
        cube([tab_width, tab_length, th]);
        if (emboss_labels)               // 天面に公称幅を彫り込み
            translate([tab_width / 2, tab_length / 2, th - label_depth])
                label_solid(str(tab_width), min(label_size, tab_width - 3));
    }
}

/* ===================== レイアウト ===================== */
// 既定 (all) はブロックとタブをプレート上に並置し、1 ファイルで両方をエクスポートする。
if (part == "block" || part == "all")
    test_block();

if (part == "tab" || part == "all")
    translate([block_x + gap_block_tab, 0, 0]) tab();
