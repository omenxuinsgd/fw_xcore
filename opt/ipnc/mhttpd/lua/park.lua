--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/test 就会执行到testaction
function parkaction(url,context)
   json = JSON:decode(context)
		if (json.page~=-1) then
			page = (json.page-1)*json.pagesize
			sqltxt = string.format("select * from Park limit %d,%d;",page,json.pagesize)
			data = cpp.sql_select("select count(*) as total from Park;")
			jtable = JSON:decode(data)
			local info = cpp.sql_select(sqltxt)
			json_table=JSON:decode(info)
			json_table["count"] = tonumber(jtable["data"][1]["total"])
			if(json_table["count"] > 0) then
				for i = 1, #json_table["data"] do 
					sql = string.format("select * from Dept where parkId = %d",tonumber(json_table["data"][i]["id"]))
					ret = cpp.sql_select(sql)
					dataInfo = JSON:decode(ret)
					json_table["data"][i]["size"] = dataInfo["count"]
				end 
			end
			return JSON:encode(json_table)
		else
			sqltxt = string.format("select * from Park;")
			local info = cpp.sql_select(sqltxt)
			return info
		end
end