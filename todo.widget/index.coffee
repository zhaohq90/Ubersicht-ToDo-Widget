
# User Customization 
title = "Todo"
title_font_size = 20
task_font_size = 10
screen_width = 200
bulletPoint = "∆" # This is the symbol used as a trailing point for all tasks 
refreshFrequency: 1000 # The smaller the number, the faster it'll refresh 

# ------------------------------------------------------------------

# DO NOT TOUCH (unless you know what you're doing)

root = exports ? this
root.tasks = []
root.completedTasks = []
root.readingFile = true

max_tasks = 25
todolistfile = "./.todo.txt" # File names that start with '.' are hidden files
heightfile = "../.todo_height.txt" # Shared height file for memo widget positioning

command: "echo ''" # empty command to trigger periodic update

standardizeTasks: () ->
  if (root.readingFile)
    promise = @run "cat #{todolistfile}"

    promise.then (result) ->
      root.tasks = []
      root.completedTasks = []
      lines = result.split("\n")
      for line in lines
        continue if line == ""
        if line.startsWith("[x] ")
          root.completedTasks.push(line.slice(4))
        else
          root.tasks.push(line)

    root.readingFile = false
  return root.tasks.concat(root.completedTasks)

writeWidgetHeight: (newContent) ->
  container = $(newContent).find('.container')
  if container.length
    h = container[0].offsetHeight
    if h > 0
      @run "echo -n \"#{h}\" > #{heightfile}"
  
updateText: (number, tasks, newContent) ->
  allTasks = tasks
  el = $(newContent).find('.task' + (number + 1))
  row = el.closest('.task-row')
  if allTasks[number] != undefined
    taskText = allTasks[number]
    isCompleted = taskText in root.completedTasks
    el.text("#{bulletPoint} " + taskText)
    if isCompleted
      el.addClass('completed')
      row.find('.editBtn').hide()
      row.find('.delBtn').css('display', '')
    else
      el.removeClass('completed')
      row.find('.editBtn').css('display', '')
      row.find('.delBtn').hide()
  else
    el.text("")
    el.removeClass('completed')
    row.find('.editBtn').hide()
    row.find('.delBtn').hide()

afterRender: (newContent) ->
  # # Open the text file containing the tasks (click on the title)
  # $(newContent).find(".txt-title").on 'click', =>
  #   @run "open #{todolistfile}"

  # Immediately refresh all task DOM elements after data change
  refreshDOM = =>
    allTasks = root.tasks.concat(root.completedTasks)
    @updateText(i, allTasks, newContent) for i in [0..(max_tasks - 1)]
    @writeWidgetHeight(newContent)

  # Click task text to toggle completed/active
  $(newContent).find(".txt-task").on 'click', (event) =>
    target = event.currentTarget
    taskText = $(target).text().slice(bulletPoint.length + 1)
    return if taskText == ""

    isCompleted = taskText in root.completedTasks

    if isCompleted
      # Restore: move back to active
      root.completedTasks = root.completedTasks.filter (word) -> word isnt taskText
      root.tasks.push(taskText)
    else
      # Complete: move to completed list
      root.tasks = root.tasks.filter (word) -> word isnt taskText
      root.completedTasks.push(taskText)

    refreshDOM()

    # Save the file
    content = ""
    content = content + i + "\n" for i in root.tasks
    content = content + "[x] " + i + "\n" for i in root.completedTasks
    @run "echo -n \"#{content}\" \> #{todolistfile}"

  # Click Edit button on active task → replace text with input field
  $(newContent).find(".editBtn").on 'click', (event) =>
    event.stopPropagation()
    taskRow = $(event.target).closest('.task-row')
    taskEl = taskRow.find('.txt-task')
    taskText = taskEl.text().slice(bulletPoint.length + 1)
    return if taskText == ""

    # Hide task text and buttons, show input
    taskEl.hide()
    taskRow.find('.btn-group').hide()
    inputEl = $('<input type="text" class="editInput">')
    inputEl.val(taskText)
    inputEl.insertAfter(taskEl)
    inputEl.focus()

    # Press Enter to save edit
    inputEl.on 'keydown', (e) =>
      if e.key == 'Enter'
        e.preventDefault()
        newText = inputEl.val().trim()
        inputEl.remove()
        taskEl.show()
        taskRow.find('.btn-group').show()

        if newText != "" && newText != taskText
          idx = root.tasks.indexOf(taskText)
          if idx != -1
            root.tasks[idx] = newText
            refreshDOM()

            # Save the file
            content = ""
            content = content + i + "\n" for i in root.tasks
            content = content + "[x] " + i + "\n" for i in root.completedTasks
            @run "echo -n \"#{content}\" \> #{todolistfile}"

      else if e.key == 'Escape'
        # Cancel edit
        inputEl.remove()
        taskEl.show()
        taskRow.find('.btn-group').show()

    # Blur also cancels
    inputEl.on 'blur', =>
      if inputEl.parent().length
        inputEl.remove()
        taskEl.show()
        taskRow.find('.btn-group').show()

  # Click Del button on completed task to permanently delete
  $(newContent).find(".delBtn").on 'click', (event) =>
    event.stopPropagation()
    taskRow = $(event.target).closest('.task-row')
    taskText = taskRow.find('.txt-task').text().slice(bulletPoint.length + 1)
    return if taskText == ""

    root.completedTasks = root.completedTasks.filter (word) -> word isnt taskText

    refreshDOM()

    # Save the file
    content = ""
    content = content + i + "\n" for i in root.tasks
    content = content + "[x] " + i + "\n" for i in root.completedTasks
    @run "echo -n \"#{content}\" \> #{todolistfile}"

  addTask = =>
    # Get the value of the task that was typed in
    newTaskText = document.getElementById("myInput").value
    document.getElementById("myInput").value = ""

    # Add the task to the task list if there are at most 9 tasks currently
    if newTaskText != "" && root.tasks.length < max_tasks
      root.tasks.push(newTaskText)

      refreshDOM()

      # Save the file
      content = ""
      content = content + i + "\n" for i in root.tasks
      content = content + "[x] " + i + "\n" for i in root.completedTasks
      @run "echo -n \"#{content}\" \> #{todolistfile}"

  # Add a new task (click Add button)
  $(newContent).find(".addBtn").on 'click', => addTask()

  # Add a new task (press Enter key)
  $(newContent).find("#myInput").on 'keydown', (e) =>
    if e.key == 'Enter'
      e.preventDefault()
      addTask()

update: (output, newContent) ->
  tasks = @standardizeTasks()

  $(newContent).find('.txt-title').text("- " + title + " -") 

  @updateText(i, tasks, newContent) for i in [0..(max_tasks - 1)]

  @writeWidgetHeight(newContent)

refreshFrequency: 1000

style: """

  @font-face {
    font-family: Anurati;
    src: url("Anurati.otf") format("opentype");
  }

  color: #000
  font-color: #ca9991
  top: 2%
  left: 1%
  font-family: Helvetica, sans-serif
  font-size: 10px
  line-height: 1
  opacity: 0.8
  //text-transform: uppercase
  //transform: translate(-50%, -50%)

  .container
    text-align: left
    display: block
    width: #{screen_width}px
    height: auto
    overflow: hidden
    background-color: rgba(0, 0, 0, 0.2)
    padding: 15px
    border-radius: 25px;

  .txt-task
    line-height: 2
    font-size: #{task_font_size}px
    color: #FFFFFF
    user-select: none;
    cursor: pointer;
    transition: 0.3s;
    flex: 1;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;

  .txt-task.completed {
    text-decoration: line-through;
    opacity: 0.5;
  }

  .task-row
    display: flex;
    align-items: center;
    position: relative;

  .task-row:hover {
    background-color: rgba(0, 0, 0, 0.3);
  }

  .btn-group
    display: none;
    margin-left: auto;
    flex-shrink: 0;

  .task-row:hover .btn-group {
    display: flex;
    align-items: center;
    gap: 4px;
  }

  .editBtn {
    padding: 2px 6px;
    font-size: 9px;
    color: rgba(255, 255, 255, 0.6);
    cursor: pointer;
    user-select: none;
    background-color: rgba(0, 0, 0, 0.5);
    border-radius: 4px;
  }

  .delBtn {
    padding: 2px 6px;
    font-size: 9px;
    color: rgba(255, 100, 100, 0.9);
    cursor: pointer;
    user-select: none;
    background-color: rgba(0, 0, 0, 0.5);
    border-radius: 4px;
  }

  .editInput {
    flex: 1;
    padding: 2px 4px;
    border: none;
    border-radius: 4px;
    font-size: #{task_font_size}px;
    background-color: rgba(0, 0, 0, 0.5);
    color: #FFFFFF;
    outline: none;
  }

  .txt-title
    text-align: center
    line-height: 1
    font-size: #{title_font_size}px
    color: #FFFFFF
    user-select: none;
    cursor: default;
    
  input {
    margin-top: 5px;
    padding: 3px;
    padding-left: 6px;
    border: none;
    border-radius: 10px;
    font-size: 10px;
    width: 61%;
    float: left;
    background-color: rgba(0, 0, 0, 0.3);
    color: rgba(255, 255, 255, 0.5);
  }

  .addBtn {
    margin-top: 5px;
    margin-left: 5%;
    padding: 4px;
    border: none;
    border-radius: 10px;
    width: 25%;
    font-size: 10px;
    color: rgba(255, 255, 255, 0.5);
    float: left;
    text-align: center;
    cursor: pointer;
    transition: 0.3s;
    background-color: rgba(0, 0, 0, 0.3);
    user-select: none;
  }

  .addBtn:hover {
    background-color: rgba(0, 0, 0, 0.7);
  }
"""


render: () -> """
  <div class='container'>
    <div class='txt-title'>
      <span class="title">Text</span>
    </div>
    <hr style="border: 0; height: 2px; background-color: #FFFFFF; user-select: none;">
    <div class='task-row'><div class='txt-task task1'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task2'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task3'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task4'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task5'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task6'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task7'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task8'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task9'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task10'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task11'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task12'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task13'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task14'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task15'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task16'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task17'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task18'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task19'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task20'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task21'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task22'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task23'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task24'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
    <div class='task-row'><div class='txt-task task25'></div><div class='btn-group'><span class='editBtn'>Edit</span><span class='delBtn'>Del</span></div></div>
     <div class='add-container'> 
        <input type="text" id="myInput" placeholder="New Task..."><span class="addBtn" id="addBtnID">Add</span>
     </div>
  </div>
"""