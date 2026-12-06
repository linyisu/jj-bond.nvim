# jj-bond.nvim

Open [jj-bond](https://github.com/TD-Sky/jj-bond) in a centered floating window inside Neovim.

![preview](assets/preview.jpg)

## Requirements

- Neovim >= 0.10
- `jj` and `jb` in `$PATH`

## Install (lazy.nvim)

```lua
{
  "linyisu/jj-bond.nvim",
  cmd = "JJBond",
  keys = {
    { "<leader>jb", "<cmd>JJBond<cr>", desc = "Open jj-bond" },
  },
  opts = {},
}
```

## Config

Defaults:

```lua
{
  cmd = "jb",
  width = 0.9,
  height = 0.9,
  border = "rounded",
  title = " jj-bond ",
  zindex = 100,
}
```

## Commands

- `:JJBond` — toggle the floating window (uses the nearest `.jj` root)
- `:checkhealth jj-bond`
