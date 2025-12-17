--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/system 就会执行到systemaction
function alarmTypeByChnaction(url,context)
	
	json_table = JSON:decode(context)
	if (json_table.target ~= nil) then
		sqltxt = string.format("select * from AlarmType where belong = %d and target =\"%s\" and display=1;", json_table.chnType, json_table.target)
	else
		sqltxt = string.format("select * from AlarmType where belong = %d and display = 1;",json_table.chnType)
	end
   
  local info = cpp.sql_select(sqltxt)
	return info
end