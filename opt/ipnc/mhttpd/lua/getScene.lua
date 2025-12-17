--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
modelSql = (loadfile "lua/moduleSql.lua")()
Helper = (loadfile "lua/helper.lua")()
function getSceneaction(url,context)
	json_table = JSON:decode(context)
	i18n.setLocale(json_table.lang or 'zh-cn')
   local params = {}
	 params.page = Helper.isSet(json_table, 'page', 1)
	 params.pagesize = Helper.isSet(json_table, 'pagesize', 10)
	 json_table = Helper.mergeTables(params, json_table)
     params.way = Helper.isSet(json_table, 'way', 'desc')
	 params.order = Helper.isSet(json_table, 'order', 'id')
   page = (params.page-1)*params.pagesize
	 local whereOpt = {}
   if(json_table.name ~= nil) then
		whereOpt['screenName'] = {'like', json_table.name..'%'}
	end
   if(json_table.enName ~= nil) then
		whereOpt['enName'] = {'like', json_table.enName..'%'}
	end
   if(json_table.display ~= nil) then
		whereOpt['displayName'] = {'=', json_table.display}
	end
   if(json_table.enable ~= nil) then
		whereOpt['enable'] = {'=', json_table.enable}
	end
   local condition = {
		 field={'*'},
		 where=whereOpt,
		 pagination={page=page,pagesize=params.pagesize},
		 orderBy={order=json_table.order,way=json_table.way}
	}
	 
	local sqlArr = moduleSql.query("Scene",condition, 'count')
	local total = cpp.sql_select(sqlArr[2])
	local info = cpp.sql_select(sqlArr[1])
   local infoTable = JSON:decode(info)['data'] or {}
   local totalCount = JSON:decode(total)['data'] or {}
   totalCount = tonumber(totalCount[1] and totalCount[1].total or 0)
	return I18n.response(200, I18n.t('Suc'), infoTable, totalCount)
end