function CopyErrorUnderCursor()
  local bufnr = vim.api.nvim_get_current_buf()
  local cursor_pos = vim.api.nvim_win_get_cursor(0)
  local lnum = cursor_pos[1] - 1 -- Текущая строка (0-based)
  local col = cursor_pos[2] -- Текущая колонка (0-based)

  -- Получаем все диагностики на текущей строке
  local diagnostics = vim.diagnostic.get(bufnr, { lnum = lnum })
  if #diagnostics == 0 then
    return
  end

  -- Фильтруем диагностики, попадающие под курсор
  local relevant_diags = {}
  for _, diag in ipairs(diagnostics) do
    local end_col = diag.end_col or diag.col
    if diag.col <= col and col <= end_col then
      table.insert(relevant_diags, diag)
    end
  end
  if #relevant_diags == 0 then
    return
  end

  -- Копируем сообщение первой найденной диагностики
  local message = relevant_diags[1].message
  vim.fn.setreg('+', message) -- Копируем в системный буфер
  vim.notify('Скопировано: ' .. message, vim.log.levels.INFO)
end

-- Настройка горячей клавиши (например <leader>e)
vim.keymap.set('n', '<leader>e', CopyErrorUnderCursor, { desc = 'Copy error under cursor' })
