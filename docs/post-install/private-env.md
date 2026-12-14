# Load private environment variables in Zsh

After desktop setup, run the helper as your desktop user from the checkout root:

```sh
./scripts/post-install/private-env/setup.sh
nano "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/private.env"
```

The helper creates an empty file readable and writable only by you (mode `600`). Rerunning it preserves your entries. Add one Zsh assignment per line, for example:

```sh
MY_SETTING='some value'
```

Open a new Zsh terminal. The interactive shell sources the file as shell code and exports its assignments to programs launched from that shell. For the example above, run `printenv MY_SETTING` to check the value.
