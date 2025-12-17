--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function getAlertcapLimitaction(url,context)
   --return info;
   json_table=JSON:decode(context)
	 if(json_table.time ~= nil) then
		s = "select *,strftime(\'%s\',time, 'utc') as ctime from "
		ss = string.format("\"%s\" where target != 'origin' and ctime>=\"%s\" and datetime(time) > datetime('2000-01-01') order by time desc limit %d;",json_table.table,json_table.time,json_table.limit)
		sqltxt = s..ss
		if(json_table.table == 'Alertcap') then
			t = string.format("select count(*) as total from %s where target != 'origin'",json_table.table)
		else
			t = string.format("select count(*) as total from %s",json_table.table)
		end
		tt = " and strftime('%Y-%m-%d', datetime('now')) = strftime('%Y-%m-%d',time);"
		sqltotal = t..tt
	 else
		if(json_table.table == 'Alertcap') then
			sqltxt = string.format("select * from %s where target!='origin' order by time desc limit %d;", json_table.table, json_table.limit)
			sqltotal = string.format("select count(*) as total from %s where target != 'origin'", json_table.table)
		else
			sqltxt = string.format("select * from %s order by time desc limit %d;", json_table.table, json_table.limit)
			sqltotal = string.format("select count(*) as total from %s", json_table.table)
		end
	 end
	 
	 local total = cpp.sql_select(sqltotal)
	 local info=cpp.sql_select(sqltxt)
	 jsonstr = {}
	 jsonstr["status"] = 200
	 jsonstr["count"] = tonumber(JSON:decode(total)["data"][1]["total"])
	 -- jsonstr["sql"] = sqltotal
	 jsonstr["data"] = JSON:decode(info)["data"]
   --返回必须是字符串
   return JSON:encode(jsonstr)
end