-- 引入函数库
cpp = require("cpp")
-- 引入JSON解析库
JSON = (loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
function testaction(url, context)
	local res = cpp.sql_noselect('delete from Logs where id = 231')
	if(res == 1) then
		i18n.addLog('操作','删除ID为231的记录','localhost')
	end
	return i18n.response(200, '成功', {})
end