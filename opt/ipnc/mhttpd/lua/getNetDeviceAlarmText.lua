--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/test 就会执行到testaction
function getNetDeviceAlarmTextaction(url,context)
	table = JSON:decode(context)
   sqltxt = "select a.desc,a.alarmCount,a.alarmTime,a.loop,b.path from AlarmType as a left join AudioFiles as b on a.id = b.id where name='"..table.name.."'"
   local info = cpp.sql_select(sqltxt)
	 return info
end