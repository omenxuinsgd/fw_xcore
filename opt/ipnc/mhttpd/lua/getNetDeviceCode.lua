--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/test 就会执行到testaction
function getNetDeviceCodeaction(url,context)
	table = JSON:decode(context)
   sqltxt = "select code, ip, params from Netdevice where channel like '%"..table.keyword.."%'"
   local info = cpp.sql_select(sqltxt)
	 return info
end