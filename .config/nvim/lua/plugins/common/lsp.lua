local M = {}

local opts = { noremap = true, silent = true }
vim.keymap.set('n', '<space>e', vim.diagnostic.open_float, opts)
vim.keymap.set('n', '[d', vim.diagnostic.goto_prev, opts)
vim.keymap.set('n', ']d', vim.diagnostic.goto_next, opts)
vim.keymap.set('n', '<space>q', vim.diagnostic.setloclist, opts)

vim.diagnostic.config({
    virtual_text = true,
    signs = true,
    underline = true,
    update_in_insert = false,
    severity_sort = true,
})

-- Use an on_attach function to only map the following keys
-- after the language server attaches to the current buffer
M.on_attach = function(client, bufnr)
    require("lsp-format").on_attach(client)
    -- Enable completion triggered by <c-x><c-o>
    vim.bo[bufnr].omnifunc = 'v:lua.vim.lsp.omnifunc'

    -- Enable inlay hints if supported
    if client:supports_method("textDocument/inlayHint", { bufnr = bufnr }) then
        vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
    end

    -- Mappings.
    -- See `:help vim.lsp.*` for documentation on any of the below functions
    local bufopts = { noremap = true, silent = true, buffer = bufnr }
    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, bufopts)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, bufopts)
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, bufopts)
    vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, bufopts)
    vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, bufopts)
    vim.keymap.set('n', '<space>wa', vim.lsp.buf.add_workspace_folder, bufopts)
    vim.keymap.set('n', '<space>wr', vim.lsp.buf.remove_workspace_folder, bufopts)
    vim.keymap.set('n', '<space>wl', function()
        print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, bufopts)
    vim.keymap.set('n', '<space>D', vim.lsp.buf.type_definition, bufopts)
    vim.keymap.set('n', '<space>rn', vim.lsp.buf.rename, bufopts)
    vim.keymap.set('n', '<space>ca', vim.lsp.buf.code_action, bufopts)
    vim.keymap.set('n', 'gr', vim.lsp.buf.references, bufopts)
end

M.lsp_flags = {
    -- This is the default in Nvim 0.7+
    debounce_text_changes = 150,
}

local capabilities = vim.lsp.protocol.make_client_capabilities()
M.capabilities = function()
    return require('cmp_nvim_lsp').default_capabilities(capabilities)
end

M.common = function()
    local lspconfig = require('lspconfig')
    local lsps = {
        'clangd',
        'gopls',
        'cmake',
        'jedi_language_server',
        'marksman',
        'csharp_ls',
        -- 'pyright',
        'ruff',
        'ts_ls',
        'groovyls',
    }

    for _, lsp in ipairs(lsps) do
        vim.lsp.config(lsp, {
            on_attach = M.on_attach,
            flags = M.lsp_flags,
            capabilities = M.capabilities()
        })
    end
    vim.lsp.enable(lsps)

    vim.lsp.config('lua_ls', {
        on_attach = M.on_attach,
        flags = M.lsp_flags,
        capabilities = M.capabilities(),
        settings = {
            Lua = {
                runtime = {
                    -- Tell the language server which version of Lua you're using (most likely LuaJIT in the case of Neovim)
                    version = 'LuaJIT',
                },
                diagnostics = {
                    -- Get the language server to recognize the `vim` global
                    globals = { 'vim' },
                },
                workspace = {
                    -- Make the server aware of Neovim runtime files
                    library = vim.api.nvim_get_runtime_file("", true),
                },
                -- Do not send telemetry data containing a randomized but unique identifier
                telemetry = {
                    enable = false,
                },
            },
        },
    })

    vim.lsp.config('gopls', {
        on_attach = M.on_attach,
        flags = M.lsp_flags,
        capabilities = M.capabilities(),
        settings = {
            gopls = {
                buildFlags = { "-tags=sql_integration,test_e2e" },
            }
        }
    })

    vim.lsp.config('fstar', {
        on_attach = M.on_attach,
        flags = M.lsp_flags,
        capabilities = M.capabilities(),
        cmd = { '/home/ghutton/.opam/default/bin/fstar.exe', '--lsp' },
        filetypes = { 'fstar' },
        root_markers = { 'Makefile', '.fstar-root', '.git' },
    })

    vim.lsp.enable({ 'lua_ls', 'fstar' })
end

return M
