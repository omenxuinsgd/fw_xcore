--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/getMedicalLimit 就会执行到getMedicalLimitaction
function getMedicalLimitaction(url,context)
   --return info;
   json_table=JSON:decode(context)
	 if(json_table.time ~= nil) then
		s = "select *,strftime(\'%s\',createTime, 'utc') as ctime from "
		ss = string.format("\"%s\" where ctime>=\"%s\" and datetime(createTime) > datetime('2000-01-01') limit %d;",json_table.table,json_table.time,json_table.limit)
		sqltxt = s..ss
	 else
		sqltxt = string.format("select * from %s order by createTime desc limit %d;", json_table.table, json_table.limit)
	 end
	
	 t = string.format("select count(*) as total from %s",json_table.table)
	 tt = " where strftime('%Y-%m-%d', datetime('now')) = strftime('%Y-%m-%d',createTime);"
	 sqltotal = t..tt
	 local total = cpp.sql_select(sqltotal)
	 local info=cpp.sql_select(sqltxt)
	 jsonstr = {}
	 jsonstr["status"] = 200
	 if(JSON:decode(total)['count'] > 0) then
		 jsonstr["count"] = tonumber(JSON:decode(total)["data"][1]["total"])
		else
		 jsonstr['count'] = 0
	 end
	 -- jsonstr["sql"] = sqltotal
	 -- jsonstr["sqlinfo"] = info
	 jsonstr["data"] = JSON:decode(info)["data"]
   --返回必须是字符串
   return JSON:encode(jsonstr)
end