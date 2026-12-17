# Melvor Idle 2 日本語パッチ

Windows版Steamの Melvor Idle 2 を日本語で遊ぶための、有志による非公式パッチです。メニュー、ガイド、スキル、戦闘、アイテム、クエストなどを翻訳しています。一部の表示には英語が残っています。

対応するゲームのバージョンは `v0.11.9-alpha.1`（Steam buildid `27435141`）です。

> [!IMPORTANT]
> 導入する前に、[注意事項](#注意事項)を読んでください。

## ダウンロード

[GitHub Releases](https://github.com/umed0025/melvor-idle-2-japanese-translation/releases) の `Assets` から、`Melvor-Idle-2-Japanese-v<ゲームのバージョン>-<buildid>-<連番>.zip` をダウンロードしてください。

ゲームのバージョンは、タイトル画面の上部に表示されます。ZIP名のバージョンが同じものを選んでください。同じものがない場合は、対応版の公開をお待ちください。

## 導入・更新

1. ゲームを終了し、Steamのライブラリでゲームを右クリックして、`管理` → `ローカルファイルを閲覧` でゲームフォルダを開きます。
2. `Melvor2.exe` の隣に `override.cfg` がある場合は、メモ帳で開いて中身を見てください。
   - `; BEGIN codex-melvor-ja` から `; END codex-melvor-ja` までしか書かれていなければ、このパッチの設定です。そのまま次の手順に進んでください。
   - ほかの設定も書かれている場合は、上書きすると消えます。Modの設定なら、そのModを解除してから、このパッチを導入してください。
3. ZIPを展開し、`Mods`、`override.cfg`、`icudt_godot.dat`、`Remove-Japanese.cmd` を `Melvor2.exe` の隣にコピーします。同じ名前のファイルは上書きしてください。
4. Steamからゲームを起動し、`Settings` → `Language` → `Japanese` を選びます。

英語に戻す時は、ゲーム内の `設定` → `言語` で切り替えてください。

## 解除

ゲームを終了し、`Melvor2.exe` の隣の `Remove-Japanese.cmd` を実行してください。

- **自動で削除されるもの**: `Mods/melvor2-japanese` フォルダと、`override.cfg` に書かれたこのパッチの設定、`icudt_godot.dat` です。`override.cfg` にほかの設定がなければ、ファイルごと削除されます。`icudt_godot.dat` は、このパッチが入れたものと内容が違う場合は削除されません。
- **自分で削除するもの**: `Remove-Japanese.cmd` です。`README-Japanese.md` をゲームフォルダに置いた場合は、それも削除してください。

### Remove-Japanese.cmd を使わずに解除する場合

1. ゲームを終了します。
2. `override.cfg` をメモ帳で開き、`; BEGIN codex-melvor-ja` から `; END codex-melvor-ja` までを削除して保存します。ほかに何も書かれていなければ、`override.cfg` をファイルごと削除します。
3. `Mods/melvor2-japanese` フォルダと、`icudt_godot.dat`、`Remove-Japanese.cmd` を削除します。

## パッチの構成

| ファイル | 役割 |
| --- | --- |
| `override.cfg` | 日本語訳と補正スクリプトをゲームに読み込ませる設定 |
| `Mods/melvor2-japanese/ja.po` | 日本語訳 |
| `Mods/melvor2-japanese/` の `.gd` と `.json` | 補正スクリプトと、そのデータ。訳だけでは日本語にならない表示や、文字の折り返しを直す |
| `Mods/melvor2-japanese/` の `NotoSansJP-*` | 日本語フォント Noto Sans JP と、そのライセンス |
| `icudt_godot.dat`、`Mods/melvor2-japanese/ICU-LICENSE.txt` | 日本語の改行位置を決めるデータ（ICU）と、そのライセンス。「。」などが行の先頭に来ないように改行する |
| `Remove-Japanese.cmd`、`Mods/melvor2-japanese/Remove-Japanese.ps1` | パッチを解除するスクリプト |

補正スクリプトが変えるのは、画面の表示だけです。ゲーム本体（EXE・DLL）やセーブデータは書き換えません。外部との通信もしません。

ゲームのbuildidが対応するものと違う場合、日本語訳は使えますが、表示の補正は行われません。

ゲーム本体、公式の言語ファイル、ゲームに入っているフォントは含みません。同梱の Noto Sans JP には [SIL Open Font License 1.1](https://openfontlicense.org/) が適用されます。`icudt_godot.dat` は [ICU](https://icu.unicode.org/) 78.3 の公式のソースから作ったデータで、[Unicode License V3](https://www.unicode.org/license.txt) が適用されます。

## 注意事項

- **非公式**: 開発元の Games by Malcs、販売元の Jagex、Valve（Steam）の公認は受けていません。各社のサポートも受けられません。
- **無保証**: 動作は保証しません。自己責任でお使いください。
- **ほかのModとの併用**: サポートしていません。ゲームフォルダの `override.cfg` を使うMod（Nexus Mods の Localization Pack、Melvor Mod Loader など）とは、同時に使えません。
- **不具合の報告**: 翻訳の誤りや、導入後に起きた不具合は、配布ページの `Issues` に報告してください。パッチを解除しても起きる不具合は、ゲーム本体の不具合として開発元に報告してください。
- **権利と利用条件**: ゲーム本体、原文、商標の権利は、各権利者にあります。ゲームとSteamの利用規約に従ってください。
- **再配布と紹介**: パッチや訳文の再配布と販売はご遠慮ください。同梱の Noto Sans JP と `icudt_godot.dat` は、それぞれのライセンスに従って利用できます。紹介する時は、配布ページへのリンクを使ってください。権利者から要請があれば、配布を停止する場合があります。
- **生成AIの利用**: 翻訳の作成、用語の確認、補正スクリプトの開発に、生成AI（Codex、Claude）を使っています。誤訳が残っている場合があります。
