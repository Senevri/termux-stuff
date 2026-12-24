-- ============================================================================
-- Neovim Configuration - Lightweight IDE, No Plugins
-- Target: Neovim 0.12+
-- ============================================================================

-- -----------------------------------------------------------------------------
-- Core settings
-- -----------------------------------------------------------------------------

vim.g.mapleader = " "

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
vim.opt.completeopt = "menu,menuone,noselect,popup"

vim.opt.mouse = "a"
vim.opt.undofile = true
vim.opt.signcolumn = "yes"
vim.opt.termguicolors = true

vim.opt.path:append("**")
vim.opt.wildmenu = true
vim.opt.wildmode = "longest:full,full"

vim.opt.wildignore:append({
    "*/.git/*",
    "*/__pycache__/*",
    "*/node_modules/*",
    "*/.venv/*",
    "*/venv/*",
})

-- -----------------------------------------------------------------------------
-- Basic mappings
-- -----------------------------------------------------------------------------

vim.keymap.set("i", "ii", "<Esc>")
vim.keymap.set("i", "jj", "<Esc>")

-- Quick save
vim.keymap.set({ "n", "i", "v" }, "<C-s>", "<cmd>write<CR>", {
    silent = true,
    desc = "Save file",
})

-- Window navigation
for _, mode in ipairs({ "n", "t" }) do
    vim.keymap.set(mode, "<A-h>", "<C-w>h", { silent = true })
    vim.keymap.set(mode, "<A-j>", "<C-w>j", { silent = true })
    vim.keymap.set(mode, "<A-k>", "<C-w>k", { silent = true })
    vim.keymap.set(mode, "<A-l>", "<C-w>l", { silent = true })
end

-- Window resizing
vim.keymap.set("n", "<A-H>", "<C-w><", { silent = true })
vim.keymap.set("n", "<A-J>", "<C-w>-", { silent = true })
vim.keymap.set("n", "<A-K>", "<C-w>+", { silent = true })
vim.keymap.set("n", "<A-L>", "<C-w>>", { silent = true })

-- -----------------------------------------------------------------------------
-- Diagnostics
-- -----------------------------------------------------------------------------

vim.diagnostic.config({
    virtual_text = true,
    signs = true,
    underline = true,
    update_in_insert = false,
    severity_sort = true,
    float = {
        border = "rounded",
        source = "if_many",
    },
})

vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, {
    desc = "Previous diagnostic",
})

vim.keymap.set("n", "]d", vim.diagnostic.goto_next, {
    desc = "Next diagnostic",
})

vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, {
    desc = "Show line diagnostics",
})

vim.keymap.set("n", "<leader>q", vim.diagnostic.setqflist, {
    desc = "Diagnostics to quickfix",
})

vim.keymap.set("n", "<leader>Q", vim.diagnostic.setloclist, {
    desc = "Diagnostics to location list",
})

-- -----------------------------------------------------------------------------
-- LSP
-- -----------------------------------------------------------------------------

vim.lsp.enable("pyright")

local lsp_group = vim.api.nvim_create_augroup("UserLspConfig", {
    clear = true,
})

vim.api.nvim_create_autocmd("LspAttach", {
    group = lsp_group,

    callback = function(args)
        local buf = args.buf
        local client = vim.lsp.get_client_by_id(args.data.client_id)

        if not client then
            return
        end

        local function map(mode, lhs, rhs, description)
            vim.keymap.set(mode, lhs, rhs, {
                buffer = buf,
                silent = true,
                desc = description,
            })
        end

        -- Inside LspAttach (after checking `client`):
        nap("n", "<leader>ih", function()
            local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = buf })
            vim.lsp.inlay_hint.enable(not enabled, { bufnr = buf })
            vim.notify("Inlay hints: " .. (enabled and "OFF" or "ON"))
        end, "Toggle inlay hints")

        map("n", "<leader>li", function()
            local names = {}
            for _, c in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
                table.insert(names, c.name)
            end
            vim.notify("LSP: " .. (#names > 0 and table.concat(names, ", ") or "none"))
        end, "List attached LSP clients")

        -- Navigation
        map("n", "K", vim.lsp.buf.hover, "Hover documentation")
        map("n", "gd", vim.lsp.buf.definition, "Go to definition")
        map("n", "gr", vim.lsp.buf.references, "References")
        map("n", "gt", vim.lsp.buf.type_definition, "Type definition")
        map("n", "gi", vim.lsp.buf.implementation, "Implementation")

        -- Refactoring
        map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
        map("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")

        -- Symbols
        map("n", "<leader>ws", vim.lsp.buf.workspace_symbol, "Workspace symbols")
        map("n", "<leader>ds", vim.lsp.buf.document_symbol, "Document symbols")

        -- Signature help
        map("n", "<leader>sh", vim.lsp.buf.signature_help, "Signature help")
        map("i", "<C-k>", vim.lsp.buf.signature_help, "Signature help")

        -- Native LSP completion
        if client:supports_method("textDocument/completion", buf) then
            vim.lsp.completion.enable(true, client.id, buf, {
                autotrigger = true,
            })
        end

        -- Formatting
        if client:supports_method("textDocument/formatting", buf) then
            map("n", "<leader>f", function()
                vim.lsp.buf.format({
                    bufnr = buf,
                    async = true,
                    filter = function(format_client)
                        return format_client.id == client.id
                    end,
                })
            end, "Format buffer")
        end

        -- Inlay hints
        if client:supports_method("textDocument/inlayHint", buf) then
            vim.lsp.inlay_hint.enable(true, {
                bufnr = buf,
            })
        end
    end,
})

-- Completion menu controls
vim.keymap.set("i", "<C-Space>", function()
    vim.lsp.completion.get()
end, {
    silent = true,
    desc = "Trigger completion",
})

vim.keymap.set("i", "<Tab>", function()
    if vim.fn.pumvisible() == 1 then
        return "<C-n>"
    end
    return "<Tab>"
end, {
    expr = true,
    silent = true,
})

vim.keymap.set("i", "<S-Tab>", function()
    if vim.fn.pumvisible() == 1 then
        return "<C-p>"
    end
    return "<S-Tab>"
end, {
    expr = true,
    silent = true,
})

vim.keymap.set("i", "<CR>", function()
    if vim.fn.pumvisible() == 1 then
        return "<C-y>"
    end
    return "<CR>"
end, {
    expr = true,
    silent = true,
})

-- -----------------------------------------------------------------------------
-- Project search (requires ripgrep)
-- -----------------------------------------------------------------------------

if vim.fn.executable("rg") == 1 then
    vim.opt.grepprg = "rg --vimgrep --smart-case"
    vim.opt.grepformat = "%f:%l:%c:%m"
end

vim.keymap.set("n", "<leader>fg", function()
    if vim.fn.executable("rg") ~= 1 then
        vim.notify("ripgrep (rg) is not installed", vim.log.levels.ERROR)
        return
    end

    vim.ui.input({ prompt = "Search: " }, function(query)
        if query and query ~= "" then
            vim.cmd("silent grep! " .. vim.fn.shellescape(query))
            vim.cmd("copen")
        end
    end)
end, {
    desc = "Search project",
})

vim.keymap.set("n", "<leader>fl", "<cmd>copen<CR>", {
    desc = "Open quickfix",
})

vim.keymap.set("n", "<leader>fn", "<cmd>cnext<CR>", {
    desc = "Next search result",
})

vim.keymap.set("n", "<leader>fp", "<cmd>cprev<CR>", {
    desc = "Previous search result",
})

vim.keymap.set("n", "<leader>cc", "<cmd>cclose<CR>", {
    desc = "Close quickfix",
})

-- -----------------------------------------------------------------------------
-- File navigation
-- -----------------------------------------------------------------------------

vim.keymap.set("n", "<leader>e", "<cmd>Explore<CR>", {
    desc = "File explorer",
})

vim.keymap.set("n", "<leader>E", "<cmd>Vexplore<CR>", {
    desc = "File explorer vertical split",
})

vim.keymap.set("n", "<leader>ff", function()
    vim.ui.input({ prompt = "Find file: " }, function(name)
        if name and name ~= "" then
            vim.cmd("find " .. vim.fn.fnameescape(name))
        end
    end)
end, {
    desc = "Find file",
})

-- -----------------------------------------------------------------------------
-- Terminal
-- -----------------------------------------------------------------------------

vim.keymap.set("n", "<leader>t", "<cmd>botright split | terminal<CR>", {
    desc = "Open terminal",
})

vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", {
    desc = "Leave terminal mode",
})

-- -----------------------------------------------------------------------------
-- Build and test
-- -----------------------------------------------------------------------------

vim.keymap.set("n", "<leader>m", "<cmd>make<CR>", {
    desc = "Run make",
})

-- -----------------------------------------------------------------------------
-- Git helpers
-- -----------------------------------------------------------------------------

vim.keymap.set("n", "<leader>gs", "<cmd>!git status<CR>", {
    desc = "Git status",
})

vim.keymap.set("n", "<leader>gd", "<cmd>!git diff<CR>", {
    desc = "Git diff",
})

vim.keymap.set("n", "<leader>gl", "<cmd>!git log --oneline -15<CR>", {
    desc = "Git log",
})

-- -----------------------------------------------------------------------------
-- Editing helpers
-- -----------------------------------------------------------------------------

-- Clear search highlighting without overriding Escape.
vim.keymap.set("n", "<leader>/", "<cmd>nohlsearch<CR>", {
    desc = "Clear search highlighting",
})

-- Keep selection after indenting.
vim.keymap.set("v", "<", "<gv")
vim.keymap.set("v", ">", ">gv")

-- Center cursor after jumps.
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")


-- HELP

-- Outside LspAttach: open your cheatsheet in a right split
vim.keymap.set("n", "<leader>?", function()
    local doc = vim.fn.stdpath("config") .. "/KEYBINDS.md"
    if vim.fn.filereadable(doc) == 1 then
        vim.cmd("rightbelow vsplit " .. vim.fn.fnameescape(doc))
        vim.bo.readonly = true
    else
        vim.notify("Missing " .. doc, vim.log.levels.WARN)
    end
end, { desc = "Open keybinds cheatsheet" })

-- ============================================================================
-- End
-- ============================================================================
