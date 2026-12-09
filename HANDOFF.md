# Handoff: migrate the personal Mac to mise bootstrap

Delete this file in the last commit of the migration.

The branch `worktree-mise-bootstrap` replaces Dotbot with `mise bootstrap`
(see README.md). It was built and tested on the work Mac, but **nothing has been
applied on any machine yet**. The order is:

1. Personal Mac: apply, then reconcile its differences into this branch.
2. Work Mac: apply the reconciled branch.
3. Merge to master, delete this file.

Personal Mac facts: Apple Silicon, user `jcj`, no work profile (so no
`.miserc.local.toml`). The checkout is probably `~/src/dotfiles`, with Dotbot's
`~/.dotfiles` link pointing at it. Check that first.

## 1. Before touching anything

- **Run everything from the main checkout, not a worktree.** The links point at
  whichever checkout runs `mise bootstrap`. If that checkout is removed later,
  the links are left dangling.
- Commit or stash local edits in the checkout, then compare it with
  `origin/master`. Merge any unpushed personal commits into this branch, or
  bring them over as a list of differences.
- Check mise: `mise --version` must have `mise bootstrap` (2026.10.x or newer).
  On mise newer than 2026.11, `[bootstrap.macos.defaults]` may print a
  deprecation warning in favour of `[bootstrap.settings.macos.defaults]`. The
  old spelling works until 2028.5.
- Back up the files that bootstrap replaces with symlinks. `--force-dotfiles`
  overwrites them:

  ```sh
  mkdir -p ~/dotfiles-backup
  cp -p ~/.config/mise/config.toml ~/.config/git/ignore ~/.config/starship.toml ~/.zprofile ~/dotfiles-backup/ 2>/dev/null
  ls -la ~/.gitfiles/ 2>/dev/null   # a mailmap here moves to ~/.config/git/mailmap
  ```

## 2. Switch and preview

```sh
cd ~/src/dotfiles
git fetch origin && git switch worktree-mise-bootstrap
rm -rf dotbot                        # the submodule's working tree is left behind
mise trust
mise bootstrap --dry-run --skip packages,tools
```

If `git switch` refuses because untracked files would be overwritten (a stray
`mise.toml`, for example), move them aside and retry.

The dry run lists every link, the five Dotbot-era links the post-dotfiles hook
removes, and the macOS defaults it would write. Any target that is a real
file (not a link) shows as a conflict. Those are the files to reconcile.

## 3. Reconcile

Compare each item with the branch and change the branch, not the machine.

| What | How to compare | Where differences go |
|------|----------------|----------------------|
| Global mise tools | `diff ~/dotfiles-backup/config.toml mise/config.toml` | `mise/config.toml` if wanted everywhere. If personal-only, add a `personal` profile that mirrors `work` (`mise.personal.toml` + `mise/personal.toml`) |
| Homebrew packages | `mise bootstrap packages status` (repo entries missing here); `brew leaves --installed-on-request` (here but not in the repo) | `mise.macos.toml`, or `mise.work.toml` if work-only |
| starship | `diff ~/dotfiles-backup/starship.toml starship.toml` | `starship.toml` (the work Mac's copy is in the repo) |
| Global git ignore | `diff ~/dotfiles-backup/ignore gitfiles/gitignore` | `gitfiles/gitignore`. Keep it to editor/OS junk: broad patterns hide real files in other repos |
| zsh | `git diff master worktree-mise-bootstrap -- zsh/` after committing step 1's personal edits on master. `diff ~/dotfiles-backup/.zprofile zsh/zprofile`: the Homebrew installer's `brew shellenv` line is already in the repo's copy | `zsh/zprofile` (login PATH), `zsh/zshrc`, `zsh/zshenv` |
| macOS defaults | `mise bootstrap macos defaults status` | `mise.macos.toml` |

Then apply in stages:

```sh
mise bootstrap --skip packages,tools --force-dotfiles
mise bootstrap --only packages --dry-run     # decide before installing
mise bootstrap
```

Open a new terminal and check: prompt (starship), `cd` (zoxide), `ll` (eza),
`git check-ignore -v --no-index .claude/settings.local.json`, and `bash -i`
for the same tools. `whence -p git` must show `/opt/homebrew/bin/git`, and
`zsh -lc 'whence -p python'` a path under `~/.local/share/mise/shims`.

## 4. Local-only git and SSH setup (template)

None of this belongs in the public repo. `gitconfig` includes
`~/.config/git/local`, and everything machine- or identity-specific goes
there. This is the pattern the work Mac uses; fill in the angle-bracket parts.
Private keys live in 1Password, and `~/.ssh` holds only the public halves.

`~/.config/git/local`: default identity, plus per-account overrides:

```ini
[user]
email = <default email>
signingkey = ssh-ed25519 <public key, copied from 1Password>

[gpg]
format = ssh

[gpg "ssh"]
program = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign"

[commit]
gpgsign = true

[github]
user = <default GitHub username>

[mailmap]
file = ~/.config/git/mailmap   # only if this machine has one

# Second GitHub account: send its org's SSH URLs through a host alias
[url "git@github-<alias>:<org>"]
insteadOf = git@github.com:<org>

# Keep these last so they override the defaults above
[includeIf "gitdir:~/src/<org-dir>/"]
path = ~/.config/git/<identity>

[includeIf "hasconfig:remote.*.url:git@github.com:<org>*/**"]
path = ~/.config/git/<identity>
```

`~/.config/git/<identity>`: one file per extra account, same keys as the
default block (`user.email`, `user.signingkey`, `gpg.format`,
`gpg "ssh".program`, `commit.gpgsign`, `github.user`).

`~/.ssh/config`:

```
Host github-<alias>
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519_<alias>.pub
  IdentitiesOnly yes

Host github.com
  IdentityFile ~/.ssh/id_ed25519_<default>.pub
  IdentitiesOnly yes

Host *
  IdentityAgent "~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
```

`IdentityFile` names the **public** key. With `IdentitiesOnly yes`, the
1Password agent then offers only the matching private key.

Git expands `~` in `include.path`, `includeIf` paths, `mailmap.file`,
`core.excludesFile`, `core.attributesFile` and an SSH `user.signingkey` path
(tested on git 2.54). A literal `~` inside `PATH` is not expanded for most
programs.

### Claude Code commits

Claude Code sessions commit under their own committer name and sign with their
own keys. Those keys live in the Secure Enclave, so agent commits are easy to
tell apart from yours and never touch your 1Password keys.

- **Keys:** one Secure Enclave key per GitHub account, on each Mac. These
  keys can't be exported, so every Mac makes and registers its own; nothing
  carries over from a backup or migration.

  ```sh
  sc_auth create-ctk-identity -l claude-signing -k p-256-ne -t none
  sc_auth create-ctk-identity -l claude-signing-<alias> -k p-256-ne -t none
  cd ~/.ssh && SSH_SK_PROVIDER=/usr/lib/ssh-keychain.dylib ssh-keygen -K -N ""
  ```

  `p-256-ne` makes the key non-exportable. `-t none` lets it sign without a
  Touch ID prompt, so unattended sessions can commit, even with the screen
  locked. `ssh-keygen -K` asks for a PIN: press Enter. It writes each key's
  handle and public key to `~/.ssh`:
  `id_ecdsa_sk_rk_claude-signing{,.pub}` for the default account, and
  `id_ecdsa_sk_rk_claude-signing-<alias>{,.pub}` for each extra one. Add every
  `.pub` to its GitHub account as a **signing** key. GitHub verifies a
  signature only when the committer email is a verified address on the
  account that holds the key.

  `sc_auth` gives each key a certificate that expires after one year. Nobody
  has checked whether signing stops then, so recreate the keys before that
  date and put a reminder in the calendar.
- **`~/.claude/settings.json`:** config passed through `GIT_CONFIG_*` outranks
  every config file, so this include wins over `~/.config/git/local` and its
  `includeIf` identities:

  ```json
  "env": {
    "GIT_CONFIG_COUNT": "1",
    "GIT_CONFIG_KEY_0": "include.path",
    "GIT_CONFIG_VALUE_0": "~/.config/git/claude",
    "SSH_SK_PROVIDER": "/usr/lib/ssh-keychain.dylib"
  }
  ```

  `SSH_SK_PROVIDER` points `ssh-keygen` at Apple's Secure Enclave module.
  Without it, every Claude commit fails to sign. Remove any
  `GIT_COMMITTER_EMAIL` from `env`. It would put one email on every
  account's commits.

- **`~/.config/git/claude`:**

  ```ini
  [user]
  signingkey = ~/.ssh/id_ecdsa_sk_rk_claude-signing

  [committer]
  name = Claude (agent)   # no email: it follows user.email, so every account verifies

  [gpg]
  format = ssh

  [gpg "ssh"]
  program = /usr/bin/ssh-keygen   # replaces op-ssh-sign; needs SSH_SK_PROVIDER

  [commit]
  gpgsign = true

  # Keep these last so they override the default key above
  [includeIf "gitdir:~/src/<org-dir>/"]
  path = ~/.config/git/claude-<alias>

  [includeIf "hasconfig:remote.*.url:git@github.com:<org>*/**"]
  path = ~/.config/git/claude-<alias>
  ```

- **`~/.config/git/claude-<alias>`:** only
  `user.signingkey = ~/.ssh/id_ecdsa_sk_rk_claude-signing-<alias>`.

Check: let a Claude Code session make a commit, then confirm that
`git log -1 --format='%cn'` shows `Claude (agent)` and that GitHub marks the
pushed commit as Verified. Run `git log --show-signature` locally only after
you set `gpg.ssh.allowedSignersFile`; without it, git reports every SSH
signature as unverifiable.

Check: `ssh -T git@github.com`, `ssh -T git@github-<alias>`, and a signed
test commit in a repo under each `includeIf` directory
(`git log --show-signature -1`).

A later option: generate these files with mise dotfiles `mode = "template"`,
with `[vars]` that prompt for the email and key. The answers stay in mise's
state directory, never in this repo.

## 5. Then the work Mac

First release the branch: git checks out a branch in one worktree only, and
`~/src/dotfiles.mise-bootstrap` has it. Run
`git -C ~/src/dotfiles.mise-bootstrap switch --detach`, or remove that worktree.
Quit Emacs before you start.

```sh
cd ~/src/dotfiles                                  # main checkout
rm mise.toml zsh/init-oh-my-zsh.zsh                # untracked leftovers
git restore zsh/zshrc                              # uncommitted compinit fix; the branch has it
mv gitfiles/mailmap ~/.config/git/mailmap          # then add [mailmap] to ~/.config/git/local
git fetch origin && git switch worktree-mise-bootstrap
rm -rf dotbot
mkdir -p ~/dotfiles-backup                         # the mv below fails without it, and ln then links inside ~/.config/mise
cp -p ~/.config/git/ignore ~/.config/starship.toml ~/dotfiles-backup/   # bootstrap replaces both; the repo's copies match or contain them
mv ~/.config/mise ~/dotfiles-backup/mise-config-dir   # the repo's mise/ replaces it; its tools and settings are in the repo
ln -s ~/src/dotfiles/mise ~/.config/mise
mkdir -p ~/.config/sops/age && mv ~/dotfiles-backup/mise-config-dir/age.txt ~/.config/sops/age/keys.txt   # mise/config.toml points sops here
echo 'env = ["work"]' > ~/.config/mise/miserc.local.toml
brew uninstall tldr                                # tlrc replaces it; both install a `tldr` command
brew uninstall emacs-plus@32                       # the emacs-plus-app@master cask replaces it
mv /Applications/Emacs.app "/Applications/Emacs Client.app" ~/dotfiles-backup/   # copies of the formula's apps; the cask stops if an Emacs.app is there
mise bootstrap --dry-run
GITHUB_TOKEN=$(gh auth token) mise bootstrap --force-dotfiles
```

Expect these changes on the work Mac:

- Global git ignores take effect for the first time.
- `~/.zprofile` is new. Homebrew's `git` replaces Apple's `/usr/bin/git` in
  every shell, and login shells that skip `zshrc` (VS Code tasks) get mise
  tools through the shims.
- `zshrc` no longer sets up `~/perl5` (local::lib). Its `bin` is empty; its
  modules are for Perl 5.34.1.
- The Finder, Dock and panel defaults that
  `mise bootstrap macos defaults status` lists as unset get written. The Dock
  shows up instantly now that auto-hide has no delay.
- `github:beamtech/hub` and `github:buildkite/buildkite-mcp-server` get
  installed by mise. The old `ubi` install and the 0.9.0 brew cask stay until
  you remove them: `brew uninstall --cask buildkite-mcp-server`.
- Bootstrap only installs packages; it never removes them. aws-vault is no
  longer in the repo: `brew uninstall aws-vault`.
