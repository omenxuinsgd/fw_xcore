-- 引入函数库
cpp = require("cpp")
-- 引入JSON解析库
JSON = (loadfile "lua/json.lua")()

function portraitLibaction(url, context)
	data = JSON:decode(context)
	if(data.page ~= -1) then
		page = (data.page - 1) * data.pagesize
		sqltxt = string.format("select * from PortraitLibrary limit %d,%d;", page, data.pagesize)
	else
		sqltxt = string.format("select * from PortraitLibrary;")
	end
	sqltotal = string.format("select count(*) as total from PortraitLibrary;")
	local list = cpp.sql_select(sqltxt)
	local total = cpp.sql_select(sqltotal)
	local d = JSON:decode(total)["data"]
	jsonstr = {}
	jsonstr["status"] = 200
	jsonstr["total"] = tonumber(d[1]["total"])
	jsonstr["list"] = {}
	json_table = JSON:decode(list)
	if(json_table["count"]>0) then
		for i = 1, #json_table['data'] do
			sqltxt = string.format("select * from Persons where list = %d", tonumber(json_table["data"][i]["idx"]))
			ret = cpp.sql_select(sqltxt)
			dataInfo = JSON:decode(ret)
			json_table["data"][i]["size"] = dataInfo["count"]
			json_table["data"][i]["id"] = tonumber(json_table["data"][i]["id"])
			json_table["data"][i]["idx"] = tonumber(json_table["data"][i]["idx"])
		end
	end
	if(json_table["data"] ~=nil) then
		jsonstr["list"] = json_table["data"]
	end
	return JSON:encode(jsonstr)
end