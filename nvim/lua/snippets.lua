local ls = require 'luasnip'
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node
local rep = require('luasnip.extras').rep

local function cl1()
  return s('cl1', {
    t "console.log('",
    i(1, 'variable'),
    t "', ",
    rep(1),
    t ');',
  })
end

ls.add_snippets('javascript', {
  cl1(),
})

ls.add_snippets('typescript', {
  cl1(),
})

ls.add_snippets('javascriptreact', {
  cl1(),
})

ls.add_snippets('typescriptreact', {
  cl1(),
})

ls.add_snippets('markdown', {
  s('h1', {
    t('# ' .. os.date '%Y %B %d'),
  }),
  s('h2', {
    ls.function_node(function()
      return '## ' .. os.date '%H:%M'
    end),
  }),
  -- s('h2', {
  --   t('## ' .. os.date '%H:%M'),
  -- }),
})
