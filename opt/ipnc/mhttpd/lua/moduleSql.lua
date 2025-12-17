moduleSql = {}

local fields = '*'
local order = ''

function moduleSql.select(table,where,field) 
	wheres = getWhere(where)
	sql = string.format("select %s from %s %s;",fields,table,wheres)
	return sql
end

function moduleSql.getWhere(obj)
	where = ' where '
	for key,val in pairs(obj) do
		field = ''
		for k,v in pairs(val) do
			if(#val==2 and k==2 and type(v)=='string') then
				v = "'"..v.."'"
			end
			field = field..v
		end
		if(#val == 3) then
			field = val[1].."'"..val[2].."'"..' and '.."'"..val[3].."'"
		end
		where = where .. key..' '..field ..' and '
	end
	return string.sub(where,0,-5)
end

function moduleSql.setField(obj)
	local field = ''
	local alia = ''
	if(obj == nil) then
		field = '*'
		return field
	end
	for key, val in pairs(obj) do
		if(type(val) == 'table') then
			alia = alia..val[1]..' as '..val[2]..','
		else
			field = field..val .. ','
		end
	end
	field = field .. alia
	return string.sub(field, 0, -2)
end

function moduleSql.limit(start, limit)
	if(limit == nil) then
		limit = 10
	end
	local str = ''
	if(start == nil) then
		str = ' limit '.. limit
	else
		str = ' limit '..start..','..limit
	end
	return str
end

function moduleSql.setOrderBy(field, sort)
	return ' order by '..field..' '..sort
end

function moduleSql.query(tab, opt, total)
	local field = modelSql.setField(opt.field)
	local where = modelSql.getWhere(opt.where)
	local order = modelSql.setOrderBy(opt.orderBy.order, opt.orderBy.way)
	if(opt.pagination ~= nil) then
		limit = modelSql.limit(opt.pagination.page, opt.pagination.pagesize)
	end
	sql = "select "..field..' from '..tab..' '..where..order..limit
	if(total ~= nil) then
		local t = "select "..field..' from '..tab..' '..where
		csql = "select count(*) as total from ("..t..')'
		return {sql,csql}
	else
		return sql
	end
end

return moduleSql