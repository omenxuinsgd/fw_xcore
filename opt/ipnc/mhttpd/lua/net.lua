--引入函数库
cpp = require("cpp")
--引入json解析库
JSON = (loadfile "lua/json.lua")()

--http请求：http://127.0.0.1:10010/Api2/netaction 就会执行到netaction
function netaction(url, context)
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
    local tempfile = "./ping_result.txt"

    local command = "ping -c 4 " .. ip .. " > " .. tempfile
    -- 执行ping命令
    local status, output = os.execute(command)
    local file = io.open(tempfile, "r")
    if file then
        results = file:read("*a")
        file:close()
    end
    print(status, output, results)
    -- 解析ping结果
    local result = {
        ip = ip,
        status = 200,
        msg = "success",
        result = results
    }
    return JSON:encode(result)
end
