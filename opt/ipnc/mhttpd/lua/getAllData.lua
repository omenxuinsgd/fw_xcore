--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
-- 引入SQL操作模块
-- require("moduleSql")
i18n = (loadfile "lua/I18n.lua")()
Helper = (loadfile "lua/helper.lua")()

function getAllDataaction(url,context)
	table = JSON:decode(context)
	i18n.setLocale(table.lang)
	-- 判断表是否存在
	local ret = i18n.isExistTable(table.table)
	if(ret == 0) then
		-- local ss = Helper.base64encode("e10adc3949ba59abbe56e057f20f883e")
		-- return ss
		return "{code:205,msg:'table字段错误'}"
	else 
		sqltxt = string.format("select * from %s;",table.table)
		res = cpp.sql_select(sqltxt)
		if(table.where==nil) then
			return res
		else
			-- table.where = {subType={'=','火焰报警'},areaType={'>',90}}
			-- sqltxt = "select * from "..table.table.. moduleSql.getWhere(table.where).." order by id desc;"
			-- sqltxt = "select * from "..table.table.. getWhere(table.where).." order by id desc;"
			local rt = getWhere(table.where, table.table)
			if(rt == 'error') then
				return "{code:205,msg:'字段不存在'}"
			end
			sql = string.format("select * from \"%s\"%sorder by id desc;", table.table, rt)
		end
		 info = cpp.sql_select(sql)
		 return info
	end
	
end

function getWhere(obj, table)
	where = ' where '
	for key,val in pairs(obj) do
		field = ''
		local sql = string.format('select %s from %s limit 1;', key, table)
		local ddd = cpp.sql_select(sql)
		if(JSON:decode(ddd)['count'] == 0) then
		 return 'error'
		end
		for k,v in pairs(val) do
			if(k==2 and type(v)=='string') then
				v = "'"..v.."'"
			end
			field = field..v
		end
		where = where .. key..field ..' and '
	end
	return string.sub(where,0,-5)
end