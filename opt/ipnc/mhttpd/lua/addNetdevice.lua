-- 引入函数库
cpp = require("cpp")
-- 引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
function addNetdeviceaction(url,context)
	json_table = JSON:decode(context)
	i18n.setLocale(json_table.lang)
	if(json_table.id ~= nil) then
		sqltxt = string.format("replace into Netdevice(id, code, name, channel, ip, desc, collection, createTime, params) values(%d, \"%s\", \"%s\", \"%s\", \"%s\", \"%s\", \'%s\',\"%s\", \'%s\');",
		json_table.id,
		json_table.code,
		json_table.name,
		json_table.channel,
		json_table.ip,
		json_table.desc,
		json_table.collection,
		json_table.createTime,
		json_table.params)
	else
		sqltxt = string.format("insert into Netdevice(id, code, name, channel, ip, desc, collection, createTime, params) values(null, \"%s\", \"%s\", \"%s\", \"%s\", \"%s\", \'%s\', \"%s\", \'%s\');",
		json_table.code,
		json_table.name,
		json_table.channel,
		json_table.ip,
		json_table.desc,
		json_table.collection,
		json_table.createTime,
		json_table.params)
	end
	-- print('------------------', sqltxt, '=======================')
	ret=cpp.sql_noselect(sqltxt)
	jsonstr={}
	if(ret==1) then
	  jsonstr["status"]=200
	  jsonstr["msg"]= i18n.t('AddEdit')
	else
	    jsonstr["status"]=201
	  jsonstr["msg"]= i18n.t('Failed')
	end
	--返回必须是字符串
	return JSON:encode(jsonstr)
end