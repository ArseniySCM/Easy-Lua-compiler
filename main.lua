--Compiler
local newCodeFragment
local newChunk
local getEnd
local unpack = unpack

-- API
local function lua_print(args)
	return 'print(' .. unpack(args) .. ')'
end

local function lua_var(args)
	return 'local ' .. args[1] .. ' = ' .. args[2]
end

local function lua_setvalue(args)
	return args[1] .. ' = ' .. args[2]
end

local function lua_return(args)
	return 'return ' .. args[1]
end

local function lua_cycle(args, code)
	return 'for ' .. args[1] .. ' = ' .. args[2] .. ', ' .. args[3] .. ' do\n' .. newCodeFragment(code) .. getEnd()
end

local function lua_func(args, code)
	return 'local function ' .. args[1] .. '(' .. (unpack(args[2]) or '') .. ')\n' .. newCodeFragment(code) .. getEnd()
end

local function lua_api(args)
	return args[1]
end

local function lua_call(args)
	return args[1] .. '(' .. ( unpack(args[2]) or '' ).. ')'
end

local API = {
	print = lua_print,
	localvar = lua_var,
	cycle1 = lua_cycle,
	func = lua_func,
	api = lua_api,
	call = lua_call,
	return = lua_return,
	setvalue = lua_setvalue,
}

local program = {
	{name = 'main', 
		code = {
			{name = 'localvar', input = {'testvariable1', '{ ["test"] = 1 + 2 - 0.5 }'}},
			{name = 'localvar', input = {'var2', '"any text"'}, global = true},
			{name = 'cycle1', input = {'i', 1, 3}, 
				code = {
					{name = 'print', input = {'testvariable1 and testvariable1.test, "|", var2, i'}},
				}
			},
			{name = 'func', input = {'foo', {'arg1'}}, 
				code = {
					{name = 'print', input = {'"Function called"'}},
					{name = 'print', input = {'"Result: " .. arg1'}},
				}
			},
			{name = 'api', input = {'-- hello world'}},
			{name = 'call', input = {'foo', {'"input"'} }},
		}
	}
}



local function compile(Program)
	local Code = {}
	local Globals = ''
	local ierarchy = 0
	local tabulation
	
	getEnd = function()
		return string.rep('	', ierarchy) .. 'end'
	end
	
	newCodeFragment = function(code)
		local CodeFragment = ''
		ierarchy = ierarchy + 1
		tabulation = string.rep('	', ierarchy)
		
		for _, block_data in pairs(code) do
			if block_data.global then
				Globals = Globals .. API[block_data.name](block_data.input, block_data.code) .. '\n'
			else
				CodeFragment = CodeFragment .. tabulation .. API[block_data.name](block_data.input, block_data.code) .. '\n'
			end
		end
		ierarchy = ierarchy - 1
		tabulation = string.rep('	', ierarchy)
		return CodeFragment
	end
	
	newChunk = function(chunk_data)
		return 'do\n' .. newCodeFragment(chunk_data.code) .. getEnd()
	end

	for script_id, script_data in pairs(Program) do
		Code[script_id] = newChunk(script_data)
	end
	
	local ProgramCode = '' .. Globals
	
	for _, code_chunk in pairs(Code) do
		ProgramCode = ProgramCode .. code_chunk
	end
	print(ProgramCode)
	loadstring(ProgramCode)()
end

compile(program)
