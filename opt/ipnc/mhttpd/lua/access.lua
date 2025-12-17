-- 引入函数库
cpp = require("cpp")
-- 引入JSON解析库
JSON = (loadfile "lua/json.lua")()

function accessaction(url, context)
	data = JSON:decode(context)
	page = (data.page - 1) * data.pagesize
	sqltxt = string.format("select * from Persons where list=%d limit %d,%d;", data.list, page, data.pagesize)
	sqltotal = string.format("select count(*) as total from Persons where list=%d;", data.list)
	local list = cpp.sql_select(sqltxt)
	local total = cpp.sql_select(sqltotal)
	local d = JSON:decode(total)["data"]
	jsonstr = {}
	jsonstr["status"] = 200
	jsonstr["total"] = tonumber(d[1]["total"])
	jsonstr["list"] = {}
	if(JSON:decode(list)["data"] ~=nil) then
		jsonstr["list"] = JSON:decode(list)["data"]
	end
	return JSON:encode(jsonstr)
end