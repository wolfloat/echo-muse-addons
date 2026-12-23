# echo-muse-addons

[echo-muse](https://github.com/nuitsjp/echo-muse)（Echo Show 5 第2世代で Muse を動かす Android アプリ）に機能を追加する**非公式パッチ**です。
echo-muse 本体は含みません。手元に clone した echo-muse にこのパッチを当ててビルドします。

> 本パッチは個人による非公式の改造です。echo-muse の作者、Meta、Amazon、SwitchBot、Home Assistant とは関係ありません。
> 改造した端末の利用は自己責任でお願いします。

## 追加される機能

| 機能 | Muse から使うコマンド | Muse への話しかけ例 |
| --- | --- | --- |
| SwitchBot（ハブ経由・クラウド API） | `switchbot.list_devices` / `switchbot.command` / `switchbot.status` | 「SwitchBot の機器を一覧して」「エアコンを 26 度の冷房でつけて」「テレビの音量を上げて」 |
| Home Assistant | `homeassistant.list` / `homeassistant.call` | 「Home Assistant の照明を一覧して」「リビングの電気を 50% にして」 |
| 画面オフ | `display.screen_off` / `display.screen_on` | 「画面を消して」 |
| 画面の自動オフ（最大 3 件、曜日指定可） | `display.add_off_schedule` / `display.remove_off_schedule` / `display.clear_off_schedules` / `display.screen_status` | 「毎晩 23 時から朝 7 時まで画面を消して」「平日の 13 時から 14 時も消して」「画面オフの予定を教えて」 |

- 待受画面の上のボタンが [画面オフ][夜間モード][設定] の並びになります（夜間モードと設定は右へ 1 つずれます）。
  - 自動オフの予定があると、画面オフボタンに小さな印が付きます。長押しすると予定の一覧を表示します。
  - 焼き付き防止で左右が入れ替わるとき、ボタンの列が画面からはみ出さないよう、ボタンの移動量を 442px → 374px に減らしています。
- 会話中に Muse へ「画面を消して」と頼むと、会話が終わったあとに画面が消えます。
- 画面オフ中も「Hey Muse」は聞き続けます。画面にさわるか、Muse と会話が始まると画面がつきます。
- 自動オフの予定は 3 件まで。曜日は「毎日」「平日」「土日」「月・水・金」のように指定できます（曜日は時間帯が始まる日）。
- 自動オフの時間帯に画面をつけた場合は、1 分さわらないと再び消えます。
- 画面オフは黒い画面＋最小の明るさで実現しています。バックライトがわずかに光ることがあります。

## 対応バージョン

| 項目 | 内容 |
| --- | --- |
| echo-muse | `f140e3a`（2026-12-23、muse-gadget-android v0.1.0）で動作確認 |
| 端末 | Echo Show 5 第2世代（cronos）+ LineageOS 18.1 |

echo-muse が更新されてパッチが当たらなくなった場合は、Issue でお知らせください。

## 当て方

echo-muse のビルド環境（JDK、Android SDK、adb）が整っている前提です。コマンドは Windows の PowerShell で実行します。

```powershell
git clone https://github.com/nuitsjp/echo-muse.git
git clone https://github.com/wolfloat/echo-muse-addons.git

cd echo-muse-addons
powershell -ExecutionPolicy Bypass -File .\scripts\apply.ps1 -EchoMuse ..\echo-muse -Build -Install
```

`scripts/apply.ps1` は、echo-muse の今のコミットから `echo-muse-addons` ブランチを作ってパッチを当て、`-Build` でビルド（テストも実行）、`-Install` で adb インストールまで行います。echo-muse に未コミットの変更があるときは何もせずに止まります。

動作確認済みのコミットに当てたい場合は、先に echo-muse で `git checkout f140e3a` してから実行してください。

手で当てる場合：

```powershell
cd echo-muse
git switch -c echo-muse-addons
git am --3way ..\echo-muse-addons\patches\0001-echo-muse-addons.patch
.\gradlew.bat testDebugUnitTest assembleDebug
adb install -r app\build\outputs\apk\debug\app-debug.apk
```

`git am` は自分の名前でコミットを作ります（`git config user.name` などの設定が必要）。コミットを作りたくない場合は `git apply --3way` を使ってください。

**インストール後、Muse アプリでいったんペアリングを解除して、もう一度ペアリングしてください。**
Muse に登録されるコマンド一覧が変わるため、再ペアリングしないと新しいコマンドが使えないことがあります。

## 設定

トークンなどは APK に含めず、PC から adb で Echo に送ります。Echo 内ではアプリ専用の領域に保存されます。

### SwitchBot

1. SwitchBot アプリ →「プロフィール」→「設定」→「アプリバージョン」を 10 回タップ →「開発者向けオプション」で、トークンとクライアントシークレットを確認します。
2. パッチを当てた echo-muse のフォルダで実行します。

```powershell
powershell -ExecutionPolicy Bypass -File scripts\set-switchbot.ps1 <トークン> <シークレット>
```

赤外線リモコンの、API の標準コマンドにないボタン（例：地デジ切替）は、SwitchBot アプリでカスタムボタンとして学習させると、ボタン名で押せる場合があります（SwitchBot API の仕様では DIY リモコン向けの機能です）。

### Home Assistant

1. Home Assistant のプロフィール画面で「長期アクセストークン」を作成します。
2. パッチを当てた echo-muse のフォルダで実行します。トークンは画面の指示に従って入力します（コマンド履歴に残りません）。

```powershell
powershell -ExecutionPolicy Bypass -File scripts\set-homeassistant.ps1 http://192.168.x.x:8123
```

- `http://` が使えるのは、ローカルネットワークのアドレス（`192.168.*` `10.*` `172.16-31.*`、`*.local`、`*.lan` など）だけです。それ以外は `https://` が必要です。
- 操作できるのは `light` `switch` `remote` `media_player` のエンティティだけです。

### 設定のあと

Echo を再起動するか、Echo Muse を開き直してください。

## adb からの操作（動作確認用）

```powershell
adb shell am broadcast -a jp.nuits.echomuse.ACTION_SCREEN_OFF -n jp.nuits.echomuse/.service.AdminCommandReceiver
adb shell am broadcast -a jp.nuits.echomuse.ACTION_SCREEN_ON  -n jp.nuits.echomuse/.service.AdminCommandReceiver
adb shell am broadcast -a jp.nuits.echomuse.ACTION_ADD_SCREEN_SCHEDULE -n jp.nuits.echomuse/.service.AdminCommandReceiver --es start 23:00 --es end 07:00 --es days daily
adb shell am broadcast -a jp.nuits.echomuse.ACTION_REMOVE_SCREEN_SCHEDULE -n jp.nuits.echomuse/.service.AdminCommandReceiver --es number 1
adb shell am broadcast -a jp.nuits.echomuse.ACTION_CLEAR_SCREEN_SCHEDULE -n jp.nuits.echomuse/.service.AdminCommandReceiver
adb shell am broadcast -a jp.nuits.echomuse.ACTION_CLEAR_SWITCHBOT -n jp.nuits.echomuse/.service.AdminCommandReceiver
adb shell am broadcast -a jp.nuits.echomuse.ACTION_CLEAR_HOMEASSISTANT -n jp.nuits.echomuse/.service.AdminCommandReceiver
```

## パッチの中身

追加機能はすべて新しいファイルにまとめ、echo-muse の元のファイルは `// echo-muse-addons` の印を付けた数行だけを変更しています。
コマンドは muse-gadget-android の `Command` API で登録し、ペアリングの確認は echo-muse 本体と同じ仕組みを使います。通信には Android 標準の `HttpURLConnection` を使い、依存ライブラリは追加していません。

**新しく追加するファイル**

- `app/src/main/java/jp/nuits/echomuse/ext/`（`EchoMuseExtensions.kt` ほか、SwitchBot・Home Assistant・画面オフの実装）
- `app/src/main/res/drawable/ic_screen_off.xml`
- `app/src/test/java/jp/nuits/echomuse/ext/EchoMuseExtensionsTest.kt`
- `scripts/set-switchbot.ps1`、`scripts/set-homeassistant.ps1`

**変更する echo-muse のファイル**（いずれも MIT License の部分）

| ファイル | 変更内容 |
| --- | --- |
| `app/src/main/java/jp/nuits/echomuse/service/EchoMuseService.kt` | 追加コマンドの登録・実行、adb 設定の受け付け、初期化の呼び出し |
| `app/src/test/java/jp/nuits/echomuse/service/DeviceControlsTest.kt` | 登録されるコマンド一覧の期待値に追加コマンドを含める |
| `app/src/main/java/jp/nuits/echomuse/ui/MainActivity.kt` | 画面オフボタンの追加（焼き付き防止の動きでは夜間モードボタンと一緒に動く）と、夜間モード・設定ボタンの位置変更、黒画面、タッチで画面をつける処理 |
| `app/src/main/java/jp/nuits/echomuse/ui/StandbyMotion.kt` | 焼き付き防止の動きで、上のボタン列の移動量を 442px → 374px に変更 |
| `app/src/main/AndroidManifest.xml` | `android:usesCleartextTraffic="true"`（ローカルの Home Assistant に http で接続するため。http を許すのはアプリ側でローカルアドレスに限定） |

Muse との通信部分（muse-gadget-android）は変更していません。

## セキュリティ

- 追加したコマンドは、ペアリングしている本人の Muse からの呼び出しだけを受け付けます。
- SwitchBot・Home Assistant のトークンは Echo 内のアプリ専用領域に保存されます。adb で端末にアクセスできる人は読み出せる点に注意してください。
- Muse は、あなたの指示に応じて家電を操作します。危険のある機器（暖房器具など）をつなぐ場合は注意してください。

## ライセンス

このリポジトリ（パッチとスクリプト）は [MIT License](LICENSE) です。

パッチを当てた後のアプリには、echo-muse 本体のライセンス（MIT License、Copyright (c) 2026 Atsushi Nakamura）と、同梱されているサードパーティのライセンス（echo-muse の `THIRD_PARTY_NOTICES.md` を参照）がそのまま適用されます。ビルドしたアプリを配布する場合は、それらの表示も一緒に配布してください。

## 謝辞

[echo-muse](https://github.com/nuitsjp/echo-muse) を公開し、追加機能の公開を快諾してくださったAtsushi Nakamura さん（@nuits_jp）に感謝します。
