--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function getOneFacecapaction(url,context)
   --return info;
   json_table=JSON:decode(context)
	 s = "select *,strftime(\'%s\',time, 'utc') as ctime from "
   ss = string.format("\"%s\" where target <> 'origin' and ctime>=\"%s\" and datetime(time) > datetime('2000-01-01') limit %d,%d ;",json_table.table,json_table.time,json_table.limit,json_table.size)
   -- ss = string.format(" where ctime>=\"%s\" limit 10 ;",json_table.time)
	 sqltxt = s..ss
	 
	 -- new--> SELECT *,strftime('%s',time,'utc') as ctime FROM Alertcap WHERE ctime > '1680947527' and datetime(time) > datetime('2000-01-01') limit 0,1 ;
	 
   local info=cpp.sql_select(sqltxt)
	 
   --返回必须是字符串
   return info
   --JSON:encode(json_table)
   --return xxx;
end