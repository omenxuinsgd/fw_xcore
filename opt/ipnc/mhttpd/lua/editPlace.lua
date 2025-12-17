--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/updataplace 就会执行到updataplaceaction
function editPlaceaction(url,context)
   json_table=JSON:decode(context)
	 i18n.setLocale(json_table.lang)
	 if(json_table.chn == nil) then
		return JSON:encode({status=203, msg=i18n.t('ParamsError')})
	 end
	 local str = ''
	 if(json_table.rtsp) then
	 		str = str.." rtsp='"..json_table.rtsp.."',"
	 end
	 if(json_table.chnName) then
		str = str..' chnName="'..json_table.chnName..'",'
	 end
	 if(json_table.deviceType) then
				str = str.." deviceType='"..json_table.deviceType.."',"
	 end
	 str = string.sub(str, 1, string.len(str) - 1)
	 jsonstr={}
		sqltxt = "update Place set"..str.." where chn = "..json_table.chn..";"
		ret=cpp.sql_noselect(sqltxt)
		if(ret==1) then
			jsonstr["status"]=200
			jsonstr["msg"] = i18n.t('EditSuc')
			-- jsonstr["sql"] = sqltxt
		else
			jsonstr["status"]=201
			jsonstr["msg"] = i18n.t('UpdateFail')
			-- jsonstr["sql"] = sqltxt
		end
		cpp.place_chage()
	-- 返回必须是字符串
		return JSON:encode(jsonstr)
end