-- 引入函数库
cpp = require("cpp")
-- 引入json解析库
JSON = (loadfile "lua/json.lua")()
-- 引入国际化文件
i18n = (loadfile "lua/I18n.lua")()
function exportDataTargetaction(url, context)
	json_table = JSON:decode(context)
	i18n.setLocale(json_table.lang)
	jsonstr = {}
	if(json_table == nil) then
		jsonstr["status"] = 201
		jsonstr["msg"] = i18n.t("ParamsError")
	end
	if(json_table.page ~= nil) then
		page = (json_table.page-1)*json_table.pagesize
		sql = string.format("select * from %s where target=\"%s\" limit %d, %d;", json_table.table, json_table.target, page, json_table.pagesize)
		sqltotal = string.format("select count(*) as total from %s where target = \"%s\";", json_table.table, json_table.target)
		t_res = cpp.sql_select(sqltotal)
		-- print('-------', t_res)
		jsonstr["total"] = tonumber(JSON:decode(t_res)['data'][1]["total"])
	else
		sql = string.format("select * from %s where target = \"%s\";", json_table.table, json_table.target)
	end
	res = cpp.sql_select(sql)
	-- print('----------------',res)
	jsonstr["status"] = 200
	jsonstr["msg"] = i18n.t('Suc')
	-- jsonstr["params"] = json_table
	jsonstr["data"] = JSON:decode(res)["data"]
	return JSON:encode(jsonstr)
end