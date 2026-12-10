-- print("plugin/terminal.lua loaded")
vim.keymap.set("n", "<leader>t", function()
    -- local cwd = vim.fn.expand('%:p:h')
    vim.cmd.tabnew()
    vim.fn.jobstart(vim.o.shell, { term = true, cwd = os.getenv("PWD") })
    vim.cmd.startinsert()
end)

local M = {}
M.send_color = function()
    local buf = vim.api.nvim_create_buf(false, true) -- will create a "scratch" buffer
    vim.cmd.tabnew()
    vim.api.nvim_win_set_buf(0, buf)

    local chan = vim.api.nvim_open_term(buf, {})
    vim.api.nvim_chan_send(chan, "\27[31mred\27[0m  \27[1;32mbold green\27[0m\r\n")
end

if false then
    M.mini_lua_repl = function()
        local buf = vim.api.nvim_create_buf(false, true)
        vim.cmd.tabnew()
        vim.api.nvim_win_set_buf(0, buf)

        local line = ""
        local chan
        chan = vim.api.nvim_open_term(buf, {
            on_input = function(_, _, _, data)
                for c in data:gmatch(".") do
                    if c == "\r" then -- Enter：执行这一行
                        vim.api.nvim_chan_send(chan, "\r\n")
                        local ok, res = pcall(function()
                            return vim.inspect(load("return " .. line)())
                        end)
                        local out = ok and res or ("\27[31m" .. tostring(res) .. "\27[0m")
                        vim.api.nvim_chan_send(chan, out:gsub("\n", "\r\n") .. "\r\n> ")
                        line = ""
                    elseif c == "\127" then -- Backspace：删一个字符
                        if #line > 0 then
                            line = line:sub(1, -2)
                            vim.api.nvim_chan_send(chan, "\b \b") -- 光标左移、用空格盖掉、再左移
                        end
                    else                                      -- 普通字符：存下来并回显
                        line = line .. c
                        vim.api.nvim_chan_send(chan, c)
                    end
                end
            end,
        })


        vim.api.nvim_chan_send(chan, "> ")
        vim.cmd.startinsert()
    end
end

return M
