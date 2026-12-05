# johnchristopherjones' dotfiles

The [dotfiles](http://dotfiles.github.io/) I use to set up a machine the way I
like it. [mise bootstrap](https://mise.jdx.dev/bootstrap.html) links them into
place and installs packages, tools, and macOS defaults. They work on macOS and
Linux.

## Layout

`mise/` is mise's global config directory: `~/.config/mise` is a link to it.

| File | What it sets up |
|------|-----------------|
| `mise/config.toml` | Every machine: global tools and the dotfile symlinks |
| `mise/config.macos.toml` | Homebrew packages and macOS defaults; loads on macOS only |
| `mise/config.work.toml` | Work-only packages and tools; loads where `miserc.local.toml` sets `env = ["work"]` |
| `mise/config.personal.toml` | Personal-only packages and tools; loads where `miserc.local.toml` sets `env = ["personal"]` |
| `mise/miserc.toml` | Turns on the per-OS files |
| `mise/miserc.local.toml` | This machine's profile; not in git |

Everything outside `mise/` is a dotfile; `mise/config.toml` says where each one
goes. Because the config is global, `mise bootstrap` works from any directory.

## New machine

```sh
curl https://mise.run | sh
git clone https://github.com/johnchristopherjones/dotfiles.git ~/src/dotfiles
ln -s ~/src/dotfiles/mise ~/.config/mise      # ~/.config/mise must not exist yet
echo 'env = ["work"]' > ~/.config/mise/miserc.local.toml   # or ["personal"]
~/.local/bin/mise bootstrap --dry-run         # preview
~/.local/bin/mise bootstrap
```

`mise bootstrap` stops if a file already exists where it wants a symlink.
Move the file aside, or pass `--force-dotfiles` to replace it.

The dotfile links go through `~/.config/mise` (for example
`~/.bashrc -> ~/.config/mise/../bashrc`), so they follow the checkout if it moves
and that one link is updated.

## Day to day

```sh
mise bootstrap status            # what differs from the config
mise bootstrap                   # apply everything
mise bootstrap --only dotfiles   # just the links
mise use -g <tool>               # edits mise/config.toml
```

## Machine-local settings

These stay out of this public repo:

- `~/.config/git/local`: git identity, signing, mailmap, and anything else
  per machine. `gitconfig` includes it.
- `mise/miserc.local.toml`: which mise environments this machine loads.

## Credits

Several other projects have provided me with ideas (and sometimes just a little
code!) for this project:

 - Mathias Bynens' [excellent collection of OS
   X defaults](https://github.com/mathiasbynens/dotfiles/blob/master/.osx).
 - Steve Losh's [detailed and lengthy
   dotfiles](https://bitbucket.org/sjl/dotfiles).
 - Jamie's [Dotfiles readme](https://github.com/daviesjamie/dotfiles) and
   ["Why didn't I think of that" OS X and Brew scripts](
     https://github.com/daviesjamie/dotfiles).
 - Anish's [excellent introduction to managing you dotfiles](
     http://www.anishathalye.com/2014/08/03/managing-your-dotfiles/) and Dotbot.
 - Jimmy Theis' [spiffy guide to using Dropbox for private repos](
    http://jetheis.com/blog/2013/02/17/using-dropbox-as-a-private-github/).
