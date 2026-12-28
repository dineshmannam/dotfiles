-- Go additions on top of the lang.go and test.core extras.

-- Switch between foo.go and foo_test.go. A missing file opens as a new buffer.
local function go_alternate()
  local file = vim.api.nvim_buf_get_name(0)
  local alt
  if file:match("_test%.go$") then
    alt = file:gsub("_test%.go$", ".go")
  else
    alt = file:gsub("%.go$", "_test.go")
  end
  vim.cmd.edit(vim.fn.fnameescape(alt))
end

-- Run `go vet ./...` from the module root and load the findings into quickfix.
local function go_vet()
  local root = vim.fs.root(0, "go.mod")
  if not root then
    vim.notify("No go.mod found", vim.log.levels.WARN)
    return
  end
  local result = vim.system({ "go", "vet", "./..." }, { cwd = root, text = true }):wait()
  local lines = vim.split((result.stdout or "") .. (result.stderr or ""), "\n", { trimempty = true })
  -- go vet prints paths relative to the module root; make them absolute so quickfix finds them.
  for i, line in ipairs(lines) do
    if line:match("^[^#%s][^:]*%.go:%d+") then
      lines[i] = vim.fs.joinpath(root, (line:gsub("^%./", "")))
    end
  end
  vim.fn.setqflist({}, " ", { title = "go vet", lines = lines, efm = "%-G#%.%#,%f:%l:%c: %m,%f:%l: %m" })
  if #vim.fn.getqflist() == 0 then
    vim.notify("go vet: no findings")
  else
    vim.cmd("copen")
  end
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("go_keymaps", { clear = true }),
  pattern = "go",
  callback = function(ev)
    vim.keymap.set("n", "<leader>ct", go_alternate, { buffer = ev.buf, desc = "Go Test File Toggle" })
    vim.keymap.set("n", "<leader>cV", go_vet, { buffer = ev.buf, desc = "Go Vet" })
  end,
})

return {
  {
    "nvim-neotest/neotest",
    optional = true,
    opts = {
      adapters = {
        ["neotest-golang"] = {
          -- Match `go test -race ./...` and never use cached results. This is the neotest-golang
          -- default today; it is pinned here so -race stays if the default changes.
          go_test_args = { "-v", "-race", "-count=1" },
        },
      },
    },
  },
}
