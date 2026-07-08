return {
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufWritePost", "InsertLeave" },
    config = function()
      local lint = require("lint")

      lint.linters_by_ft = {
        python = { "ruff" },
      }

      local function try_lint()
        local linters = lint.linters_by_ft[vim.bo.filetype]
        if not linters then
          return
        end

        local available = {}
        for _, name in ipairs(linters) do
          local linter = lint.linters[name]
          if linter and vim.fn.executable(linter.cmd) == 1 then
            table.insert(available, name)
          end
        end

        if #available > 0 then
          lint.try_lint(available)
        end
      end

      vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
        callback = try_lint,
      })
    end,
  },
}
