# AkironZsh

基于 [zimfw](https://github.com/zimfw/zimfw) 框架构建的个人 zsh 使用环境，集成自定义 prompt 主题、Git 增强命令、Nix/NixOS 集成、fzf 生态等丰富功能模块，让终端使用更加高效顺手。

## 功能模块

| 模块          | 说明                                                                                                |
| ------------- | --------------------------------------------------------------------------------------------------- |
| **akzsh**     | 核心模块，配置补全系统、历史记录管理、终端按键绑定、grep 优化、目录跳转、自动恢复目录等基础功能     |
| **asciiship** | 终端提示符主题模块，支持 `compact`（紧凑）和 `segments`（分段）两种风格，集成 git 状态显示          |
| **dev**       | 开发工具快捷别名模块（`nvim`、`npm`、`pnpm`、`yarn`）                                               |
| **extract**   | 文件解压缩模块，支持 `tar.gz`、`zip`、`rar`、`7z`、`deb` 等 20+ 种压缩格式的一键解压                |
| **fzf**       | 基于 fzf 的命令行模糊搜索模块，提供智能补全、文件预览、图片预览（`chafa` / `ueberzugpp`）与历史搜索 |
| **git**       | Git 增强模块，提供约 80 个常用 git 命令别名（统一 `g` 前缀命名），以及彩色 git log 输出             |
| **nix**       | Nix/NixOS 集成模块，提供 `nixos-rebuild`、`home-manager`、垃圾回收、包搜索等快捷命令                |
| **sudo**      | 快捷 sudo 模块，按 `Esc` 两次自动在命令前添加 `sudo` 前缀                                           |

此外还整合了以下社区插件：

| 插件                                                                            | 说明                   |
| ------------------------------------------------------------------------------- | ---------------------- |
| [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)         | 基于历史的命令自动建议 |
| [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) | 命令行语法高亮         |
| [fzf-tab](https://github.com/Aloxaf/fzf-tab)                                    | 使用 fzf 增强 Tab 补全 |
| [z.lua](https://github.com/skywind3000/z.lua)                                   | 基于频率的智能目录跳转 |

## 目录结构

```
.
├── init.zsh              # 入口脚本，初始化 zimfw 并加载配置
├── LICENSE
├── modules
│   ├── akzsh             # 核心功能模块
│   │   ├── init.zsh         #   模块入口
│   │   ├── aliases.zsh      #   命令别名与小工具函数
│   │   ├── completion.zsh   #   补全系统配置
│   │   ├── directories.zsh  #   目录操作别名
│   │   ├── grep.zsh         #   grep 配置
│   │   ├── history.zsh      #   历史记录配置
│   │   ├── key-bindings.zsh #   按键绑定
│   │   ├── lastdir.zsh      #   自动恢复上次目录
│   │   └── options.zsh      #   Shell 基础选项与配色
│   ├── asciiship         # 提示符主题模块
│   │   └── init.zsh
│   ├── dev               # 开发工具别名模块
│   │   └── init.zsh
│   ├── extract           # 解压缩模块
│   │   ├── init.zsh
│   │   └── functions/_extract
│   ├── fzf               # fzf 集成模块
│   │   ├── init.zsh
│   │   ├── file-preview.zsh
│   │   └── img-preview.zsh
│   ├── git               # Git 增强模块
│   │   └── init.zsh
│   ├── nix               # Nix 集成模块
│   │   ├── init.zsh
│   │   └── functions/{_nx,_nxrun}
│   └── sudo              # sudo 快捷模块
│       └── init.zsh
├── README.md
└── zimrc                 # zimfw 模块加载配置
```

## 环境依赖

### 必需依赖

| 依赖     | 说明                                            |
| -------- | ----------------------------------------------- |
| **zsh**  | 默认 Shell，框架运行的基础                      |
| **curl** | 用于下载 zimfw 插件管理器                       |
| **git**  | 版本控制工具，同时也是 zimfw 插件管理的必备条件 |

### 推荐依赖（可选，启用后将获得更好的体验）

| 依赖           | 说明                                       | 用途                                          |
| -------------- | ------------------------------------------ | --------------------------------------------- |
| **fd**         | 高性能文件查找工具                         | fzf 模块的默认文件搜索后端，替代 `find`       |
| **bat**        | 带语法高亮的文件查看工具                   | `cat` 命令增强，fzf 文件预览                  |
| **eza**        | 现代化的 ls 替代品                         | 文件列表预览，目录树展示                      |
| **fzf**        | 命令行模糊搜索工具                         | Tab 补全增强、历史搜索、文件搜索              |
| **jq**         | 命令行 JSON 处理工具                       | nix 模块的 `nxsearch` 包搜索格式化            |
| **lua**        | 轻量脚本语言                               | z.lua 目录跳转插件的运行环境                  |
| **lsd**        | 带图标和颜色的 ls 替代品（eza 的替代选择） | 美化目录列表输出（`l`/`ls`/`la` 等别名）      |
| **file**       | 文件类型检测工具                           | fzf 文件预览确定文件类型                      |
| **chafa**      | 终端字符/图形图片预览工具（推荐，可选）    | fzf 模块的图片预览（按终端能力自动选择高清协议：Ghostty/Kitty 使用 Kitty Unicode Placeholder，WezTerm/iTerm2/Rio/Mintty/Tabby/Bobcat 使用 `iterm`，Foot/Konsole/Contour/mlterm 使用 `sixels`，Neovim 内置终端/tmux/zellij 等嵌套终端及非图形终端回退到 `symbols`，也可通过 `AKZSH_IMAGE_PROTOCOL` 显式指定） |
| **ueberzugpp** | 终端图片层叠渲染工具（可选）               | fzf 模块的图片预览（作为 `chafa` 的可选后端） |

## 安装使用

### 方式一：NixOS / nix-darwin（推荐）

通过 Home Manager 模块引入，自动管理依赖和配置。

1.  在你的 `flake.nix` 中添加 `akiron-zsh` 作为输入：

    ```nix
    {
      inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
        home-manager.url = "github:nix-community/home-manager";
        akiron-zsh.url = "github:pomeluce/akiron-zsh";
      };
    }
    ```

2.  在 Home Manager 配置中导入模块并启用：

    ```nix
    {
      homeManagerModules = [
        akiron-zsh.homeManagerModules.default
      ];

      programs.akzsh = {
        enable = true;

        # 可选：添加额外依赖包
        extraPackages = with pkgs; [
          lsd
          jq
          nodePackages.pnpm
        ];

        # 可选：自定义配置目录
        configDir = ".config/akzsh";
      };
    }
    ```

3.  应用配置：

    ```bash
    home-manager switch --flake .
    ```

#### Nix 可用参数

以下参数可通过 `programs.akzsh` 的选项进行配置，无需手动设置环境变量：

| 参数                 | 类型                                 | 默认值                                  | 说明                                                |
| -------------------- | ------------------------------------ | --------------------------------------- | --------------------------------------------------- |
| `enable`             | boolean                              | `false`                                 | 启用 AkironZsh                                      |
| `package`            | package                              | `self.packages.${system}.default`       | 指定 akiron-zsh 包                                  |
| `configDir`          | string                               | `".config/akzsh"`                       | 相对于 `$HOME` 的配置目录路径                       |
| `extraPackages`      | list of package                      | `[]`                                    | 额外的可选依赖包                                    |
| `grepExcludeFolders` | string                               | `"{.bzr,CVS,.git,.hg,.svn,.idea,.tox}"` | grep 命令要忽略的目录列表                           |
| `zshCacheDir`        | string                               | `"$HOME/.cache/akzsh"`                  | zsh 缓存目录路径                                    |
| `caseSensitive`      | boolean                              | `false`                                 | Tab 补全时是否大小写敏感                            |
| `autoInLastDir`      | boolean                              | `false`                                 | 启动终端时是否自动进入上次退出时的目录              |
| `historyShow`        | boolean                              | `true`                                  | 是否绑定 `Ctrl + R` 快捷键展示搜索历史命令          |
| `promptStyle`        | enum `["compact" "segments"]`        | `"compact"`                             | 提示符风格：`compact` 紧凑风格，`segments` 分段风格 |
| `imagePreviewer`     | enum `["auto" "chafa" "ueberzugpp"]` | `"auto"`                                | fzf 图片预览后端选择（`auto` 优先 `chafa`）         |
| `extraZimrc`         | lines                                | `""`                                    | 额外加载的 zimrc 配置（在语法高亮插件之前生效）     |
| `extraConfig`        | lines                                | `""`                                    | 在 `init.zsh` 之后追加执行的自定义 zsh 配置         |

完整配置示例：

```nix
{
  programs.akzsh = {
    enable = true;
    extraPackages = with pkgs; [
      lsd
      jq
      chafa
      nodePackages.pnpm
    ];
    grepExcludeFolders = "{.git,.hg,.svn,.idea,.tox,node_modules,target}";
    caseSensitive = false;
    autoInLastDir = true;
    historyShow = true;
    promptStyle = "segments";
    imagePreviewer = "auto";
  };
}
```

### 方式二：非 NixOS 手动安装

1.  确保默认 Shell 为 zsh：

    ```zsh
    # 查看可用的 zsh 路径
    chsh -l | grep zsh

    # 切换默认 Shell（路径以实际输出为准）
    chsh -s /usr/bin/zsh
    ```

2.  安装环境依赖项（根据你的系统选择对应包管理器）：

    **Arch Linux：**

    ```zsh
    sudo pacman -S fd bat eza fzf jq lua git curl file
    # 可选
    sudo pacman -S lsd chafa ueberzugpp
    ```

    **Debian / Ubuntu：**

    ```zsh
    sudo apt install -y fd-find bat eza fzf jq lua5.4 git curl file
    # 可选
    sudo apt install -y lsd chafa
    ```

    **Fedora：**

    ```zsh
    sudo dnf install -y fd-find bat eza fzf jq lua git curl file
    # 可选
    sudo dnf install -y lsd chafa
    ```

    **macOS（Homebrew）：**

    ```zsh
    brew install fd bat eza fzf jq lua git curl file
    # 可选
    brew install lsd chafa
    ```

3.  克隆仓库并加载配置：

    ```zsh
    # 拉取仓库
    git clone https://github.com/pomeluce/akiron-zsh.git ~/.config/akzsh

    # 将加载指令写入 .zshrc
    echo 'source ~/.config/akzsh/init.zsh' >> ~/.zshrc

    # 重新加载终端环境
    source ~/.zshrc
    ```

    > **提示**：部分发行版的系统级 `/etc/zshrc` 会在加载 `~/.zshrc` 前预初始化 `compinit`。为避免重复初始化并进一步加快启动速度，Debian/Ubuntu 可在 `~/.zshenv` 中添加 `skip_global_compinit=1`，NixOS 可设置 `NOSYSZSHRC=1` 或 `programs.zsh.enableGlobalCompInit = false`（使用本仓库提供的 Home Manager 模块时已自动配置）。

## 可选配置（非 NixOS 环境变量与本地扩展）

如果你通过手动安装方式使用，在 `~/.zshrc` 中 `source init.zsh` **之前**设置以下环境变量即可自定义行为：

```zsh
# 设置 grep 忽略的目录
export AKZSH_GREP_EXCLUDE_FOLDERS="{.git,.hg,.svn,.idea,.tox,node_modules,target}"

# 设置 zsh 缓存目录
export AKZSH_CACHE="$HOME/.cache/my-zsh"

# 设置 Tab 补全大小写敏感
export AKZSH_CASE_SENSITIVE=true

# 启动终端时自动进入上次目录
export AKZSH_IN_LASTDIR=true

# 禁用 Ctrl+R 历史搜索
export AKZSH_HISTORY_SHOW=false

# 切换提示符风格为分段式
export AKZSH_PROMPT_STYLE=segments

# 选择 fzf 图片预览后端（auto | chafa | ueberzugpp）
export AKZSH_IMAGE_PREVIEWER=auto

# 最后加载 AkironZsh
source ~/.config/akzsh/init.zsh
```

| 参数                         | 默认值                                  | 说明                                                        |
| ---------------------------- | --------------------------------------- | ----------------------------------------------------------- |
| `AKZSH_GREP_EXCLUDE_FOLDERS` | `{.bzr,CVS,.git,.hg,.svn,.idea,.tox}`   | 设置 grep 命令要忽略的目录                                  |
| `AKZSH_CACHE`                | `${XDG_CACHE_HOME:-$HOME/.cache}/akzsh` | 设置 zsh 与 zimfw 缓存目录                                  |
| `AKZSH_CASE_SENSITIVE`       | `false`                                 | 设置 Tab 补全时大小写是否敏感                               |
| `AKZSH_IN_LASTDIR`           | `false`                                 | 是否在启动时自动进入上次退出时的目录（仅初始在 `$HOME` 时） |
| `AKZSH_HISTORY_SHOW`         | `true`                                  | 是否绑定 `Ctrl + R` 快捷键展示搜索历史命令                  |
| `AKZSH_PROMPT_STYLE`         | `compact`                               | 设置提示符风格，可选 `compact` 或 `segments`                |
| `AKZSH_IMAGE_PREVIEWER`      | `auto`                                  | fzf 图片预览后端，可选 `auto`、`chafa` 或 `ueberzugpp`      |
| `AKZSH_IMAGE_PROTOCOL`       | `auto`                                  | `chafa` 渲染协议覆盖，可选 `auto`、`kitty`、`iterm`、`sixels` 或 `symbols` |
| `AKZSH_EXTRA_ZIMRC`          | `~/.config/akzsh/zimrc.local`           | 额外 zimfw 模块配置文件路径（在语法高亮之前加载）           |
| `AKZSH_LOCAL_CONFIG`         | `~/.config/akzsh/local.zsh`             | 本地个人配置脚本路径（在全部模块加载完成后执行）            |

### 本地扩展钩子

框架内置两个可选本地扩展入口（文件存在时自动加载，无需修改仓库自身文件）：

- `${XDG_CONFIG_HOME:-$HOME/.config}/akzsh/zimrc.local`（或由 `AKZSH_EXTRA_ZIMRC` 指定）：用于追加自定义 `zmodule`，会在 `zsh-syntax-highlighting` 之前加载。
- `${XDG_CONFIG_HOME:-$HOME/.config}/akzsh/local.zsh`（或由 `AKZSH_LOCAL_CONFIG` 指定）：用于放置个人别名、环境变量和本地覆盖配置，会在所有模块加载完成后执行。

## 提示符风格

**紧凑风格（compact）**— 默认，行内纯文本 + 连接词：

```
# 本地 + Git 仓库
 ~/project on  main ↑? 

# SSH 远程 + Git + venv
user at host in  /etc/nixos on  main ↑ via myenv 
```

**分段风格（segments）**— 每模块独立背景色 pill，无连接词：

```
# 本地 + Git 仓库
[  ~/project ] [  main ↑? ] 

# SSH 远程 + Git + venv
[ user ] [  /etc/nixos ] [  main ↑ ] [  myenv ] 
```

通过 `AKZSH_PROMPT_STYLE` 环境变量或 Nix 选项 `promptStyle` 切换。

两种风格使用相同的 Git 状态提示：紫色的 `(merge)`、`(rebase)` 等操作标记表示操作仍在进行；红色的 `conflict` 冲突标记表示存在未解决的冲突，适用于合并、变基、cherry-pick 等场景。

以默认紧凑风格为例：

```text
# 合并中，存在未解决的冲突
 ~/project on  main(merge) conflict


# 所有冲突已解决并执行 git add，等待完成合并提交
 ~/project on  main(merge) ↑


# 合并提交完成，工作区干净且没有其他 Git 状态
 ~/project on  main

```

`↑` 表示已暂存的修改，`!` 表示未暂存的修改，`?` 表示未跟踪的文件。冲突文件由 `conflict` 单独表示；若其他文件还有修改或未被跟踪，相应标记会同时显示。

## Git 快捷命令

所有命令统一采用 `g` + 类别首字母的命名约定。简单命令为别名，带参数拼接的为函数。

> **破坏性变更**：早期版本的部分别名已重命名（如 `gc`→`gcl`、`gpu`→`gp`、`gpd`→`gpl`），旧名不再可用。

### 克隆 / 初始化

| 别名              | 说明      |
| ----------------- | --------- |
| `gcl <url> [dir]` | git clone |
| `gin`             | git init  |

### 暂存 / 提交

| 别名           | 说明                                             |
| -------------- | ------------------------------------------------ |
| `ga <path...>` | git add（支持多文件）                            |
| `gaa`          | git add --all（含删除）                          |
| `gm <msg>`     | git commit -m                                    |
| `gam <msg>`    | git add --all && git commit -m（暂存全部并提交） |
| `gca`          | git commit --amend --no-edit（修补上次提交）     |
| `gcam <msg>`   | git commit --amend -m（修补并改写提交信息）      |

### 分支 / 检出 / 切换

| 别名                   | 说明                              |
| ---------------------- | --------------------------------- |
| `gb`                   | git branch                        |
| `gba`                  | git branch --all                  |
| `gbd <branch>`         | git branch -d（删除）             |
| `gbD <branch>`         | git branch -D（强制删除）         |
| `gco`                  | git checkout                      |
| `gcb <branch> [start]` | git checkout -b（新建并检出分支） |
| `gsw`                  | git switch                        |
| `gswc <branch>`        | git switch -c（新建并切换）       |

### 推送 / 拉取 / 获取

| 别名  | 说明                                                                  |
| ----- | --------------------------------------------------------------------- |
| `gp`  | git push（按已配置的上游）                                            |
| `gpf` | git push --force-with-lease（比 --force 更安全）                      |
| `gpt` | git push origin --tags                                                |
| `gpl` | git pull --ff-only                                                    |
| `gf`  | git fetch                                                             |
| `gfa` | git fetch --all --prune                                               |
| `gfr` | git fetch --all && git reset --hard origin/\<branch\>（强制同步远端） |

### 差异 / 状态

| 别名  | 说明                         |
| ----- | ---------------------------- |
| `gd`  | git diff（无 pager）         |
| `gdc` | git diff --cached（已暂存）  |
| `gs`  | git status（无 pager）       |
| `gss` | git status -s                |
| `gsb` | git status -sb（含分支信息） |

### 远端

| 别名               | 说明               |
| ------------------ | ------------------ |
| `grv`              | git remote -v      |
| `gra <name> <url>` | git remote add     |
| `grmv <old> <new>` | git remote rename  |
| `grrm <name>`      | git remote remove  |
| `grs <name> <url>` | git remote set-url |

### 标签

| 别名             | 说明                        |
| ---------------- | --------------------------- |
| `gt <tag> <msg>` | git tag -a -m（带注释标签） |
| `gtl`            | git tag 列表（按日期排序）  |
| `gtd <tag>`      | git tag -d（删除标签）      |

### 日志

| 别名         | 说明                                    |
| ------------ | --------------------------------------- |
| `gll [n]`    | git log 简洁版（默认 10 条，彩色）      |
| `glla [n]`   | git log 详细版（含时间、作者）          |
| `glo [n]`    | git log --oneline --graph（默认 15 条） |
| `glf <file>` | git log --follow（某文件的完整历史）    |

### 查看

| 别名                  | 说明                                         |
| --------------------- | -------------------------------------------- |
| `gsh [commit]`        | git show                                     |
| `gsn [commit]`        | git show --name-only（仅变更文件列表）       |
| `gsd <commit> <file>` | git show（查看指定 commit 中指定文件的变更） |

### 储藏（stash）

| 别名                | 说明            |
| ------------------- | --------------- |
| `gst [-u] [-m msg]` | git stash push  |
| `gsta <stash>`      | git stash apply |
| `gstp <stash>`      | git stash pop   |
| `gstl`              | git stash list  |
| `gstd <stash>`      | git stash drop  |
| `gstc`              | git stash clear |

### 变基 / 合并 / 樱桃挑选

| 别名            | 说明                           |
| --------------- | ------------------------------ |
| `grb`           | git rebase                     |
| `grbi [n]`      | git rebase -i HEAD~n（默认 3） |
| `grbc`          | git rebase --continue          |
| `grbs`          | git rebase --skip              |
| `grba`          | git rebase --abort             |
| `gmrg <branch>` | git merge                      |
| `gmrgc`         | git merge --continue           |
| `gmrga`         | git merge --abort              |
| `gcp <commit>`  | git cherry-pick                |
| `gcpc`          | git cherry-pick --continue     |
| `gcpa`          | git cherry-pick --abort        |

### 重置 / 撤销 / 清理

| 别名            | 说明                                                           |
| --------------- | -------------------------------------------------------------- |
| `grh [ref]`     | git reset --hard（丢弃工作区改动）                             |
| `gundo [n]`     | git reset --soft HEAD~n（撤销最近 n 次提交，保留改动，默认 1） |
| `grev <commit>` | git revert（生成反向提交）                                     |
| `gcln`          | git clean -nd（预览将删除的未跟踪文件）                        |
| `gclnf`         | git clean -fd（强制删除未跟踪文件和目录）                      |

### 冲突处理

| 别名                | 说明                                      |
| ------------------- | ----------------------------------------- |
| `gours <file...>`   | git checkout --ours（冲突中保留本地版本） |
| `gtheirs <file...>` | git checkout --theirs（采用对方版本）     |

### 追溯 / 引用日志 / 二分

| 别名         | 说明             |
| ------------ | ---------------- |
| `gbl <file>` | git blame        |
| `grl`        | git reflog       |
| `gbs`        | git bisect start |
| `gbsg`       | git bisect good  |
| `gbsb`       | git bisect bad   |
| `gbsr`       | git bisect reset |

### 工作树 / 子模块 / 搜索

| 别名                   | 说明                                    |
| ---------------------- | --------------------------------------- |
| `gwt`                  | git worktree                            |
| `gwta <path> <branch>` | git worktree add（添加工作树）          |
| `gwtl`                 | git worktree list                       |
| `gwtr <path>`          | git worktree remove                     |
| `gsm`                  | git submodule                           |
| `gsma <url> [path]`    | git submodule add                       |
| `gsmu`                 | git submodule update --init --recursive |
| `gg <pattern>`         | git grep                                |

## Nix 模块命令（仅 Nix/NixOS 环境可用）

以下命令仅在系统安装 Nix 包管理器后才会加载。

### 系统构建（NixOS 专属）

| 命令       | 说明                                                         |
| ---------- | ------------------------------------------------------------ |
| `nxswitch` | `sudo nixos-rebuild switch --flake .` 应用系统配置           |
| `nxtest`   | `sudo nixos-rebuild test --flake .` 测试系统配置（不持久化） |
| `nxboot`   | `sudo nixos-rebuild boot --flake .` 应用系统配置（重启生效） |

### 包管理与搜索

| 命令                           | 说明                                                      |
| ------------------------------ | --------------------------------------------------------- |
| `nxsearch <name>`              | 在 nixpkgs 中搜索包，显示名称、版本和描述                 |
| `nxrun <pkg> [-- args...]`     | `nix run` 快捷方式，包名自动映射到 nixpkgs，支持传递参数  |
| `nx <pkgs...>`                 | 使用指定包进入 nix shell 临时环境                         |
| `nxhash [--both] [type] <url>` | 获取文件 URL 的 SRI 格式哈希值（用于编写 Nix derivation） |

### Flake 管理

| 命令       | 说明                                |
| ---------- | ----------------------------------- |
| `nxupdate` | `nix flake update` 更新 flake 依赖  |
| `nxshow`   | `nix flake show` 查看 flake 输出    |
| `nxcheck`  | `nix flake check` 检查 flake 正确性 |
| `nxdev`    | `nix develop` 进入开发环境          |

### 垃圾回收

| 命令                     | 说明                                                                               |
| ------------------------ | ---------------------------------------------------------------------------------- |
| `nxgc [older_than]`      | 清理当前用户默认 profile 和 NixOS 系统 profile 的旧版本，默认保留 7 天，支持 `14d` |
| `nxgc --all` / `nxgc -a` | 清理上述 profile 的所有非当前版本并回收未引用对象                                  |

`nxgc` 在删除指定 profile 的历史后执行一次 `nix-store --gc`，回收 store 中未被任何 GC root 引用的对象。

### Home Manager 集成

| 命令                     | 说明                                                                |
| ------------------------ | ------------------------------------------------------------------- |
| `hm`                     | `home-manager` 快捷别名                                             |
| `hmswitch`               | `home-manager switch --flake .#$(hostname -s)` 应用用户配置         |
| `hmhistory`              | 查看 home-manager profile 历史                                      |
| `hmgc [older_than]`      | 清理 home-manager 旧版本，默认保留 7 天，支持 `"-14 days"` 或 `14d` |
| `hmgc --all` / `hmgc -a` | 清理所有非当前 home-manager 版本并回收未引用对象                    |

`hmgc` 默认执行 `home-manager expire-generations "-7 days"`，再执行 `nix-store --gc`；`--all` 使用 `expire-generations now`，仍保留当前 generation。Home Manager 自行确定 profile 路径。

## 其他常用别名

| 别名/命令                | 说明                                         |
| ------------------------ | -------------------------------------------- |
| `...` / `....` / `.....` | 快捷跳转到上 2/3/4 层目录                    |
| `-` / `1`..`9`           | 快捷跳转到目录栈中的目录                     |
| `md <dir>`               | `mkdir -p` 创建目录（含父目录）              |
| `rd <dir>`               | `rmdir` 删除空目录                           |
| `rrf <path>`             | `rm -rf` 强制删除                            |
| `lnk <src> <dst>`        | `ln -s` 创建软链接                           |
| `rlnk <src> <dst>`       | `ln -snf` 强制更新软链接                     |
| `ds`                     | 按大小排序显示当前目录下各项目占用的磁盘空间 |
| `d [n]`                  | 显示目录栈（默认前 10 条）                   |
| `rp <cmd>`               | 显示命令的完整路径（`realpath`）             |
| `x <file>`               | 解压缩文件（`extract` 的别名）               |
| `Esc+Esc`                | 在当前命令前添加/移除 `sudo`                 |

## License

[GNU General Public License v3.0](LICENSE)
