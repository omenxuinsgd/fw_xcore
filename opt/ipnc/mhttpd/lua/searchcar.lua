--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
function searchcaraction(url,context)
	json_table = JSON:decode(context)
	page = (json_table.page-1) * json_table.pagesize
	if(json_table.username~=nil and json_table.unit~=nil and json_table.plate==nil) then
		sqltxt = string.format("select * from Car where name = \'%s\' and unit=\'%s\' limit %d,%d;",json_table.username,json_table.unit,page,json_table.pagesize)
		sqltxt1 = string.format("select count(*) as total from Car where name = \'%s\' and unit =\'%s\';",json_table.username,json_table.pagesize)
	elseif(json_table.username~=nil and json_table.unit~=nil and json_table.plate~=nil) then
		sqltxt = string.format("select * from Car where name=\"%s\" and unit=\"%s\" and carNo=\"%s\" limit %d,%d;",json_table.username,json_table.unit,json_table.plate,page,json_table.pagesize)
		sqltxt1 = string.format("select count(*) as total from Car where name=\"%s\" and carNo=\"%s\" and unit=\"%s\";",json_table.username,json_table.plate,json_table.unit)
	elseif(json_table.plate~=nil and json_table.unit~=nil and json_table.username==nil) then
		sqltxt = string.format("select * from Car where carNo=\'%s\' and unit=\'%s\' limit %d,%d;",json_table.plate,json_table.unit,page,json_table.pagesize)
		sqltxt1 = string.format("select count(*) as total from Car where carNo = \'%s\' and unit =\'%s\';",json_table.plate,json_table.unit)
	elseif(json_table.plate~=nil and json_table.unit == nil and json_table.username~=nil) then
		sqltxt = string.format("select * from Car where carNo=\"%s\" and name = \"%s\" limit %d,%d",json_table.plate,json_table.username,page,json_table.pagesize)
		sqltxt1 = string.format("select count(*) as total from Car where carNo = \'%s\' and name = \'%s\';",json_table.plate, json_table.username)
	elseif(json_table.plate~=nil and json_table.unit == nil and json_table.username==nil) then
		sqltxt = string.format("select * from Car where carNo = \'%s\' limit %d,%d;",json_table.plate,page,json_table.pagesize)
		sqltxt1 = string.format("select count(*) from Car where carNo = \'%s\' limit %d,%d;",json_table.plate,page,json_table.pagesize)
	elseif(json_table.username~=nil and json_table.unit==nil and json_table.plate==nil) then
		sqltxt = string.format("select * from Car where name = \'%s\' limit %d,%d;",json_table.username,page,json_table.pagesize)
		sqltxt1 = string.format("select count(*) as total from Car where name = \'%s\';",json_table.username)
	elseif(json_table.username==nil and json_table.unit~=nil and json_table.plate==nil) then
		sqltxt = string.format("select * from Car where unit = \'%s\' limit %d,%d;",json_table.unit,page,json_table.pagesize)
		sqltxt1 = string.format("select count(*) as total from Car where unit = \'%s\';",json_table.unit)
	else
		sqltxt = string.format("select * from Car limit %d,%d;",page,json_table.pagesize)
		sqltxt1 = string.format("select count(*) as total from Car;")
	end
	jsonstr={}
	local total = cpp.sql_select(sqltxt1)
	local info = cpp.sql_select(sqltxt)
	local d = JSON:decode(total)['data'][1]["total"]
	jsonstr['total'] = tonumber(d)
	-- jsonstr['sql'] = sqltxt
	jsonstr['list'] = JSON:decode(info)['data']
	return JSON:encode(jsonstr)
end