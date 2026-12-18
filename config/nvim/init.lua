vim.lsp.enable("pyright")

-- local set = vim.api.nvim.set_keymap
-- local ns = { noremap = true, silent = true }


vim.g.mapleader = " "
vim.keymap.set("i", "ii", "<Esc>")
vim.keymap.set("i", "jj", "<Esc>")

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        local opts = { buffer = args.buf }
        vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
        vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
        vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
        vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
    end,
})

vim.diagnostic.config({
    virtual_text = true,
})
-- Window navigation with Alt+arrow
vim.keymap.set("n", "<A-h>", "<C-w>h", { silent = true })
vim.keymap.set("n", "<A-j>", "<C-w>j", { silent = true })
vim.keymap.set("n", "<A-k>", "<C-w>k", { silent = true })
vim.keymap.set("n", "<A-l>", "<C-w>l", { silent = true })

-- Also work in terminal mode
vim.keymap.set("t", "<A-h>", "<C-w>h", { silent = true })
vim.keymap.set("t", "<A-j>", "<C-w>j", { silent = true })
vim.keymap.set("t", "<A-k>", "<C-w>k", { silent = true })
vim.keymap.set("t", "<A-l>", "<C-w>l", { silent = true })

-- Essential dev settings
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true
vim.opt.clipboard = "unnamedplus"
vim.opt.completeopt = "menu,menuone,noselect"

-- Quick save with Ctrl+S
vim.keymap.set("n", "<C-s>", "<cmd>w<CR>", { silent = true })
vim.keymap.set("i", "<C-s>", "<cmd>w<CR>", { silent = true })
vim.keymap.set("v", "<C-s>", "<cmd>w<CR>", { silent = true })

-- Auto-resize windows (hold Alt+Shift+arrow to resize)
vim.keymap.set("n", "<A-H>", "<C-w><", { silent = true })
vim.keymap.set("n", "<A-J>", "<C-w>-", { silent = true })
vim.keymap.set("n", "<A-K>", "<C-w>+", { silent = true })
vim.keymap.set("n", "<A-L>", "<C-w>>", { silent = true })
