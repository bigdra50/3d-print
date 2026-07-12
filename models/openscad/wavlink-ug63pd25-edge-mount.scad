// WAVLINK UG63PD25 デスクエッジマウント (端部ブラケット×2, 左右ミラー) — OpenSCAD
// Project: 3d-print / 設計ブリーフ: reference/wavlink-ug63pd25-mount-design-brief.md
//
// 方式:
//   - ドック(221×91.6×29.4mm, 約425g)は剛体のアルミ筐体なので、両端だけを
//     端部ブラケット2個で支える(中央無支持)。幅221mmを部品にしないことで
//     A1 Mini の造形幅180mm制約を回避する。横棒・接合部なし。
//   - 各ブラケットは M5ネジ+六角ナットのネジ締めクランプで天板(実測14.6mm)を掴む。
//     ブラケットは締める前なら机エッジに沿って自由にスライドできる。
//   - 構造材はすべてドック端面より外側(アウトボード)に置き、ドックは机縁の
//     手前に水平吊り下げ、天面をクランプ下顎よりさらに下げる。これにより
//     背面の HDMI/DP/電源ケーブルは、ポート位置が未採寸でも何にも遮られず
//     そのまま机下へ直進できる。前面 USB/音声は手前に開放される。
//   - ドック底は floor tongue(端部の差し込み棚)で受け、前後リップ+上ツメで
//     保持。筐体との接触は端部最小限、端面壁には通気窓 → 発熱対策(ブリーフ§6.2)。
//
// 取付手順:
//   1. 左ブラケットを机エッジの目標位置でネジ締め固定する。
//   2. ドックを水平に持ち、左端を左ブラケットのポケットへ横(X方向)から差し込む。
//   3. 右ブラケット(ネジ緩め)を机エッジに沿って内側へスライドし、
//      ドック右端をポケットへ受け入れたらネジを締める。
//   取り外しは逆順。ドックを直接抜き差しする必要はない。
//
// ハードウェア (BOM):
//   - M5×16 ねじ ×2 (蝶ねじ or ローレットノブ付き推奨。六角穴付きでも可)
//   - M5 六角ナット ×2 (下顎上面の溝へ横からスライド挿入)
//   - フェルト/EVA/TPU パッド少々 (天板の傷防止。机上プレート裏とねじ先端に貼る)
//
// 印刷:
//   - 材料は PETG 推奨(ドックが発熱し PLA の軟化域と重なるため。ブリーフ§6.2)
//   - part="print" が印刷向きレイアウト(背板をビルドプレートへ。2個で1プレート)
//   - この向きなら主要な曲げ荷重が層内方向に載り、サポート不要。
//     ナット溝の天井のみ幅約8.3mmの水平ブリッジになるが、A1 Mini なら
//     サポートなしで渡れる(品質が気になる場合だけ溝内にサポートを足す)
//   - 推奨: 0.2mm層 / 壁4 / インフィル25〜40% / 象の足はスライサ補正(0.15mm)
//
// 要実測・仮値パラメータ(後から調整する前提):
//   - dock_corner_r  : 筐体角のR(プレビュー表示と嵌合余裕の確認用)
//   - dock_foot_h    : ゴム足の高さ。足が tongue の外なら 0 にする
//   - front/rear_lip_cover : リップの被り高さ。端部25mm圏の最下部にポートが
//     来る場合は下げる(ポートの端からのmm位置が未採寸のため保守的に低め)。
//     干渉する側は 0 まで下げてよい(床とリップ形状は残り、保持は残る側の
//     リップ+上ツメで成立する)
//   - top_lip_y_fracs : 上ツメ2箇所の奥行位置。天面の放熱スリットを避けて調整
//
// 単位はすべて mm。part = "assembly" | "print" | "left" | "right"

/* ===================== パラメータ ===================== */
// --- ドック (UG63PD25 実測) ---
dock_w        = 221;    // 幅(左右)
dock_d        = 91.6;   // 奥行(手前-奥)
dock_h        = 29.4;   // 厚み(高さ)
dock_corner_r = 2;      // 筐体角R (仮値・要実測)
dock_foot_h   = 2;      // ゴム足高さ (仮値・要実測。足がtongueに乗る前提)
fit_clear     = 0.4;    // はめ合い隙間・片側 (緩い嵌合 0.3〜0.5)

// --- 机 ---
desk_thickness  = 14.6; // 天板厚 (実測)
desk_slot_clear = 0.8;  // スロット上下の余裕 (FDM収縮+差し込み性)
clamp_depth     = 32;   // 掴み代: 机上/机下に伸びる長さ (25〜40)

// --- クランプねじ (M5 + 六角ナット) ---
screw_d          = 5;
screw_hole_clear = 0.6; // 穴の直径余裕 (水平穴は縮むため大きめ)
nut_af           = 8;   // M5ナット二面幅
nut_ac           = 9.2; // M5ナット対角
nut_th           = 4.7; // M5ナット厚
nut_clear        = 0.3;

// --- 構造 ---
wall           = 6;     // 側板(背板)厚
plate_th       = 5;     // 机上プレート厚
jaw_th         = 8;     // 下顎厚 (ナット溝5を掘っても底3残る)
clamp_w        = 28;    // クランプ部の幅 (X方向)
spine_th       = 6;     // 縦柱(机エッジ面に沿う)の厚み
tongue_reach   = 25;    // ドック底への差し込み量 (端から)
tongue_th      = 6;     // tongue床厚
lip_th         = 4;     // 前後リップ厚
front_lip_cover = 6;    // ドック本体下端からの前リップ被り (前面ポート要確認)
rear_lip_cover  = 5;    // 同・後リップ被り (背面ポート要確認)
rear_gap       = 15;    // 机エッジ面→ドック背面の距離 (通気・指掛かり)
dock_top_clear = 2;     // クランプ下顎の下面→ドック天面の間隔
top_lip_len    = 14;    // 上ツメのX長 (背板外面起点。ドック天面への被りは約7.6)
top_lip_w      = 16;    // 上ツメのY幅
top_lip_th     = 4;     // 上ツメ厚
top_lip_clear  = 0.8;   // 上ツメとドック天面の隙間
top_lip_y_fracs = [0.25, 0.75]; // 上ツメの奥行位置 (ドック奥行比)。前後2箇所で、
                                // 前縁支点・後縁支点どちらの持ち上がり回転も受ける

// --- 仕上げ ---
fillet_int = 2.5;       // 内角フィレット (応力集中対策)。dock_foot_h=0 で使う場合は
                        // fillet_int <= dock_corner_r + fit_clear を目安に下げる
fillet_ext = 1.5;       // 外角の丸め
win_margin = 13;        // 端面壁の通気窓まわりのフレーム幅
win_r      = 5;         // 窓の角R

// --- レイアウト / その他 ---
part        = "assembly"; // "assembly" | "print" | "left" | "right"
show_ghosts = true;       // assembly でドック/机を半透明表示
print_gap   = 8;          // print レイアウトの部品間隔
$fn         = 48;
eps         = 0.05;

/* ===================== 派生値 ===================== */
// 座標系(使用状態): 机エッジ面 Y=0 (机は Y<0)、天板上面 Z=0。
// ブラケットは背板外面を X=0 に置き、+X が内側(ドック側)。
slot_h       = desk_thickness + desk_slot_clear;
jaw_top      = -slot_h;                         // 下顎の上面 (スロット底)
jaw_bot      = jaw_top - jaw_th;
dock_top     = jaw_bot - dock_top_clear;        // ドック天面 (下顎より下げる)
dock_bot     = dock_top - dock_h;
seat_z       = dock_bot - dock_foot_h;          // tongue上面 (ゴム足が乗る)
tongue_bot   = seat_z - tongue_th;
dock_rear_y  = rear_gap;
dock_front_y = rear_gap + dock_d;
rear_lip_y   = dock_rear_y - fit_clear - lip_th;   // 後リップ外面Y
front_lip_y  = dock_front_y + fit_clear;           // 前リップ内面Y
profile_y_end = front_lip_y + lip_th;              // プロファイル前端
endwall_top  = dock_top + top_lip_clear + top_lip_th; // 端面壁・上ツメの上面
rear_lip_top  = dock_bot + rear_lip_cover;
front_lip_top = dock_bot + front_lip_cover;
flange_x     = wall + fit_clear + tongue_reach;    // tongueのX長
screw_x      = (wall + clamp_w) / 2;               // ねじ位置 (背板を避けた中心)
screw_y      = -(clamp_depth - 10);
screw_hole_r = (screw_d + screw_hole_clear) / 2;

prof_w = clamp_depth + profile_y_end;              // 側面プロファイル外形
prof_h = plate_th - tongue_bot;

/* ===================== 検査 ===================== */
assert(prof_w <= 176, "側面プロファイルが180mmベッドに収まらない");
assert(prof_h <= 176, "側面プロファイルが180mmベッドに収まらない");
assert(2 * prof_h + print_gap <= 176,
    "printレイアウトが1プレートに収まらない。厚い天板などでprof_hが伸びた場合は part=\"left\" / \"right\" で1個ずつ2プレートに分けて印刷する");
assert(flange_x <= 180 && clamp_w <= 180, "造形高さ超過");
assert(screw_x - (nut_af + nut_clear) / 2 >= wall, "ナット溝が背板に食い込む");
assert(clamp_w - screw_x - (nut_af + nut_clear) / 2 >= 3, "ナット溝の外側肉厚不足");
assert(jaw_th - nut_th - nut_clear >= 2.5, "ナット溝下の肉厚不足");
assert(dock_top_clear >= 1, "ドック天面と下顎のクリアランス不足");

echo(str("=== WAVLINK edge mount ==="));
echo(str("side profile: ", prof_w, " x ", prof_h, " mm, print height(max flange): ", flange_x, " mm"));
echo(str("mount total width along desk: ", dock_w + 2 * (wall + fit_clear), " mm"));
echo(str("dock top sits ", -dock_top, " mm below desktop surface"));
echo(str("BOM: M5x16 screw x2, M5 hex nut x2, felt/TPU pads"));

/* ===================== 2D ユーティリティ ===================== */
// (x=使用系Y, y=使用系Z) で側面プロファイルを描き、+X(使用系)へ押し出す。
module bar(y0, z0, y1, z1) {
    translate([y0, z0]) square([y1 - y0, z1 - z0]);
}

// 内角フィレット(closing) → 外角丸め(opening)
module prof_round() {
    offset(r = fillet_ext) offset(delta = -fillet_ext)
        offset(r = -fillet_int) offset(r = fillet_int)
            children();
}

module extrude_x(len) {
    rotate([90, 0, 90]) linear_extrude(height = len) children();
}

/* ===================== 側面プロファイル ===================== */
// 背板(側板): クランプC形 + 机エッジ縦柱 + ドック端面壁(通気窓付き)
module plate_profile() {
    difference() {
        prof_round() union() {
            bar(-clamp_depth, 0, spine_th, plate_th);        // 机上プレート
            bar(-clamp_depth, jaw_bot, spine_th, jaw_top);   // 下顎
            bar(0, tongue_bot, spine_th, plate_th);          // 縦柱
            bar(0, tongue_bot, profile_y_end, endwall_top);  // 端面壁 + tongue域
        }
        vent_window();
    }
}

// 通気窓 (端面壁の中抜き。フレーム win_margin を残す)
module vent_window() {
    wy0 = spine_th + lip_th + win_margin;
    wy1 = front_lip_y - win_margin;
    wz0 = tongue_bot + win_margin;
    wz1 = endwall_top - win_margin;
    if (wy1 - wy0 > 20 && wz1 - wz0 > 10)
        translate([wy0 + win_r, wz0 + win_r])
            offset(r = win_r)
                square([wy1 - wy0 - 2 * win_r, wz1 - wz0 - 2 * win_r]);
}

// クランプC形 (幅 clamp_w のフランジ)
module clamp_profile() {
    prof_round() union() {
        bar(-clamp_depth, 0, spine_th, plate_th);            // 机上プレート
        bar(-clamp_depth, jaw_bot, spine_th, jaw_top);       // 下顎
        bar(0, jaw_bot, spine_th, plate_th);                 // 前柱 (机エッジ面)
    }
}

// tongue + 前後リップ (幅 flange_x のフランジ)
module tongue_profile() {
    prof_round() union() {
        bar(0, tongue_bot, profile_y_end, seat_z);                        // 床
        bar(rear_lip_y, tongue_bot, rear_lip_y + lip_th, rear_lip_top);   // 後リップ
        bar(front_lip_y, tongue_bot, front_lip_y + lip_th, front_lip_top); // 前リップ
    }
}

// 上ツメ (幅 top_lip_len のフランジ、前後2箇所)
module top_lip_profile() {
    prof_round()
        for (f = top_lip_y_fracs) {
            y0 = dock_rear_y + dock_d * f - top_lip_w / 2;
            bar(y0, dock_top + top_lip_clear, y0 + top_lip_w, endwall_top);
        }
}

/* ===================== 3D 部品 ===================== */
// M5 通し穴。印刷時は水平穴になるため teardrop 形状 (頂点は+X=印刷上方向)。
module screw_hole() {
    pts = concat(
        [for (a = [45 : 5 : 315]) screw_hole_r * [cos(a), sin(a)]],
        [[screw_hole_r * sqrt(2), 0]]
    );
    translate([screw_x, screw_y, jaw_bot - 1])
        linear_extrude(height = jaw_th + 2)
            polygon(pts);
}

// ナットスライド溝 (下顎上面、クランプ後端から差し込む)
module nut_slot() {
    w = nut_af + nut_clear;
    d = nut_th + nut_clear;
    y_end = screw_y + nut_ac / 2 + nut_clear;
    translate([screw_x - w / 2, -clamp_depth - 1, jaw_top - d])
        cube([w, y_end + clamp_depth + 1, d + eps]);
}

// tongue内側上端の45度面取り (ドック横スライド挿入時にゴム足が引っ掛からないように)
module tongue_lead_chamfer() {
    ch = 2;
    translate([flange_x, (rear_lip_y + profile_y_end) / 2, seat_z])
        rotate([0, 45, 0])
            cube([ch * sqrt(2), profile_y_end - rear_lip_y + 2, ch * sqrt(2)], center = true);
}

// 左端用ブラケット (背板外面 X=0, 内側+X)。右端用は mirror で生成。
module bracket() {
    difference() {
        union() {
            extrude_x(wall)        plate_profile();
            extrude_x(clamp_w)     clamp_profile();
            extrude_x(flange_x)    tongue_profile();
            extrude_x(top_lip_len) top_lip_profile();
        }
        screw_hole();
        nut_slot();
        tongue_lead_chamfer();
    }
}

/* ===================== プレビュー用ゴースト ===================== */
module dock_ghost() {
    color("silver", 0.35)
        translate([0, dock_rear_y, dock_bot])
            linear_extrude(height = dock_h)
                translate([dock_corner_r, dock_corner_r])
                    offset(r = dock_corner_r)
                        square([dock_w - 2 * dock_corner_r, dock_d - 2 * dock_corner_r]);
}

module desk_ghost() {
    color("burlywood", 0.3)
        translate([-40, -100, -desk_thickness])
            cube([dock_w + 80, 100, desk_thickness]);
}

/* ===================== レイアウト ===================== */
module assembly() {
    color("steelblue") translate([-(wall + fit_clear), 0, 0]) bracket();
    color("steelblue") translate([dock_w + wall + fit_clear, 0, 0])
        mirror([1, 0, 0]) bracket();
    if (show_ghosts) {
        %dock_ghost();
        %desk_ghost();
    }
}

// 印刷向き: 背板をベッドへ。左右1個ずつを1プレートに並べる。
module print_layout() {
    translate([plate_th + 2, clamp_depth + 2, 0])
        rotate([0, -90, 0]) bracket();
    translate([plate_th + 2 + prof_h + print_gap - tongue_bot - plate_th, clamp_depth + 2, 0])
        rotate([0, 90, 0]) mirror([1, 0, 0]) bracket();
}

if (part == "assembly") assembly();
else if (part == "print") print_layout();
else if (part == "left")  bracket();
else if (part == "right") mirror([1, 0, 0]) bracket();
