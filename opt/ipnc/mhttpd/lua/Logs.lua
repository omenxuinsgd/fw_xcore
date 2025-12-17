--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/test 就会执行到testaction
function Logsaction(url,context)
	json_table = JSON:decode(context)
	page = (json_table.page-1)*json_table.pagesize
	
  if(json_table.keyword~=nil and json_table.startTime == nil) then
		-- 搜素日志类型
		sqltxt = string.format("select * from Logs where type = \"%s\" order by time desc limit %d,%d;",json_table.keyword,page,json_table.pagesize)
		sql = string.format("select count(*) as total from Logs where type=\"%s\";",json_table.keyword)
	elseif(json_table.keyword==nil and json_table.startTime ~= nil) then
		-- 搜素时间%
		sqltxt = string.format("select * from Logs where datetime(time) between datetime('%s') and datetime('%s') limit %d,%d;",json_table.startTime,json_table.endTime, page,json_table.pagesize)
		sql = string.format("select count(*) as total from Logs where datetime(time) between datetime('%s') and datetime('%s');", json_table.startTime, json_table.endTime)
	elseif(json_table.keyword ~= nil and json_table.startTime ~= nil ) then
		-- 搜素类型+时间
		sqltxt = string.format("select * from Logs where type = \'%s\' and datetime(time) between datetime('%s') and datetime('%s') limit %d,%d;", json_table.keyword, json_table.startTime, json_table.endTime, page, json_table.pagesize)
		sql = string.format("select count(*) as total from Logs where type = \'%s\' and datetime(time) between datetime('%s') and datetime('%s') limit %d,%d;", json_table.keyword, json_table.startTime, json_table.endTime, page, json_table.pagesize)
	else
		--全部
		sqltxt = string.format("select * from Logs order by time desc limit %d,%d;",page,json_table.pagesize)
		sql = "select count(*) as total from Logs;"
	end
   -- print(sqltxt)
	 local info = cpp.sql_select(sqltxt)
	 data = cpp.sql_select(sql)
	 jtable=JSON:decode(data)
	 json_table=JSON:decode(info)
	 json_table["count"] = tonumber(jtable["data"][1]["total"])
   --返回必须是字符串
   return JSON:encode(json_table)
   --return xxx;
end