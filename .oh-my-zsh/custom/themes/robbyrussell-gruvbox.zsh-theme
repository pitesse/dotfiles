# Gruvbox-colored variant of Oh My Zsh's robbyrussell theme
PROMPT="%(?:%B%F{#b8bb26}%1{➜%}%f%b :%B%F{#fb4934}%1{➜%}%f%b ) %B%F{#fabd2f}%c%f%b"
PROMPT+=' $(git_prompt_info)'

ZSH_THEME_GIT_PROMPT_PREFIX="%F{#a89984}git:(%F{#fe8019}"
ZSH_THEME_GIT_PROMPT_SUFFIX="%f "
ZSH_THEME_GIT_PROMPT_DIRTY="%F{#a89984}) %F{#fb4934}%1{✗%}%f"
ZSH_THEME_GIT_PROMPT_CLEAN="%F{#a89984})%f"
