return {
    "coder/claudecode.nvim",
    dependencies = { "folke/snacks.nvim" },
    lazy = false,
    config = function()
        -- session name = cwd with every non-alphanumeric char replaced by '-' (no leading '-')
        local name = vim.fn.getcwd():gsub("[^%w]", "-"):gsub("^%-+", "")
        -- start the background session if it does not exist yet, then attach
        require("claudecode").setup({
            -- script name contains "claude" so the TermOpen autocmd below matches the buffer name
            terminal_cmd = vim.fn.expand("~/.local/bin/claude-attach-or-start") .. " " .. name,
        })

        -- send selection and add buffer
        vim.api.nvim_create_user_command("ClaudeCodeSendAndAdd", function()
            -- capture the path first: ClaudeCodeSend focuses the terminal, where `%` is empty
            local file = vim.fn.expand("%:p")
            vim.cmd("ClaudeCodeSend")
            -- ClaudeCodeSend runs via vim.schedule; add after it so focus isn't stolen first
            if file ~= "" then
                vim.defer_fn(function()
                    vim.cmd("ClaudeCodeAdd " .. vim.fn.fnameescape(file))
                end, 100)
            end
        end, { range = true })

        -- Neovim only forwards focus events to a terminal buffer while it is in terminal mode, but
        -- ESC leaves that mode; hand them to pty-focus-nudge (which strips them) ourselves
        vim.api.nvim_create_autocmd({ "FocusGained", "VimResume" }, {
            callback = function()
                for _, buf in ipairs(vim.api.nvim_list_bufs()) do
                    local job = vim.b[buf].terminal_job_id
                    if job and vim.api.nvim_buf_get_name(buf):lower():match("claude") then
                        vim.api.nvim_chan_send(job, "\27[I")
                    end
                end
            end,
            desc = "Forward focus-in to the pty-focus-nudge wrapper",
        })

        -- add ESC to exit terminal mode in Claude buffers
        vim.api.nvim_create_autocmd("TermOpen", {
            callback = function(args)
                -- use the event's buffer: under snacks the current buffer may not be the terminal
                local buf = args.buf
                local bufname = vim.api.nvim_buf_get_name(buf)
                if bufname and bufname ~= "" and
                   (bufname:match("claude") or bufname:match("Claude")) then
                    -- connect the attached session to this nvim every time the terminal opens
                    local job = vim.b[buf].terminal_job_id or vim.bo[buf].channel
                    vim.defer_fn(function()
                        -- skip if attach failed and the process already exited
                        if job and job > 0 and vim.fn.jobwait({ job }, 0)[1] == -1 then
                            vim.api.nvim_chan_send(job, "/ide\r")
                        end
                    end, 1500)
                    -- map ESC to exit terminal mode in Claude buffers
                    vim.keymap.set("t", "<ESC>", "<C-\\><C-n>", {
                        buffer = buf,
                        nowait = true,
                        desc = "Exit terminal mode in Claude buffer"
                    })
                end
            end,
            desc = "Setup Claude terminal buffer keymaps"
        })
    end,
    keys = {
        { "<A-l>", "<cmd>ClaudeCode<cr>", desc = "Claude attach session" },
        { "<A-l>", "<C-\\><C-n><cmd>ClaudeCode<cr>", desc = "Toggle Claude", mode = "t" },
        { "<A-;>", "<cmd>ClaudeCodeSendAndAdd<cr>", desc = "Add and send selection", mode = "v" },
    },
}
