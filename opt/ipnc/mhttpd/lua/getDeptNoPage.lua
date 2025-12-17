--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function getDeptNoPageaction(url,context)
	json = JSON:decode(context)
   --返回的是字符串
	 sql = string.format("select * from Dept where parkId = %d;",json.id)
   local info = cpp.sql_select(sql)
   --return info;
   json_table=JSON:decode(info)
   
   if(json_table["count"] > 0) then
		   for i = 1, #json_table["data"] do 
				 sqltxt = string.format("select * from Persons where dept = %d",tonumber(json_table["data"][i]["id"]))
				 ret = cpp.sql_select(sqltxt)
				 dataInfo = JSON:decode(ret)
				 json_table["data"][i]["size"] = dataInfo["count"]
		   end 
    end
  
   --返回必须是字符串
   return JSON:encode(json_table)
   --return xxx;
end