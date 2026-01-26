return {
  'CopilotC-Nvim/CopilotChat.nvim',
  dependencies = {
    -- prefer the main plenary package (no branch pin) unless you need a specific commit
    { 'nvim-lua/plenary.nvim' },
    -- you can swap this for 'zbirenbaum/copilot.lua' if you prefer a pure-lua copilot integration
    -- { 'github/copilot.vim' },
    { 'zbirenbaum/copilot.lua' },
  },
  -- keep tiktoken build on Linux (needed for some token-counting/encoding helpers)
  build = 'make tiktoken',
  opts = {
    -- model: choose the GPT-5 variant you want to use
    model = 'gpt-5-mini',

    -- Generation controls to make outputs more predictable for code tasks:
    -- - temperature: lower (0.0 - 0.3) for deterministic code edits; raise for creative writing
    -- - max_tokens: caps response length to avoid huge outputs and token overuse
    -- - top_p: nucleus sampling alternative to temperature
    generation = {
      temperature = 0.15, -- deterministic but not completely rigid
      max_tokens = 1024, -- reasonable default for code edits/replies
      top_p = 0.95,
      -- presence/frequency penalties can be added if your model/provider supports them
      -- presence_penalty = 0.0,
      -- frequency_penalty = 0.0,
    },

    -- Context and summarization settings:
    -- Keep the prompt size within model limits by summarizing or trimming surrounding context.
    -- This plugin may not implement automatic summarization itself; these fields document intended behavior
    -- and can be used by wrapper logic you add later.
    context = {
      -- maximum tokens of context to send (approximate; requires token-encoder to be exact)
      max_context_tokens = 8192,
      -- when true, prefer sending only the current function + small surrounding context
      prefer_focused_context = true,
      -- enable a light-weight summarizer step before sending very large buffers (implement separately)
      enable_auto_summarize = true,
      summarize_threshold = 2000, -- #chars (or tokens) at which to summarize before sending
    },

    -- Sticky scope controls where the chat "sticks" to for contextual information.
    -- '#buffer:visible' keeps focus on visible buffers; you might prefer 'buffer' or 'tab' depending on workflow.
    -- Consider adding a toggle mapping to change this at runtime.
    sticky = '#buffer:visible',

    -- Filetype / path blacklist to avoid sending images, vendored files, or huge generated files
    filetype_blacklist = {
      'png',
      'jpg',
      'jpeg',
      'gif',
      'pdf',
      -- common vendor directories you may not want to send
      'node_modules',
      'vendor',
    },

    -- Mappings: keep your existing submit/accept flows, and add convenience mappings for chat control.
    -- Adjust keys if they conflict with your terminal or other plugins.
    mappings = {
      -- existing mappings preserved (submit with Ctrl+Enter)
      submit_prompt = {
        normal = '<C-CR>',
        insert = '<C-CR>',
      },
      complete = { insert = '<C-e>' },
      accept_diff = { normal = '<C-a>', insert = '<C-a>' },

      -- new UX mappings:
      -- open/close chat quickly (use leader to avoid terminal conflicts)
      open = { normal = '<Leader>cc' }, -- open chat window
      close = { normal = '<Leader>cq' }, -- close chat window
      -- cancel current streaming/response
      cancel = false, -- disabled mapping to avoid nil-callback error
      -- scroll chat output (works if the plugin exposes scroll actions)
      scroll_up = { normal = '<C-b>' },
      scroll_down = { normal = '<C-f>' },
      -- navigate messages
      next_message = false, -- disabled to avoid nil-callback error when pressing <Tab>
      prev_message = false, -- disabled to avoid nil-callback error when pressing <S-Tab>
    },

    -- Performance & logging: reduce noise by default
    logging = {
      level = 'warn', -- 'debug' when you need detailed logs
      enable_metrics = false,
    },

    -- Notes:
    -- 1) Some of the fields above (generation, context, toggle_sticky, toggle_stream) are "semantic"
    --    configuration: they document the intended behavior and provide a place to wire plugin-specific
    --    options or helper functions. If the plugin does not provide a native field with the exact name,
    --    you can add wrapper code in your config to translate these settings to the provider API.
    -- 2) Start with the conservative generation settings above; increase temperature or max_tokens when you
    --    want more creative or longer outputs.
    -- 3) If you use a different copilot implementation (zbirenbaum/copilot.lua), integrate the two
    --    so completions and chat share auth/state where possible.
  },
}
