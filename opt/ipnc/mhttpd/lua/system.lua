--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/system 就会执行到systemaction
function systemaction(url,context)
   --返回的是字符串
   local info = cpp.sql_select("select * from System;");
   --return info;
   json_table=JSON:decode(info)
	 if(json_table["count"] > 0) then
		for i=1, #json_table["data"] do 
			json_table["data"][i]["boardTemp"] = tonumber(json_table["data"][i]["boardTemp"])
			json_table["data"][i]["cpuTemp"] = tonumber(json_table["data"][i]["cpuTemp"])
			json_table["data"][i]["cpuUseRate"] = tonumber(json_table["data"][i]["cpuUseRate"])
			json_table["data"][i]["eMMc"] = tonumber(json_table["data"][i]["eMMc"])
			json_table["data"][i]["storage"] = tonumber(json_table["data"][i]["storage"])
			json_table["data"][i]["totalRam"] = tonumber(json_table["data"][i]["totalRam"])
			json_table["data"][i]["useRam"] = tonumber(json_table["data"][i]["useRam"])
			json_table["data"][i]["useStorage"] = tonumber(json_table["data"][i]["useStorage"])
			json_table["data"][i]["id"] = tonumber(json_table["data"][i]["id"])
			json_table["data"][i]["state"] = tonumber(json_table["data"][i]["state"])
		end
	 end
	 
   --返回必须是字符串
   return JSON:encode(json_table)
end