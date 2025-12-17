--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/system 就会执行到systemaction
function getRemoteaction(url,context)
   --返回的是字符串
   local info = cpp.sql_select("select * from Remote;");
  
   local json_table=JSON:decode(info)
	 if(json_table["count"] > 0) then
		for i=1, #json_table["data"] do
			json_table["data"][i]["id"] = tonumber(json_table["data"][i]["id"])
			json_table["data"][i]["ntpEnable"] = tonumber(json_table["data"][i]["ntpEnable"])
			json_table["data"][i]["ntpInterval"] = tonumber(json_table["data"][i]["ntpInterval"])
			json_table["data"][i]["retry"] = tonumber(json_table["data"][i]["retry"])
			json_table["data"][i]['wsInterval'] = tonumber(json_table["data"][i]["wsInterval"])
			json_table["data"][i]["time"] = tonumber(json_table["data"][i]["time"])
		end
	 end
   --返回必须是字符串
   return JSON:encode(json_table)
   --return xxx;
end