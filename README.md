# dotfiles

macOS、WSL2、Dev Container 向けの設定。[chezmoi](https://www.chezmoi.io/) で管理する。

## セットアップ

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply vinerus-suger
```

Homebrew の導入、パッケージの導入、zsh への切り替え、設定の配置まで行う。
既存の `~/.zshrc` は上書きされるので、必要な内容は先に `~/.zshrc.local` へ移す。

実行後に、ユーザー情報を設定する。

```bash
git config --global user.name  "Your Name"
git config --global user.email "you@example.com"
jj config set --user user.name  "Your Name"
jj config set --user user.email "you@example.com"
```

Dev Container では、`postCreateCommand` で上の 1 行目を実行する。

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

このマシンだけの設定は `~/.zshrc.local` に書く。

## 構成

```
.
├── home/                  # ホームディレクトリに適用されるもの（chezmoi のソース）
│   ├── .chezmoiscripts/   # 適用時に実行するスクリプト
│   ├── .chezmoitemplates/ # スクリプトの共通部品
│   ├── dot_zshrc          # zsh の入口
│   ├── dot_config/        # zsh、git、jj、lazygit、mise
│   └── dot_local/bin/     # 自作コマンド
├── scripts/               # 検査用（CI と手元で同じものを使う）
├── Brewfile               # 導入するツール（一覧はこのファイルが正）
└── install.sh             # clone した場所から適用する
```

starship の設定は、`starship preset gruvbox-rainbow` で生成する。
Python は uv で管理し、言語の版を固定したいプロジェクトには `mise.toml` を置く。

このリポジトリは公開している。秘密情報は入れない。
