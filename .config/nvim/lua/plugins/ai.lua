-- AI integrations. OpenCode is the primary surface; snacks.nvim provides
-- the side-panel toggle and the ask() prompt used by opencode.nvim.
return {
    {
        'folke/snacks.nvim',
        priority = 1000,
        lazy = false,
        opts = {
            terminal = {
                enabled = true,
                win = {
                    position = 'right',
                    enter = false,
                    width = 0.40,
                },
            },
            input = {
                enabled = true,
            },
        },
    },

    {
        'nickjvandyke/opencode.nvim',
        -- Latest stable supports OpenCode v1 (installed: 1.19.4).
        -- The 'main' branch tracks OpenCode v2.
        version = '*',
        dependencies = {
            'folke/snacks.nvim',
        },
        config = function()
            local opencode_cmd = 'opencode'
            local term_opts = {
                win = {
                    position = 'right',
                    enter = false,
                    width = 0.40,
                },
            }

            vim.g.opencode_opts = {
                server = {
                    -- Open OpenCode in the snacks side panel when a server
                    -- is needed and none is running.
                    start = function()
                        require('snacks.terminal').open(opencode_cmd, term_opts)
                    end,
                },
            }

            vim.keymap.set({ 'n', 't' }, '<leader>oo', function()
                require('snacks.terminal').toggle(opencode_cmd, term_opts)
            end, { desc = 'Toggle OpenCode' })
            vim.keymap.set({ 'n', 'x' }, '<leader>oa', function()
                require('opencode').ask('@this: ')
            end, { desc = 'Ask OpenCode' })
            vim.keymap.set({ 'n', 'x' }, '<leader>os', function()
                require('opencode').select()
            end, { desc = 'OpenCode actions' })
            vim.keymap.set({ 'n', 'x' }, 'go', function()
                return require('opencode').operator('@this')
            end, { expr = true, desc = 'Send range to OpenCode' })
            vim.keymap.set('n', 'goo', function()
                return require('opencode').operator('@this') .. '_'
            end, { expr = true, desc = 'Send line to OpenCode' })

            require('which-key').add({
                { '<leader>o', group = 'OpenCode' },
                { '<leader>oo', desc = 'Toggle' },
                { '<leader>oa', desc = 'Ask' },
                { '<leader>os', desc = 'Select' },
            })
        end,
    },
}
