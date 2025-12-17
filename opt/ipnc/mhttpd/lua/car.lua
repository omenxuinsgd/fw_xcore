--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function caraction(url,context)
  json_table = JSON:decode(context)
   page = (json_table.page-1)*json_table.pagesize
   --返回的是字符串
   sqltxt = string.format("select * from Car order by id desc limit %d,%d;",page,json_table.pagesize)
	 sqltxt1 = string.format("select count(*) as total from Car;")
   local total = cpp.sql_select(sqltxt1)
	 local info = cpp.sql_select(sqltxt)
	 local d = JSON:decode(total)['data']
	 jsonstr = {}
	 jsonstr['count'] = tonumber(d[1]["total"])
   jsonstr['data'] = JSON:decode(info)['data']
   -- 返回必须是字符串
   return JSON:encode(jsonstr)
	 -- return info
end