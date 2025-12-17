--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function getUserListaction(url,context)
	json = JSON:decode(context)
	if json == nil then
		json = {}
	end
	if json.page == nil or json.page == "" or json.page <= 0 then
		json["page"] = 1
	end
	if json.pagesize == nil or json.pagesize == "" or json.pagesize <= 0 then
		json["pagesize"] = 10
	end
	page = (json.page-1)*json.pagesize
	local sql = string.format("select * from UserInfo limit %d,%d;",page, json.pagesize)
   local info = cpp.sql_select(sql);
   json_table=JSON:decode(info)
   
   if(json_table["count"] > 0) then
		   for i = 1, #json_table["data"] do 
				 json_table["data"][i]["id"]    = tonumber(json_table["data"][i]["id"])
				 json_table["data"][i]["count"]    = tonumber(json_table["data"][i]["count"])
				 json_table["data"][i]["time"] = tonumber(json_table["data"][i]["time"])
				 json_table["data"][i]["lastTime"]   = tonumber(json_table["data"][i]["lastTime"])
				 json_table["data"][i]["type"]   = tonumber(json_table["data"][i]["type"])
		   
		   end 
    end
		json_table["status"] = 200
   --返回必须是字符串
   return JSON:encode(json_table)
end