# johnchristopherjones' dotfiles

The [dotfiles](http://dotfiles.github.io/) I use to set up a machine the way I
like it. [mise bootstrap](https://mise.jdx.dev/bootstrap.html) links them into
place and installs packages, tools, and macOS defaults. They work on macOS and
Linux.

## Layout

| File | What it sets up |
|------|-----------------|
| `mise.toml` | Dotfile symlinks for every machine |
| `mise.macos.toml` | Homebrew packages and macOS defaults; loads on macOS only |
| `mise.work.toml` | Work-only packages and tools; loads where `.miserc.local.toml` sets `env = ["work"]` |
| `mise.personal.toml` | Personal-only packages and tools; loads where `.miserc.local.toml` sets `env = ["personal"]` |
| `mise/config.toml` | Global mise tools, linked to `~/.config/mise/config.toml` |
| `mise/work.toml` | Work-only global tools, linked to `~/.config/mise/conf.d/work.toml` |
| `mise/personal.toml` | Personal-only global tools, linked to `~/.config/mise/conf.d/personal.toml` |

Files without a leading dot are the dotfiles themselves; `mise.toml` says where
each one goes. Run `mise bootstrap` from the repo directory: `mise -C` does not
read `.miserc` files, so the macOS and work files would not load.

## New machine

```sh
curl https://mise.run | sh
git clone https://github.com/johnchristopherjones/dotfiles.git ~/src/dotfiles
cd ~/src/dotfiles
echo 'env = ["work"]' > .miserc.local.toml   # or ["personal"]; picks the profile
~/.local/bin/mise trust
~/.local/bin/mise bootstrap --dry-run         # preview
~/.local/bin/mise bootstrap
```

`mise bootstrap` stops if a file already exists where it wants a symlink.
Move the file aside, or pass `--force-dotfiles` to replace it.

## Day to day

```sh
cd ~/src/dotfiles
mise bootstrap status            # what differs from the config
mise bootstrap                   # apply everything
mise bootstrap --only dotfiles   # just the links
mise use -g <tool>               # edits mise/config.toml through the symlink
```

## Machine-local settings

These stay out of this public repo:

- `~/.config/git/local`: git identity, signing, mailmap, and anything else
  per machine. `gitconfig` includes it.
- `.miserc.local.toml`: which mise environments this machine loads.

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
