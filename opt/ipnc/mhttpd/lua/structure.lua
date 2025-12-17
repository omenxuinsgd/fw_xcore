--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/system 就会执行到systemaction
function structureaction(url,context)
   --返回的是字符串
   local info = cpp.sql_select("select * from AlarmType where belong=2;");
   --return info;
   json_table=JSON:decode(info)
	 if(json_table["count"] > 0) then
		for i=1, #json_table["data"] do
			json_table["data"][i]["id"] = tonumber(json_table["data"][i]["id"])
			json_table["data"][i]["belong"] = tonumber(json_table["data"][i]["belong"])
			json_table["data"][i]["alarmCount"] = tonumber(json_table["data"][i]["alarmCount"])
			json_table["data"][i]["alarmTime"] = tonumber(json_table["data"][i]["alarmTime"])
			json_table["data"][i]["loop"] = tonumber(json_table["data"][i]["loop"])
			json_table["data"][i]["enable"] = tonumber(json_table["data"][i]["enable"])
			json_table["data"][i]["display"] = tonumber(json_table["data"][i]["display"])
		end
	 end
   --返回必须是字符串
   return JSON:encode(json_table)
   --return xxx;
end