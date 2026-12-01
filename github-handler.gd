@tool
extends Node

@export var commit_message: String
@export var tag_name: String
@export_tool_button("Commit to Github")
var run_git: Callable = _run_git_commands

func _run_git_commands() -> void:
	var output: Array = []
	var path := "git"
	
	# 1. git add .
	var exit_code := OS.execute(path, ["add", "."], output)
	if exit_code != 0:
		print_rich("[color=red]git add failed (exit %s)[/color]" % exit_code)
		return
	
	# 2. git commit
	output.clear()
	exit_code = OS.execute(path, ["commit", "-m", commit_message], output)
	if exit_code != 0:
		print_rich("[color=red]git commit failed (exit %s)[/color]" % exit_code)
		return
	
	# 3. Optional: create and push a tag
	if not tag_name.is_empty():
		output.clear()
		exit_code = OS.execute(path, ["tag", tag_name], output)
		if exit_code != 0:
			print_rich("[color=red]git tag failed (exit %s)[/color]" % exit_code)
			return
		
		output.clear()
		exit_code = OS.execute(path, ["push", "origin", tag_name], output)
		if exit_code != 0:
			print_rich("[color=red]git push tag failed (exit %s)[/color]" % exit_code)
			return
		print_rich("[color=green]Tag '%s' created and pushed![/color]" % tag_name)
	
	# 4. Push the commit
	output.clear()
	exit_code = OS.execute(path, ["push", "-u", "origin", "main"], output)
	if exit_code == 0:
		print_rich("[color=orange]Commit pushed to Github![/color]")
	else:
		print_rich("[color=red]git push failed (exit %s)[/color]" % exit_code)
	
	# Reset fields
	commit_message = ""
	tag_name = ""
