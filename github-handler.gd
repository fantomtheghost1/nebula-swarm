@tool
extends Node

@export var commit_message : String

@export_tool_button("Commit to Github")
var run_git: Callable = _run_git_commands

# test

func _run_git_commands():
	var output = []
	var path = 'git'
	var arguments = ['add', '.']
	
	var exit_code = OS.execute(path, arguments, output)
	
	if exit_code != 0:
		print_rich("[color=red]Failed with exit code: %s [/color]" % exit_code)
		
	output = []
	path = 'git'
	arguments = ['commit', '-m', commit_message]
	
	exit_code = OS.execute(path, arguments, output)
	
	if exit_code != 0:
		print_rich("[color=red]Failed with exit code: %s [/color]" % exit_code)
		
	output = []
	path = 'git'
	arguments = ['push', '-u', 'origin', 'main']
	
	exit_code = OS.execute(path, arguments, output)
	
	if exit_code == 0:
		print_rich("[color=orange]Commit pushed to Github![/color]")
	else:
		print_rich("[color=red]Failed with exit code: %s [/color]" % exit_code)
		
	commit_message = ''
	
