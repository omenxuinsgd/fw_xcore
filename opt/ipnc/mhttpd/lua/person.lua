--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function personaction(url,context)
   json_table = JSON:decode(context)
   page = (json_table.page-1)*json_table.pagesize
	 if(json_table.dept>0) then
		 sqltxt = string.format("select * from Persons where dept=%d limit %d,%d;",json_table.dept,page,json_table.pagesize)
		 sqltxt1 = string.format("select count(*) as total from Persons where dept=%d",json_table.dept)
	 else 
		 sqltxt = string.format("select a.*,IFNULL(b.name, '无') as list_name from Persons as a left join PortraitLibrary as b on a.list = b.idx order by a.id desc limit %d,%d;",page,json_table.pagesize)
		 sqltxt1 = "select count(*) as total from Persons"
	 end
   jsonstr={}
   local total = cpp.sql_select(sqltxt1)
   local info = cpp.sql_select(sqltxt)
   local d = JSON:decode(total)['data']
   jsonstr['total'] = d
   jsonstr['list'] = JSON:decode(info)['data']
   return JSON:encode(jsonstr)
end