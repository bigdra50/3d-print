// WAVLINK UG63PD25 デスクエッジマウント (端部ブラケット×2, 左右ミラー) — OpenSCAD
// Project: 3d-print / 設計ブリーフ: reference/wavlink-ug63pd25-mount-design-brief.md
//
// 方式:
//   - ドック(221×91.6×29.4mm, 約425g)は剛体のアルミ筐体なので、両端だけを
//     端部ブラケット2個で支える(中央無支持)。幅221mmを部品にしないことで
//     A1 Mini の造形幅180mm制約を回避する。横棒・接合部なし。
//   - 各ブラケットは M5ねじ+六角ナットのネジ締めクランプで天板(実測14.6mm)を掴む。
//     ブラケットは締める前なら机エッジに沿って自由にスライドできる。
//   - 構造材はすべてドック端面より外側(アウトボード)に置き、ドックは机縁の
//     手前に水平吊り下げ、天面をクランプ下顎より下げる。背面の HDMI/DP/電源
//     ケーブルは基本的にそのまま机下へ直進できる。ただし端部近くのポートは
//     リップ(下端2mm×端10mm圏)と下顎(天面+4mm×端約22mm圏)に近づくため、
//     印刷前にポートの端からのmm位置を実測して干渉を確認すること。
//     前面 USB/音声は手前に開放される。
//   - ドック底は floor tongue(端部の差し込み棚)で受け、前後リップ+上ツメ2箇所で
//     保持。筐体との接触は端部最小限、端面壁には通気窓 → 発熱対策(ブリーフ§6.2)。
//
// 取付手順:
//   1. M5ナットを下顎の溝へ後方(机の反対側)からスライド挿入し、ねじを下から
//      軽く噛ませて脱落を防ぐ。
//   2. 左ブラケットを机エッジの目標位置でネジ締め固定する。
//      ※軽い手締め(目安0.3〜0.5N·m)で十分。強く締めすぎない。
//   3. ドックを水平に持ち、左端を左ブラケットのポケットへ横(X方向)から差し込む。
//   4. 右ブラケット(ネジ緩め)を机エッジに沿って内側へスライドし、
//      ドック右端をポケットへ受け入れたらネジを締める。
//   取り外しは逆順。ドックを直接抜き差しする必要はない。
//
// ハードウェア (BOM):
//   - M5×20 ねじ ×2 (蝶ねじ or ローレットノブ付き推奨。六角穴付きでも可だが
//     レンチで強締めしないこと)
//   - M5 六角ナット ×2 (下顎の溝へ後方からスライド挿入)
//   - 傷防止パッド: 机上プレート裏に厚さ pad_th(既定2mm)のEVA/フェルト、
//     ねじ先端に薄いフェルト。プレート裏のパッド厚はスロット高さに織り込み済み
//
// 印刷:
//   - 材料は PETG 推奨(ドックが発熱し PLA の軟化域と重なるため。ブリーフ§6.2)
//   - part="print" が印刷向きレイアウト(背板をビルドプレートへ。2個で1プレート)
//   - 層方向と荷重: クランプC形の曲げ・ナット溝床の曲げは層内方向で強い。
//     tongue と上ツメの片持ち根元のみ層間方向に載るが、応力は概算0.5MPa未満で
//     PETG層間強度(20〜30MPa)に対し余裕が大きい
//   - ナット溝の天井は幅5mmの両端支持ブリッジとして印刷される(サポート不要)
//   - 推奨: 0.2mm層 / 壁4 / インフィル25〜40% / 象の足はスライサ補正(0.15mm)
//
// 要実測・仮値パラメータ(後から調整する前提):
//   - 背面/前面ポートの端からのmm位置: 印刷前に必ず実測する。端10mm圏の最下部
//     2mmにポートが掛かるなら front/rear_lip_cover を 0 へ、天面から4mm以上
//     高く出るプラグが端22mm圏にあるなら dock_top_clear を増やす
//   - dock_corner_r  : 筐体角のR(プレビュー表示と嵌合余裕の確認用)
//   - dock_foot_h    : ゴム足の高さ。足が tongue の外なら 0 にし、代わりに
//     seat_rib_h=2 を立てて線接触スタンドオフにする(底面の放熱穴を塞がない)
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
pad_th          = 2;    // 机上プレート裏に貼る傷防止パッド厚 (スロット高さに算入)
clamp_depth     = 32;   // 掴み代: 机上/机下に伸びる長さ (25〜40)

// --- クランプねじ (M5 + 六角ナット) ---
screw_d          = 5;
screw_hole_clear = 0.6; // 穴の直径余裕 (水平穴は縮むため大きめ)
nut_af           = 8;   // M5ナット二面幅
nut_ac           = 9.2; // M5ナット対角
nut_th           = 4.7; // M5ナット厚
nut_clear        = 0.3;
nut_skin         = 1.2; // 溝天井のスキン厚 (溝を下顎上面へ開口させない。
                        // 印刷時に天井が両端支持ブリッジになり、ナットの
                        // 浮き上がりも拘束する)

// --- 構造 ---
wall           = 6;     // 側板(背板)厚
plate_th       = 5;     // 机上プレート厚
jaw_th         = 12;    // 下顎厚。ナット溝(5)+スキン(1.2)を引いた床5.8mmが
                        // クランプ予圧の全反力を受けるため薄くしないこと
clamp_w        = 28;    // クランプ部の幅 (X方向)
spine_th       = 6;     // 縦柱(机エッジ面に沿う)の厚み
tongue_reach   = 25;    // ドック底への差し込み量 (端から)
tongue_th      = 6;     // tongue床厚
lip_th         = 4;     // 前後リップ厚
lip_reach      = 10;    // リップのドック側への差し込み量 (端から。ポート干渉を
                        // 避けるため tongue_reach より短くしてある)
front_lip_cover = 2;    // ドック本体下端からの前リップ被り (ポート実測までは安全側)
rear_lip_cover  = 2;    // 同・後リップ被り (ポート実測までは安全側)
rear_gap       = 15;    // 机エッジ面→ドック背面の距離 (通気・指掛かり)
dock_top_clear = 4;     // クランプ下顎の下面→ドック天面の間隔 (背面プラグの
                        // オーバーモールドが天面より高く出るケースの逃げ)
seat_rib_h     = 0;     // tongue床上のスタンドオフリブ高さ。ゴム足が tongue に
                        // 乗らない構成(dock_foot_h=0)では 2 にして線接触を保つ
seat_rib_w     = 3;     // 同・リブ幅
top_lip_len    = 14;    // 上ツメのX長 (背板外面起点。ドック天面への被りは約7.6)
top_lip_w      = 16;    // 上ツメのY幅
top_lip_th     = 6;     // 上ツメ厚 (片持ち根元が層間方向のため厚めに)
top_lip_clear  = 0.8;   // 上ツメとドック天面の隙間
top_lip_y_fracs = [0.25, 0.75]; // 上ツメの奥行位置 (ドック奥行比)。前後2箇所で、
                                // 前縁支点・後縁支点どちらの持ち上がり回転も受ける

// --- 仕上げ ---
fillet_int = 2.5;       // 内角フィレット (応力集中対策)。dock_foot_h=0 で使う場合は
                        // fillet_int <= dock_corner_r + fit_clear を目安に下げる
fillet_ext = 1.5;       // 外角の丸め
slot_relief_r = 1.2;    // 机スロット最奥角の逃げ(dogbone)。角の立った天板が
                        // フィレットに乗り上げず奥まで着座するための逃がし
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
slot_h       = desk_thickness + desk_slot_clear + pad_th;
jaw_top      = -slot_h;                         // 下顎の上面 (スロット底)
jaw_bot      = jaw_top - jaw_th;
dock_top     = jaw_bot - dock_top_clear;        // ドック天面 (下顎より下げる)
dock_bot     = dock_top - dock_h;
dock_lift    = max(dock_foot_h, seat_rib_h);    // 底面と床の離隔 (足 or リブ)
seat_z       = dock_bot - dock_lift;            // tongue床の上面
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
lip_x        = wall + fit_clear + lip_reach;       // 前後リップのX長
screw_x      = (wall + clamp_w) / 2;               // ねじ位置 (背板を避けた中心)
screw_y      = -(clamp_depth - 10);
screw_hole_r = (screw_d + screw_hole_clear) / 2;
nut_floor_th = jaw_th - (nut_th + nut_clear) - nut_skin; // ナット溝下の床厚

prof_w  = clamp_depth + profile_y_end;             // 側面プロファイル外形
prof_h  = plate_th - tongue_bot;
print_h = max(flange_x, clamp_w, lip_x, top_lip_len); // 印刷時の造形高さ

/* ===================== 検査 ===================== */
assert(prof_w <= 176, "側面プロファイルが180mmベッドに収まらない");
assert(prof_h <= 176, "側面プロファイルが180mmベッドに収まらない");
assert(part != "print" || 2 * prof_h + print_gap <= 176,
    "printレイアウトが1プレートに収まらない。厚い天板などでprof_hが伸びた場合は part=\"left\" / \"right\" で1個ずつ2プレートに分けて印刷する");
assert(print_h <= 180, "造形高さ超過");
assert(screw_x - (nut_af + nut_clear) / 2 >= wall, "ナット溝が背板に食い込む");
assert(clamp_w - screw_x - (nut_af + nut_clear) / 2 >= 3, "ナット溝の外側肉厚不足");
assert(nut_floor_th >= 5,
    "ナット溝下の床が薄い。床はクランプ予圧の全反力を層間方向の曲げで受けるため5mm以上を確保する(jaw_thを増やす)");
assert(dock_top_clear >= 1, "ドック天面と下顎のクリアランス不足");

echo(str("=== WAVLINK edge mount ==="));
echo(str("side profile: ", prof_w, " x ", prof_h, " mm, print height: ", print_h, " mm"));
echo(str("mount total width along desk: ", dock_w + 2 * (wall + fit_clear), " mm"));
echo(str("dock top sits ", -dock_top, " mm below desktop surface"));
echo(str("screw reach check: jaw_bot=", jaw_bot, " -> desk bottom=", -desk_thickness - pad_th,
    " needs >= ", jaw_th + slot_h - desk_thickness - pad_th, " mm thread (M5x20 ok for defaults)"));
echo(str("BOM: M5x20 screw x2, M5 hex nut x2, pads (plate ", pad_th, "mm + screw tip felt)"));
echo("NOTE: 印刷前に背面/前面ポートの端からのmm位置を実測し、lip/下顎との干渉を確認すること");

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

// 机スロットの再カット: prof_round が最奥の凹角2箇所に作るフィレットを除去し、
// 角の立った天板でも Y=0(机エッジ基準面)まで着座できるようにする。
// 角には dogbone 逃げを入れて応力集中を緩和する。
module desk_slot_recut() {
    bar(-clamp_depth - 2, jaw_top, 0, 0);
    translate([0, 0]) circle(r = slot_relief_r);
    translate([0, jaw_top]) circle(r = slot_relief_r);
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
        desk_slot_recut();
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
    difference() {
        prof_round() union() {
            bar(-clamp_depth, 0, spine_th, plate_th);        // 机上プレート
            bar(-clamp_depth, jaw_bot, spine_th, jaw_top);   // 下顎
            bar(0, jaw_bot, spine_th, plate_th);             // 前柱 (机エッジ面)
        }
        desk_slot_recut();
    }
}

// tongue床 + スタンドオフリブ (幅 flange_x のフランジ)
// リブは細く痩せやすいので prof_round の対象外にする。
module tongue_profile() {
    prof_round()
        bar(0, tongue_bot, profile_y_end, seat_z);           // 床
    if (seat_rib_h > 0)
        for (f = [0.25, 0.75]) {
            y0 = dock_rear_y + dock_d * f - seat_rib_w / 2;
            bar(y0, seat_z - eps, y0 + seat_rib_w, seat_z + seat_rib_h);
        }
}

// 前後リップ (幅 lip_x のフランジ。ポート干渉回避のため tongue より短い)
module lips_profile() {
    prof_round() union() {
        bar(rear_lip_y, tongue_bot, rear_lip_y + lip_th, rear_lip_top);    // 後リップ
        bar(front_lip_y, tongue_bot, front_lip_y + lip_th, front_lip_top); // 前リップ
        bar(rear_lip_y, tongue_bot, profile_y_end, seat_z);  // 床との結合部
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

// ナットスライド溝 (下顎内部の水平チャネル、クランプ後端から差し込む)。
// 上面へは開口させず nut_skin のスキンを残す: 印刷時に天井が両端支持の
// 5mmブリッジになり、ナットの浮き上がりも拘束される。
module nut_slot() {
    w = nut_af + nut_clear;
    d = nut_th + nut_clear;
    y_end = screw_y + nut_ac / 2 + nut_clear;
    translate([screw_x - w / 2, -clamp_depth - 1, jaw_top - nut_skin - d])
        cube([w, y_end + clamp_depth + 1, d]);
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
            extrude_x(lip_x)       lips_profile();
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
