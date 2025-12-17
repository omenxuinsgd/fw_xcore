--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
function searchpersonaction(url,context)
	json_table = JSON:decode(context)
	page = (json_table.page-1) * json_table.pagesize
	if(json_table.username~=nil and json_table.unit~=nil) then
		sqltxt = string.format("select * from Persons where name = '%s' and unit='%s' limit %d,%d;",json_table.username,json_table.unit,page,json_table.pagesize)
		sqltxt1 = string.format("select count(*) as total from Persons where name = '%s' and unit ='%s';",json_table.username,json_table.pagesize)
	elseif(json_table.username~=nil and json_table.unit==nil) then
		sqltxt = string.format("select * from Persons where name = '%s' limit %d,%d;",json_table.username,page,json_table.pagesize)
		sqltxt1 = string.format("select count(*) as total from Persons where name = '%s';",json_table.username)
	elseif(json_table.username==nil and json_table.unit~=nil) then
		sqltxt = string.format("select * from Persons where unit = '%s' limit %d,%d;",json_table.unit,page,json_table.pagesize)
		sqltxt1 = string.format("select count(*) as total from Persons where unit = '%s';",json_table.unit)
	else
		sqltxt = string.format("select * from Persons limit %d,%d;",page,json_table.pagesize)
		sqltxt1 = string.format("select count(*) as total from Persons;")
	end
	jsonstr={}
	local total = cpp.sql_select(sqltxt1)
	local info = cpp.sql_select(sqltxt)
	local d = JSON:decode(total)['data'][1]["total"]
	jsonstr['total'] = tonumber(d)
	jsonstr['list'] = JSON:decode(info)['data']
	-- jsonstr['sql'] = sqltxt
	return JSON:encode(jsonstr)
end