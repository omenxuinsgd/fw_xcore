--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/test 就会执行到testaction
function getModbusaction(url,context)
	 json = JSON:decode(context)
	 page = (json.page - 1) * json.pagesize
   sqltxt = string.format("select * from Modbus limit %d,%d;",page,json.pagesize)
	 data = cpp.sql_select("select count(*) as total from Modbus;")
	 jdata = JSON:decode(data)
   local info = cpp.sql_select(sqltxt)
	 json_table = JSON:decode(info)
	 json_table["count"] = tonumber(jdata["data"][1]["total"])
	 return JSON:encode(json_table)
end