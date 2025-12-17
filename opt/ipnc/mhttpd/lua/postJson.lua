-- 引入函数库
cpp = require("cpp")
-- 引入JSON解析
JSON = (loadfile "lua/json.lua")()

function postJsonaction(url, context)
	json_table=JSON:decode(context)
	sql = string.format("insert into Medical(id, type, data, channel, createTime) values(null, '%s', %d, \'%s\', '%s');", 
	json_table.type,
	json_table.data,
	json_table.channel,
	json_table.createTime)
	ret = cpp.sql_noselect(sql)
	-- print('post json------------------------------', context)
	-- print('post json------------------------------', sql)
	jsonstr = {}
	if(ret == 1) then
		jsonstr["status"]=200
		jsonstr["msg"]= 'ok'
	else
		jsonstr["status"]=201
		jsonstr["msg"]= 'fail'
	end
	
	return JSON:encode(jsonstr)
end