--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function deptaction(url,context)
   json = JSON:decode(context)
	 page = (json.page-1)*json.pagesize
	 if (json.parkId~=0) then
		sqltxt = string.format("select * from dept where parkId = %d limit %d,%d;",json.parkId,page,json.pagesize)
		sqltxt1 = string.format("select count(*) as total from dept where parkId = %d;",json.parkId)
	 else 
		sqltxt = string.format("select * from dept limit %d,%d;",page,json.pagesize)
		sqltxt1 = string.format("select count(*) as total from dept;")
	 end
	 data = cpp.sql_select(sqltxt1)
	 jtable = JSON:decode(data)
	
   local info = cpp.sql_select(sqltxt)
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
  json_table["count"] = tonumber(jtable["data"][1]["total"])
   --返回必须是字符串
   return JSON:encode(json_table)
   --return xxx;
end