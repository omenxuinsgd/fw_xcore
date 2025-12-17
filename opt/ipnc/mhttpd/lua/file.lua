--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/file 就会执行到fileaction
function fileaction(url,context)
	local current_path = string.sub(debug.getinfo(1).source, 2, string.len("/file.lua") * -1)
	local dirname = string.sub(current_path,0,string.len(current_path)-12)
  -- json_table = JSON:decode(context)
	-- print(json_table.content)
	-- print('---------------',current_path)
	print(debug.getinfo(1).source,dirname..'\\www\\config\\config.js')
	-- io.open(dirname..'\\www\\config\\config.js',"r")
	local filehandle = io.open('wifi.lua',"r")
	io.input(filehandle)
	
	-- print('=================',io.read())
	io.close(filehandle)
	return dirname
end