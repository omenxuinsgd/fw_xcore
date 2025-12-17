--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function aiplaceaction(url,context)
   --返回的是字符串
   local info = cpp.sql_select("select a.*,b.name from Place as a left join ChnType as b on a.type=b.id limit 16,32;");
   --return info;
   json_table=JSON:decode(info)
   
   if(json_table["count"] > 0) then
		   for i = 1, #json_table["data"] do 
				 
				 json_table["data"][i]["chn"]    = tonumber(json_table["data"][i]["chn"])
				 json_table["data"][i]["enable"] = tonumber(json_table["data"][i]["enable"])
				 json_table["data"][i]["type"]   = tonumber(json_table["data"][i]["type"])
		   
		   end 
    end
  
   --返回必须是字符串
   return JSON:encode(json_table)
   --return xxx;
end