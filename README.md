# dotfiles

macOS、WSL2、Dev Container 向けの個人設定。[chezmoi](https://www.chezmoi.io/) で管理する。

## 管理する範囲

| 管理する | 管理しない |
|---|---|
| CLI ツール（mise、最新版）と土台のパッケージ（apt / Mac は brew） | GUI アプリ、フォント、ターミナルの設定 |
| zsh、starship、git、jj、lazygit の設定 | git と jj のユーザー情報（`~/.gitconfig` など） |
| デフォルトシェルの切り替え | 言語の版（各プロジェクトの `mise.toml` や uv） |
| 自作コマンド | 認証情報と秘密情報、エディタや AI ツールの本体 |

このマシンだけの設定は `~/.zshrc.local`、`~/.gitconfig`、`~/.config/jj/config.toml` に書く。いずれも上書きしない。
`mise use -g` は管理しているファイルを書き換えるので、ツールは下の手順で追加する。

## セットアップ

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply vinerus-suger
```

Linux が基本で、Mac にも対応する。Linux は Ubuntu 22.04 以降を想定し、`sudo` を使う。

既存の `~/.zshrc` と `~/.zprofile` は上書きされるので、必要な内容は先に `~/.zshrc.local` へ移す。
実行後にユーザー情報を設定する。

```bash
git config --global user.name  "Your Name"
git config --global user.email "you@example.com"
jj config set --user user.name  "Your Name"
jj config set --user user.email "you@example.com"
```

Dev Container では `postCreateCommand` でセットアップの 1 行目を実行する。
アイコンの表示には、ターミナル側に [Nerd Font](https://www.nerdfonts.com/) が必要。

## 日常の使い方

| コマンド | 内容 |
|---|---|
| `czu` | リポジトリを取得して適用 |
| `czd` / `cza` | 差分の確認 / 適用 |
| `cd <語>` / `cdi` | 履歴から移動 / 選んで移動 |
| `Ctrl+R` / `Ctrl+T` | 履歴検索 / ファイル検索 |
| `lg` / `lj` / `ld` | lazygit / jjui / lazydocker |
| `dotfiles-doctor` | 導入状況の確認 |
| `git sweep` | マージ済みのローカルブランチを削除 |

## ツールの追加と更新

- CLI ツール: `home/dot_config/mise/config.toml.tmpl`
- 土台（mise にないもの）: `packages/apt.txt` と `Brewfile`
- ツールの更新: `mise upgrade`（土台は `sudo apt upgrade`、Mac は `brew upgrade`）

## 構成

```
.
├── home/                  # ホームディレクトリに適用されるもの（chezmoi のソース）
│   ├── .chezmoiscripts/   # 10: Homebrew(Mac) / 20: 土台 / 25: mise / 30: シェル / 40: 移行
│   ├── .chezmoitemplates/ # スクリプトの共通部品
│   ├── dot_zshrc          # zsh の入口
│   ├── dot_config/        # zsh、git、jj、lazygit、starship
│   └── dot_local/bin/     # 自作コマンド
├── scripts/               # 検査（CI と手元で同じものを使う）
├── packages/apt.txt       # Linux の土台
├── Brewfile               # Mac の土台
└── install.sh             # clone した場所から適用する
```

このリポジトリは公開している。秘密情報は入れない。
