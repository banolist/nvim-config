local role_map = {
  user = 'human',
  assistant = 'assistant',
  system = 'system',
}

local parse_messages = function(opts)
  local messages = {
    { role = 'system', content = opts.system_prompt },
  }
  vim.iter(opts.messages):each(function(msg)
    table.insert(messages, { speaker = role_map[msg.role], text = msg.content })
  end)
  return messages
end

local parse_response = function(data_stream, event_state, opts)
  if event_state == 'done' then
    opts.on_complete()
    return
  end

  if data_stream == nil or data_stream == '' then
    return
  end

  local json = vim.json.decode(data_stream)
  local delta = json.deltaText
  local stopReason = json.stopReason

  if stopReason == 'end_turn' then
    return
  end

  opts.on_chunk(delta)
end

return {
  { 'MunifTanjim/nui.nvim', lazy = true },

  {
    'yetone/avante.nvim',
    build = vim.fn.has 'win32' ~= 0 and 'powershell -ExecutionPolicy Bypass -File Build.ps1 -BuildFromSource false' or 'make',
    event = 'VeryLazy',
    --- @module 'avante'
    --- @type avante.Config
    opts = {
      provider = 'aihub',
      selection = {
        hint_display = 'none',
      },
      behaviour = {
        auto_set_keymaps = false,
      },
      providers = {
        aihub = {
          __inherited_from = 'openai',
          endpoint = 'https://api.aifoundryhub.com/v1',
          model = 'qwen/qwen3-coder-480b-a35b-instruct',
          api_key_name = 'AI_HUB_API_KEY',
          support_previous_response_id = false,
          use_response_api = false,
          -- timeout = 30000,
          -- extra_request_body = {
          --   temperature = 0.75,
          --   max_tokens = 20480,
          -- },
        },
        openrouter = {
          __inherited_from = 'openai',
          endpoint = 'https://openrouter.ai/api/v1',
          api_key_name = 'OPENROUTER_API_KEY',
          model = 'deepseek/deepseek-r1',
        },
      },
      acp_providers = {
        ['qwen-cli'] = {
          command = 'qwen',
          args = { '--experimental-acp' },
          env = {
            NODE_NO_WARNINGS = '1',
            GEMINI_API_KEY = os.getenv 'GEMINI_API_KEY',
          },
        },
      },
      shortcuts = {
        {
          name = 'refactor',
          description = 'Refactor code with best practices',
          details = 'Automatically refactor code to improve readability, maintainability, and follow best practices while preserving functionality',
          prompt = 'Please refactor this code following best practices, improving readability and maintainability while preserving functionality.',
        },
        {
          name = 'test',
          description = 'Generate unit tests',
          details = 'Create comprehensive unit tests covering edge cases, error scenarios, and various input conditions',
          prompt = 'Please generate comprehensive unit tests for this code, covering edge cases and error scenarios.',
        },
      },
    },
    cmd = {
      'AvanteAsk',
      'AvanteBuild',
      'AvanteChat',
      'AvanteClear',
      'AvanteEdit',
      'AvanteFocus',
      'AvanteHistory',
      'AvanteModels',
      'AvanteRefresh',
      'AvanteShowRepoMap',
      'AvanteStop',
      'AvanteSwitchProvider',
      'AvanteToggle',
    },
    keys = {
      { '<leader>aa', '<cmd>AvanteAsk<CR>', desc = 'Ask Avante' },
      { '<leader>ac', '<cmd>AvanteChat<CR>', desc = 'Chat with Avante' },
      { '<leader>ae', '<cmd>AvanteEdit<CR>', desc = 'Edit Avante' },
      { '<leader>af', '<cmd>AvanteFocus<CR>', desc = 'Focus Avante' },
      { '<leader>ah', '<cmd>AvanteHistory<CR>', desc = 'Avante History' },
      { '<leader>am', '<cmd>AvanteModels<CR>', desc = 'Select Avante Model' },
      { '<leader>an', '<cmd>AvanteChatNew<CR>', desc = 'New Avante Chat' },
      { '<leader>ap', '<cmd>AvanteSwitchProvider<CR>', desc = 'Switch Avante Provider' },
      { '<leader>ar', '<cmd>AvanteRefresh<CR>', desc = 'Refresh Avante' },
      { '<leader>as', '<cmd>AvanteStop<CR>', desc = 'Stop Avante' },
      { '<leader>at', '<cmd>AvanteToggle<CR>', desc = 'Toggle Avante' },
    },
  },

  -- support for image pasting
  {
    'HakonHarnes/img-clip.nvim',
    event = 'VeryLazy',
    optional = true,
    opts = {
      -- recommended settings
      default = {
        embed_image_as_base64 = false,
        prompt_for_file_name = false,
        drag_and_drop = {
          insert_mode = true,
        },
        -- required for Windows users
        use_absolute_path = true,
      },
    },
  },

  -- Make sure to set this up properly if you have lazy=true
  {
    'MeanderingProgrammer/render-markdown.nvim',
    optional = true,
    opts = {
      file_types = { 'markdown', 'Avante' },
    },
    ft = { 'markdown', 'Avante' },
  },

  -- blink.cmp source for avante.nvim
  {
    'saghen/blink.cmp',
    optional = true,
    specs = { 'Kaiser-Yang/blink-cmp-avante' },
    opts = {
      sources = {
        default = { 'avante' },
        providers = { avante = { module = 'blink-cmp-avante', name = 'Avante' } },
      },
    },
  },
}
