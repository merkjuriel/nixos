# nixos

My config files for Nix and some other things.

## Manual configuration needed

Some things need to be configured manually because I can't find the configuration for them:

### VLC

- [ ] **Enable Last.fm scrobbling**\
      Preferences > Audio > Tracks > Submit played tracks stats to Last.fm
- [ ] **Ignore `.lrc` files**\
      Tools > Preferences > Show settings: All > Playlist > Ignored extensions
- [ ] **Adjust equaliser**\
      Tools > Adjustments and Effects > Audio Effect > Equaliser

Equaliser settings:

| Preamp | 60 | 170 | 310 | 600 | 1K | 3K | 6K | 12K | 14K | 16K |
| ------ | -- | --- | --- | --- | -- | -- | -- | --- | --- | --- |
| -3     | 2  | 3   | 2   | -1  | -2 | -2 | 0  | 2   | 1   | 3   |

### Syncthing

You can [configure Syncthing declaratively](https://nixos.wiki/wiki/Syncthing), but I'd rather not.

