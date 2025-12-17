--引入函数库
cpp = require("cpp")
--引入json解析库
JSON = (loadfile "lua/json.lua")()

-- 检测操作系统类型
function get_os_type()
    local os_name = io.popen("uname -s 2>nul || echo Windows"):read("*l")
    if os_name == "Windows" then
        return "windows"
    elseif os_name:match("Linux") then
        return "linux"
    elseif os_name:match("Darwin") then
        return "macos"
    else
        -- 默认假设是Windows
        return "windows"
    end
end

-- Base64编码函数，用于将二进制数据转换为Base64字符串
function base64_encode(data)
    local b = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
    return ((data:gsub('.', function(x)
        local r, b = '', x:byte()
        for i = 8, 1, -1 do r = r .. (b % 2 ^ i - b % 2 ^ (i - 1) > 0 and '1' or '0') end
        return r;
    end) .. '0000'):gsub('%d%d%d?%d?%d?%d?', function(x)
        if (#x < 6) then return '' end
        local c = 0
        for i = 1, 6 do c = c + (x:sub(i, i) == '1' and 2 ^ (6 - i) or 0) end
        return b:sub(c + 1, c + 1)
    end) .. ({ '', '==', '=' })[#data % 3 + 1])
end

--http请求：http://127.0.0.1:10010/Api2/ping 就会执行到pingaction
function pingaction(url, context)
    -- 解析上下文获取IP地址
    local json_table = JSON:decode(context)
    local ip = json_table.ip

    -- 检查IP参数是否存在
    if not ip then
        local result = {
            status = 201,
            msg = "缺少IP参数"
        }
        return JSON:encode(result)
    end

    -- 检测操作系统类型
    local os_type = get_os_type()
    local command

    -- 根据操作系统设置ping命令
    if os_type == "windows" then
        command = "ping -n 3 " .. ip
    else
        -- Linux/macOS 使用 -c 参数
        command = "ping -c 3 " .. ip
    end

    -- 执行ping命令
    local handle = io.popen(command)
    local output = handle:read("*a")
    handle:close()
    print(output)
    -- 解析ping结果
    local result = {
        ip = ip,
        status = 200,
        response_time = nil,
        details = base64_encode(output),
        origin_output = output,
        os_type = os_type
    }

    -- 检查是否ping成功（根据操作系统类型使用不同的判断条件）
    if os_type == "windows" then
        -- Windows系统的ping输出格式
        if string.find(output, "0%% 丢失") or string.find(output, "0% packet loss") then
            result.success = true

            -- 提取响应时间（中文和英文格式）
            local min, max, avg = string.match(output, "最短 = (%d+)ms，最长 = (%d+)ms，平均 = (%d+)ms")
            if avg then
                result.response_time = tonumber(avg)
            else
                min, max, avg = string.match(output, "Minimum = (%d+)ms, Maximum = (%d+)ms, Average = (%d+)ms")
                if avg then
                    result.response_time = tonumber(avg)
                end
            end
        end
    else
        -- Linux/macOS系统的ping输出格式
        if string.find(output, "0%% packet loss") or string.find(output, "0% packet loss") then
            result.success = true

            -- 提取响应时间（Linux/macOS格式）
            local avg = string.match(output, "avg=(%d+%.?%d*)")
            if avg then
                result.response_time = tonumber(avg)
            else
                -- 尝试另一种格式
                avg = string.match(output, "average = (%d+%.?%d*)")
                if avg then
                    result.response_time = tonumber(avg)
                end
            end
        end
    end

    return JSON:encode(result)
end
