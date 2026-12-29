# ── ツールの初期化 ────────────────────────────
(( $+commands[mise] )) && eval "$(mise activate zsh)"
(( $+commands[starship] )) && eval "$(starship init zsh)"
(( $+commands[chezmoi] )) && source <(chezmoi completion zsh)
(( $+commands[jj] )) && source <(jj util completion zsh)
