-- 导入函数库
cpp = require("cpp")
-- json解析库
JSON = (loadfile "lua/json.lua")()
Helper = (loadfile "lua/helper.lua")()
function getAlarmTypeaction(url,context)
	json = JSON:decode(context)
	local cur = Helper.isSet(json, 'page', 1)
	local pagesize = Helper.isSet(json, 'pagesize', 10)
	page = (cur - 1) * json.pagesize
	if json.keyword ~= nil then
		sqltxt = 'select a.*,b.name as algName,b.e_name as e_algName, c.fileName, c.path from AlarmType as a left join ChnType as b on a.belong=b.id left join AudioFiles as c on a.id=c.id where a.belong in (3,4,5,6) and a.name like "%'..json.keyword..'%" limit '..page..','..json.pagesize
		sql = "select count(*) as total,name from AlarmType where belong in (3,4,5,6) and name like '%"..json.keyword.."%'"
		data = cpp.sql_select(sql)
	else
		sqltxt = string.format('select a.*,b.name as algName,b.e_name as e_algName, c.fileName, c.path from AlarmType as a left join ChnType as b on a.belong=b.id left join AudioFiles as c on a.id=c.id where a.belong in (3,4,5,6) limit %d,%d',page, json.pagesize)
		data = cpp.sql_select("select count(*) as total from AlarmType where belong in (3,4,5,6)")
	end
	jtable = JSON:decode(data)
	local info = cpp.sql_select(sqltxt)
	json_table = JSON:decode(info)
	print(data,info,sqltxt,sql)
	json_table["count"] = tonumber(jtable["data"][1]["total"])
	return JSON:encode(json_table)
end
