# GMornUI

## Overview

釦の状態色と決定音、画面とモーダルの入力範囲、初期焦点、Xキャンセル、閉じたあとの焦点復帰を一元管理するGodotアドオン。
モーダルを登録するだけで、表示中は最前面以外のControlをマウス・タッチ・方向入力から遮断する。

## Requirements

- 釦・長押し・一覧カーソルだけならプラグインを有効にせず、台本を直接使える。GMornUI の自動読み込みも GMornInput も不要。
- 焦点サービスを使う場合は GMornInput を `addons/gmorn_input` に置く。`verify.sh` は釦を単独で検査したあと、隣の `gmorn_input` を一時プロジェクトへコピーして焦点を検査する。別の場所に置いた場合は `GMORN_INPUT_DIR` で指定する。

- Godot 4.5以降（4.7で確認）
- `ui_up` / `ui_down` / `ui_left` / `ui_right` / `ui_accept` / `ui_cancel` を見る。割り当ては GMornInput が決める。
- 0.5.0 で操作案内（`gmorn_input_glyph.gd`・`gmorn_input_glyph_icon.gd`・`gmorn_input_hint_label.gd`）を GMornInput へ移した。使っている作品は、パスの `addons/gmorn_ui/` を `addons/gmorn_input/` に変える。`gmorn_input_device.gd` は無くした。`source(event)` は `GMornInput.source_for_event(event)`、`add_pad_action()` は `GMornInput.add_pad_button()` を使う。
- 0.6.0 で押し続けの間隔の設定を `gmorn_ui/navigation_repeat_*` から `gmorn_input/repeat_*` へ移した。

## Features

- 画面を開いたとき、指定した最初のControlへ焦点を置く。
- モーダルを開いたときだけ中へ焦点を移し、閉じたら開く前のControlへ戻す（画面を登録していなくても戻す）。
- 焦点の持ち主が作り直し・非表示・削除で消えたら、同じパスの作り直されたControl（無効の釦でも位置を保つ）、それも無ければ近い祖先の中の押せる先頭へ戻す。モーダルの裏で消えた焦点は閉じたときに同じ方法で戻す。`release_focus()` で意図して外した焦点（持ち主がまだ見えている）は戻さない。
- `GMornUIModal` を子に置くだけで、その Control をモーダルにできる（CanvasGroup のようにシーンで決める）。
- モーダル表示中は、暗幕の大きさや描画順に依存せず、背面のControlをマウス・タッチ・方向入力から遮断する。
- モーダルが重なっても最前面だけを操作でき、キャンセルも最前面だけへ渡す。
- 表示中に背面へ追加されたControlも自動で遮断し、閉じたら各Controlの元の入力設定へ戻す。
- ボタンのキーボード焦点は、共通 `.tres` の背景色と文字色へ反転し、Godot標準の白いfocus枠を重ねない。個別指定のfocus表示は維持する。
- 動的に作った一覧やキャラカードへ、同じ入口から焦点を置ける。
- 方向入力の行き先を中心の位置で決め、同じ行（上下なら同じ列）を優先する。矩形の端で比べる Godot の位置探しのように、数 px はみ出しただけの斜めの釦へ飛ばない。上下で行き先が無いときは画面上の読み順で折り返すので、どの配置でも全操作を辿れる。滑り棒・文字入力・一覧の矢印はその部品に任せる。
- 方向を押し続けたときは、`gmorn_input/repeat_delay` 秒待ってから `gmorn_input/repeat_interval` 秒ごとに送る（既定 0.4 / 0.12）。スティックは倒している間ずっと入力が届くので、間引かないと一瞬で端まで進む。鍵盤の繰り返しも OS の速さではなくこの間隔にそろえる。
- キャンセルの1回目で「戻る」「閉じる」の釦へ焦点を移し、もう一度で決定する（`cancel_button` / `focus_or_press()`）。
- 焦点が無いときの決定／キャンセルを、画面全体の代替操作へ渡せる。
- 文字の大きさを名前で揃える（`GMornFontSize`。{名前: 大きさ} の組を `project.godot` に好きな数だけ）。

## GMornButton から移る

1. 旧プラグインを無効にし、Editor を閉じる。`addons/gmorn_button` を外して `addons/gmorn_ui` を導入する。台本とシェーダーの UID を引き継いでいるので両方を置かない。
2. `.gd`・`.tscn`・`.tres` の読み込み先 `res://addons/gmorn_button/` を `res://addons/gmorn_ui/` に変える。`gmorn_hold_press.gd` も対象。設定名 `gmorn_button/*`、決定音の組 `morn_ui_submit_audio`、印 `gmorn_button_silhouette` は変えない。
3. 拍動させる場合だけ GMornBeat を導入し、釦の直下の Node に同部品の `gmorn_beat_parent_scaler.gd` を付ける。`beat_scale_enabled` は削除し、継承先で止める場合は子の `enabled` をオフにする。直接 `pulse()` を呼ぶ場合も呼び先は子にする。
4. Editor を開き直す。焦点サービスを使う場合は GMornInput を用意して GMornUI プラグインを有効にする。「ノードを追加」に GMornButton が出る。釦だけなら `BaseButton` の派生ノードに `gmorn_button.gd` を付ければよい。

## Usage

### 1. 取り込む

アドオン一式を `addons/gmorn_ui` へ置き、Godotの「プロジェクト設定 → プラグイン」から `GMornUI` を有効にする。自動読み込みへ `GMornUI` が登録される。

リポジトリ直下に `project.godot` は置かない。別のGodotプロジェクトと判定され、submoduleとして取り込んだとき書き出しから除外されるためである。

### 2. 通常画面を登録する

```gdscript
func _ready() -> void:
    GMornUI.register_screen(self, $Menu/Start, _cancel, _advance)
```

初期焦点を置きたくない画面では第2引数を `null` にする。方向入力が来たときだけ、押せる先頭へ焦点が入る。

登録済み画面と、あとからSceneTreeへ追加したButtonは、focus表示を個別指定していない場合だけ `button_focus_theme.tres` の背景色・枠色・文字色へ切り替わる。色はこの `.tres` の1か所で変更でき、角丸と余白は各Buttonのnormalから引き継ぐ。白い枠を上から重ねるだけの表示には戻さない。

Buttonではない独自Controlを操作に使う場合も、`make_button_focus_style()` と `button_focus_text_color()` で同じ色を利用できる。

### 3. モーダルを登録する

```gdscript
func _ready() -> void:
    GMornUI.register_modal(self, $Panel/Close, _close)
```

表示／非表示を監視するため、`visible = true` と `visible = false` だけで焦点の移動と復帰が働く。Xで閉じてはいけない画面はキャンセルを省略する。

入力遮断用の透明パネルや、背面ボタンごとの `disabled` 切り替えは不要である。最前面モーダルの子孫だけが入力可能になり、閉じると開く前の `mouse_behavior_recursive` / `focus_behavior_recursive` が復元される。この2プロパティはモーダル表示中だけGMornUIが管理する。

### 3b. シーンに置くだけでモーダルにする（GMornUIModal）

「ノードを追加」から `GMornUIModal` を、モーダルにしたい Control の子に置く。Unity の CanvasGroup で背面を止めるのと同じ使い方で、コードは要らない。

- `initial`: 開いたときに焦点を置く Control。空なら中の押せる先頭。
- `cancel_button`: `ui_cancel` で選ぶ「閉じる」の釦。1回目で焦点が移り、もう一度で押される。
- `cancelled`: `cancel_button` が無いか押せないときに `ui_cancel` で届く。どちらも指定しなければ `ui_cancel` は背面の処理へ流れる。

画面（`register_screen()`）を登録していない作品でも、閉じたら開く前の焦点へ戻る。

### 3c. キャンセルで戻る釦を選ぶ

誤って閉じないよう、1回目は戻る釦へ焦点を移すだけにし、焦点がある状態でもう一度押すと決定する。

- モーダル: `GMornUIModal` の `cancel_button` を選ぶ。コードなら `register_modal(self, initial, Callable(), $Back)`。
- 画面: `register_screen(self, initial, Callable(), Callable(), $Back)`。
- 登録していない画面: 作品の入力処理から `GMornUI.focus_or_press($Back)` を呼ぶ。受けたら true。
- `nav_cancel` に入れたキーは、X のような文字キーも含めて自動でこの動きになる（文字入力欄では文字を優先する）。
- ほかの操作でも取り消したいとき: `GMornUI.request_cancel()` を呼ぶ。

すでに戻る釦に焦点があれば、1回で決定する。焦点を持たない釦と `mouse_only` の作品では、選んだことを示せないので1回で決定する。

- すでに押してよいと判定した釦は `GMornUI.press_button(button)` で決定できる。`button_down`、`button_up`、`pressed` の順に通知する。二段階の戻る操作は `focus_or_press()` を使う。

### 4. 動的な一覧へ焦点を置く

```gdscript
GMornUI.focus_first($CommandList)
```

`refresh_focus_chain()` は互換のために残しているが、もう配線はしない（呼ばなくてよい）。方向入力の行き先は `GMornUI.find_neighbor(control, side)` で引ける（検査で辿れるかを見るときに使う）。特定の隣へ行かせたいときだけ、釦の `focus_neighbor_*` に書く。

### 5. 文字の大きさを名前で揃える

大きさを画面ごとに数字で置くと、同じ役目の字が 44 と 46 のように少しずつ違ってくる。
作品ごとに {名前: 大きさ} の組を好きな数だけ登録し、ノード側は名前を選ぶだけにする。

1. `project.godot` の `gmorn_ui/font_sizes`（辞書）に組を書く（プロジェクト設定 → Gmorn Ui → Font Sizes でも編集できる）
2. 「ノードを追加」から `GMornFontSize` を、揃えたい Label / Button / RichTextLabel の子に置く
3. インスペクターの `preset` プルダウンから名前を選ぶ。エディタでもその場で大きさが変わる

```ini
[gmorn_ui]

font_sizes={
"body": 44,
"caption": 28,
"heading": 56
}
```

無い名前を選ぶと当てずに警告を出す（黙って別の大きさにならない）。
`GMornFontSize.size_of("body")` / `names()` で数や一覧を引ける。既定は `{"body": 16, "heading": 28}`。

### 6. 単独で確かめる

```sh
./verify.sh
```

一時の最小プロジェクトへアドオンを写し、背面クリックの遮断、動的追加、多重モーダル、焦点復帰を確かめる。

### 焦点を使わない一覧

`gmorn_list_cursor.gd` に前後の操作（`tick(delta)` と `reset()` を持つ GMornInput の gmorn_action_repeat など）を渡して作る。開くときに `reset(index)`、毎コマ `poll(delta, count, on_move, reselect)`。上下を消費したら true。端で動かないときも反応を出すなら reselect を指定する。コールバックの引数は変更前後の番号。

## 釦

### 土台の `.tscn` を1つ作る

釦の見た目は作品ごとに何種類かある。土台を1つ作って、そこから継承したほうが後で楽になる。

```
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://addons/gmorn_ui/gmorn_button.gd" id="1_script"]

[node name="MyButton" type="TextureButton"]
action_mode = 0
script = ExtResource("1_script")
```

`type` は `BaseButton` を継ぐものなら何でもよい（`TextureButton` / `Button` / `TouchScreenButton` 以外の派生）。

### 色を決める

色の組を `.tres` で作る（ファイルシステムで右クリック →「新規リソース」→ `Resource` を選び、台本に `gmorn_button_colors.gd` を指す）。

| 項目 | 何の色か | 既定 |
| --- | --- | --- |
| `normal_color` | 焦点が無く、押せる | 白 |
| `focused_color` | 焦点がある・指が乗っている・押している | 白 |
| `disabled_tint` | 押せないときに上の2色へ掛ける差分 | `Color(0.65, 0.65, 0.65)` |
| `split_focus` | 焦点の色を背景と中身で塗り分けるか | `false` |
| `focused_background_color` | 塗り分けるときの背景 | 白 |
| `focused_content_color` | 塗り分けるときの文字・アイコン | 白 |

`focused_color` は文字にも掛かるので、濃い色にすると文字が読みにくい。`split_focus` を入れると、背景は濃い色、文字は白のように分けられる。塗るのは暗い色の `Label` と、暗く塗った `TextureRect` だけで、色付きの絵や白い文字はそのまま残す。絵そのものが黒いアイコンには `metadata/gmorn_button_silhouette = true` を付ける。`background_style` の無い釦と、釦に独自の材質が付いているものは塗り分けず、`focused_color` を全体へ掛ける。塗り分けている最中かは `accented` で読める。

押せないときは色を置き換えず、差分を掛ける。押せない釦にもパッドの焦点は来るので、置き換えると焦点の有無が見えなくなる。押下を別の色にする項目は持たない。組を作るたびに埋める欄が増えるわりに、焦点と押下で色を分けたい釦がまだ無い。

作品の既定の組を `project.godot` に書く。釦はふつう何も指さず、これを使う。

```
[gmorn_button]

default_colors="res://ui/button_colors/standard.tres"
```

違う色が要る釦だけ、釦の `colors` に別の組を指す。組を増やすのは意味が違うときだけにする。色の微調整ごとに組を作ると、作品の色を変えるときに組を全部開いて直すことになる。焦点で色を変えたくない釦（子の文字に色が乗ると困る見えない釦など）は、`focused_color` を `normal_color` と同じにした組を指す。

`default_colors` を書いていない作品は、以前の5色の設定をそのまま使う。

| 項目 | プロジェクト設定 | 既定 |
| --- | --- | --- |
| 既定の組 | `gmorn_button/default_colors` | なし |
| 通常（組なし） | `gmorn_button/normal_color` | 白 |
| 指乗せ・焦点（組なし） | `gmorn_button/highlighted_color` | `Color(0.8, 0.8, 0.8)` |
| 押下（組なし） | `gmorn_button/pressed_color` | `Color(0.65, 0.65, 0.65)` |
| 押せない（組なし） | `gmorn_button/disabled_color` | `Color(0.65, 0.65, 0.65)` |
| 押せない＋指乗せ（組なし） | `gmorn_button/disabled_highlighted_color` | `Color(0.5, 0.5, 0.5)` |
| 決定音の組 | `gmorn_button/submit_audio_group` | `morn_ui_submit_audio` |

5色は `"#ff00ff"` のような文字でも受ける。

### 決定音を鳴らす

鳴らす `AudioStreamPlayer` を組に入れる。釦側の設定は要らない。

```
[node name="SubmitSe" type="AudioStreamPlayer" parent="."]
stream = ExtResource("submit_se")
groups = ["morn_ui_submit_audio"]
```

### 釦ごとに変える

| 項目 | 何を決めるか | 既定 |
| --- | --- | --- |
| `colors` | 色の組。`null` なら作品の既定の組 | `null` |
| `background_style` | 背景の描き方。`null` なら見えない釦 | `null` |
| `play_submit_sound` | 押下で鳴らすか | `true` |


### その他の口

| 呼び出し | 何をするか |
| --- | --- |
| `GMornButton.settings()` | いま効いている設定 |
| `GMornButton.reload_settings()` | 設定を読み直させる。色を実行中に変えたときに使う |
| `GMornButton.tint_color(colors, highlighted, pressed, disabled)` | 組（`null` なら既定）から状態の色を引く。`BaseButton` を継げない自前の部品にも釦と同じ色を出させるときに使う |
| `GMornButton.set_focus_tint_enabled(bool)` | 焦点の色を出すかどうかを、画面のすべての釦へ一度に効かせる（既定は出す） |

焦点の色は手元機や鍵盤で選ぶ人には要るが、起動時に最初の釦へ焦点を置く作りだとマウス操作では誰も触っていない釦に色が付く。作品側で「最後に触ったのが手元機か鍵盤なら出す、マウスなら出さない」のように切り替える。指乗せの色はこの切り替えと無関係に出る。

## 長押し

`gmorn_hold_press.gd` を preload して、秒数を渡して生成する。押し始めに
`begin(get_tree())`、途中で離したときや操作を無効にしたときは `cancel()`。
押したまま指定時間に達すると `held` が一度だけ届く。`progress()` は 0〜1。
押している途中の `begin()` は計時をやり直さない。

## License

Unlicense（パブリックドメイン）。
