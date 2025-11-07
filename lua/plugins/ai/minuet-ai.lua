return {
  {
    'milanglacier/minuet-ai.nvim',
    config = function()
      require('minuet').setup {
        blink = {
          enable_auto_complete = true,
        },
        provider = 'openai_compatible',
        n_completions = 2,
        request_timeout = 2.5,
        throttle = 1500, -- Increase to reduce costs and avoid rate limits
        debounce = 600, -- Increase to reduce costs and avoid rate limits
        provider_options = {
          openai_compatible = {
            api_key = 'AI_HUB_API_KEY',
            end_point = 'https://api.aifoundryhub.com/v1/chat/completions',
            model = 'Qwen/qwen3-coder-480b-a35b-instruct',
            name = 'aihub',
            optional = {
              max_tokens = 56,
              top_p = 0.9,
              provider = {
                -- Prioritize throughput for faster completion
                sort = 'throughput',
              },
            },
          },
        },
      }
    end,
  },
  {
    'saghen/blink.cmp',
    optional = true,
    specs = { 'milanglacier/minuet-ai.nvim' },
    opts = {
      keymap = {
        -- Manually invoke minuet completion.
        ['<A-y>'] = require('minuet').make_blink_map(),
      },
      sources = {
        default = { 'minuet' },
        providers = {
          minuet = {
            name = 'minuet',
            module = 'minuet.blink',
            async = true,
            -- Should match minuet.config.request_timeout * 1000,
            -- since minuet.config.request_timeout is in seconds
            timeout_ms = 3000,
            score_offset = 100, -- Gives minuet higher priority among suggestions
          },
        },
      },
    },
  },
}
