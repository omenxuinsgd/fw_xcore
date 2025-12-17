--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
Helper = (loadfile "lua/helper.lua")()
I18n = (loadfile "lua/I18n.lua")()
modelSql = (loadfile "lua/moduleSql.lua")()
--http请求：http://127.0.0.1:10010/Api2/snapAll
function snapAllaction(url,context)
   json_table = JSON:decode(context)
	 I18n.setLocale(json_table.lang)
	 if(json_table.table == nil) then
		return I18n.response(205, I18n.t('ParamsError'))
	 end
	 local params = {}
	 params.way = Helper.isSet(json_table, 'way', 'desc')
	 params.order = Helper.isSet(json_table, 'order', 'time')
	 params.page = Helper.isSet(json_table, 'page', 1)
	 params.pagesize = Helper.isSet(json_table, 'pagesize', 10)
	 json_table = Helper.mergeTables(params, json_table)
	
	 page = (params.page-1)*params.pagesize
	 local whereOpt = {}
	 if(json_table.chn ~= nil and json_table.chn ~= 1000) then
		whereOpt["channelNum"] = {'=', json_table.chn}
	 end
	 if(json_table.startTime ~= nil and json_table.startTime ~= 0) then
		whereOpt["ctime"] = {' between ', json_table.startTime, json_table.endTime}
	 end
	 if(json_table.direction ~= nil) then
		if(json_table.table == 'Human') then
			whereOpt['direction'] = {'=', json_table.direction}
		else
			whereOpt['vehicleDirection'] = {'=', json_table.direction}
		end
	 end
	 if(json_table.table == 'Human') then
		if(json_table.dressUpper ~= nil) then
			whereOpt['clothes'] = {'like', json_table.dressUpper..'%'}
		end
		if(json_table.dressLower ~= nil) then
			whereOpt['pants'] = {'like', json_table.dressLower..'%'}
		end
	 end
	local condition = {
		 field={'*',{"strftime(\'%s\',time,'utc')",'ctime'}},
		 where=whereOpt,
		 pagination={page=page,pagesize=pagesize},
		 orderBy={order=json_table.order,way=json_table.way}
	}
	 
	local sqlArr = moduleSql.query(json_table.table,condition, 'count')
	local total = cpp.sql_select(sqlArr[2])
	local info = cpp.sql_select(sqlArr[1])
	return I18n.response(200, I18n.t('Suc'), JSON:decode(info)['data'], tonumber(JSON:decode(total)['data'][1]["total"]))
end