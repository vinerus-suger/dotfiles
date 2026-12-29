# dotfiles

macOS、WSL2、Dev Container 向けの個人設定。[chezmoi](https://www.chezmoi.io/) で管理する。

## 管理する範囲

| 管理する | 管理しない |
|---|---|
| CLI ツールの導入（`Brewfile`） | GUI アプリ、フォント、ターミナルの設定 |
| zsh、starship、git、jj、lazygit の設定 | git と jj のユーザー情報（`~/.gitconfig` など） |
| デフォルトシェルの切り替え | 言語の版（各プロジェクトの `mise.toml` や uv） |
| 自作コマンド | 認証情報と秘密情報、エディタや AI ツールの本体 |

このマシンだけの設定は `~/.zshrc.local` と `~/.gitconfig` に書く。どちらも上書きしない。

## セットアップ

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply vinerus-suger
```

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

## 構成

```
.
├── home/                  # ホームディレクトリに適用されるもの（chezmoi のソース）
│   ├── .chezmoiscripts/   # 10: Homebrew / 20: パッケージ / 30: シェル / 40: 移行
│   ├── .chezmoitemplates/ # スクリプトの共通部品
│   ├── dot_zshrc          # zsh の入口
│   ├── dot_config/        # zsh、git、jj、lazygit、starship
│   └── dot_local/bin/     # 自作コマンド
├── scripts/               # 検査（CI と手元で同じものを使う）
├── Brewfile               # 導入するツール（一覧はこのファイルが正）
└── install.sh             # clone した場所から適用する
```

このリポジトリは公開している。秘密情報は入れない。
