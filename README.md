# blink-cmp-fish

Fish shell completion source for [blink.cmp](https://github.com/Saghen/blink.cmp).

```lua
require('blink.cmp').setup({
  sources = {
    default = { 'lsp', 'path', 'snippets', 'buffer', 'fish' },
    providers = {
      fish = {
        module = 'blink-cmp-fish',
        name = 'Fish',
        ---@type blink-cmp-fish.Options
        opts = {
          fish_path = 'fish',
          prefix_min_len = 0,
          get_commandline = function(context) return context.line:sub(1, context.cursor[2]) end,
        },
      },
    },
  },
})
```

## Options

- `fish_path`: fish executable path. Default: `"fish"`
- `prefix_min_len`: minimum length of the current token before querying fish. Default: `0`
- `get_commandline(context)`: returns the full command line before cursor that will be passed to `complete -C`

## Notes

- The source is quote-aware enough to compute the replacement range for the current token.
- It does **not** implement a full fish parser in Lua.
- Fish remains the source of truth for completion semantics.

## Tips

Use this with https://github.com/jake-stewart/inline
```fish
bind ctrl-x,ctrl-e 'NVIM= VISUAL="inline -c$(math ceil $COLUMNS-2) -Br$(math ceil $LINES/4) nvim +\"nn <c-s> <cmd>norm! l<cr>ZQ\" --cmd starti +se\ nu --cmd let\ g:compact=1" edit_command_buffer; printf "\e[6 q"' repaint
```

## credits
* https://github.com/niuiic/blink-cmp-rg.nvim
