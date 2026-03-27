---@class blink-cmp-fish.Options
---@field fish_path? string
---@field prefix_min_len? number
---@field get_commandline? fun(context: blink.cmp.Context): string

local FishSource = {}

local separators = {
  [' '] = true,
  ['\t'] = true,
  ['|'] = true,
  [';'] = true,
  ['&'] = true,
  ['('] = true,
  [')'] = true,
  ['<'] = true,
  ['>'] = true,
}

local function get_token_start(commandline)
  local quote = nil
  local escaped = false
  local token_start = 1

  for i = 1, #commandline do
    local ch = commandline:sub(i, i)

    if escaped then
      escaped = false
    elseif ch == '\\' and quote ~= "'" then
      escaped = true
    elseif quote ~= nil then
      if ch == quote then quote = nil end
    elseif ch == "'" or ch == '"' then
      quote = ch
    elseif separators[ch] then
      token_start = i + 1
    end
  end

  return token_start
end

local function get_token_prefix(commandline) return commandline:sub(get_token_start(commandline)) end

local function make_text_edit(context, start_col, new_text)
  local line = math.max((context.cursor[1] or 1) - 1, 0)
  local cursor_col = context.cursor[2]

  return {
    newText = new_text,
    range = {
      start = { line = line, character = start_col },
      ['end'] = { line = line, character = cursor_col },
    },
  }
end

---@param opts blink-cmp-fish.Options
function FishSource.new(opts)
  opts = opts or {}

  return setmetatable({
    fish_path = opts.fish_path or 'fish',
    prefix_min_len = opts.prefix_min_len or 0,
    get_commandline = opts.get_commandline
      or function(context) return context.line:sub(1, context.cursor[2]) end,
  }, { __index = FishSource })
end

function FishSource:get_completions(context, resolve)
  local commandline = self.get_commandline(context)
  local prefix = get_token_prefix(commandline)

  if #prefix < self.prefix_min_len then
    resolve()
    return
  end

  vim.system(
    { self.fish_path, '-c', 'complete -C -- $argv[1]', '--', commandline },
    nil,
    function(result)
      if result.code ~= 0 then
        resolve()
        return
      end

      local token_start = get_token_start(commandline) - 1
      local seen = {}
      local items = {}

      for _, line in ipairs(vim.split(result.stdout or '', '\n', { trimempty = true })) do
        local label, detail = line:match('^([^\t]+)\t?(.*)$')

        if label ~= nil and label ~= '' and not seen[label] then
          seen[label] = true
          items[#items + 1] = {
            label = label,
            detail = detail ~= '' and detail or nil,
            kind = label:sub(-1) == '/' and vim.lsp.protocol.CompletionItemKind.Folder
              or vim.lsp.protocol.CompletionItemKind.Text,
            insertText = label,
            filterText = label,
            textEdit = make_text_edit(context, token_start, label),
          }
        end
      end

      resolve({
        is_incomplete_forward = false,
        is_incomplete_backward = false,
        items = items,
      })
    end
  )
end

return FishSource
