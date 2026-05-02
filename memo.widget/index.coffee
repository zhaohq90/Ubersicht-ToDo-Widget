
# User Customization
title = "Memo"
title_font_size = 20
memo_font_size = 12
screen_width = 200
screen_height = 300
gap_height = 20 # Space between todo and memo widgets

# ------------------------------------------------------------------

# DO NOT TOUCH (unless you know what you're doing)

root = exports ? this
root.memoText = ""
root.readingFile = true

memofile = "./.memo.txt"
todoheightfile = "../.todo_height.txt" # Height file written by todo widget

command: "cat #{todoheightfile} 2>/dev/null || echo ''" # Read todo height with fallback

standardizeMemo: () ->
  if (root.readingFile)
    promise = @run "cat #{memofile}"

    promise.then (result) ->
      root.memoText = result

    root.readingFile = false
  return root.memoText

afterRender: (newContent) ->
  memoDisplay = $(newContent).find('.memo-display')
  memoEditor = $(newContent).find('.memo-editor')

  # Click display area to enter edit mode
  memoDisplay.on 'click', =>
    memoDisplay.hide()
    memoEditor.show()
    memoEditor.val(root.memoText)
    memoEditor.focus()

  # Save on blur
  memoEditor.on 'blur', =>
    root.memoText = memoEditor.val()
    memoEditor.hide()
    memoDisplay.show()
    memoDisplay.text(root.memoText)

    @run "echo -n \"#{root.memoText.replace(/"/g, '\\"')}\" > #{memofile}"

  # Ctrl+Enter or Cmd+Enter to save
  memoEditor.on 'keydown', (e) =>
    if e.key == 'Enter' and (e.ctrlKey or e.metaKey)
      e.preventDefault()
      memoEditor.blur()

  # Copy button
  $(newContent).find(".copyBtn").on 'click', =>
    if root.memoText
      navigator.clipboard.writeText(root.memoText)
      btn = $(newContent).find(".copyBtn")
      btn.text("Copied")
      setTimeout ->
        btn.text("Copy")
      , 1500

update: (output, newContent) ->
  memoText = @standardizeMemo()

  $(newContent).find('.txt-title').text("- " + title + " -")

  memoDisplay = $(newContent).find('.memo-display')
  memoDisplay.text(memoText)

  # Position memo below todo widget
  container = $(newContent).find('.container')
  todoHeight = parseInt(output) || 0
  baseTop = window.screen.height * 0.02 # 2% matches todo's top position
  memoTopPx = baseTop + todoHeight + gap_height
  container.css('top', memoTopPx + 'px')

refreshFrequency: 1000

style: """

  @font-face {
    font-family: Anurati;
    src: url("Anurati.otf") format("opentype");
  }

  color: #000
  font-color: #ca9991
  left: 1%
  font-family: Helvetica, sans-serif
  font-size: 10px
  line-height: 1
  opacity: 0.8

  .container
    text-align: left
    display: block
    position: absolute
    width: #{screen_width}px
    height: #{screen_height}px
    overflow: hidden
    background-color: rgba(0, 0, 0, 0.2)
    padding: 15px
    border-radius: 25px;

  .txt-title
    text-align: center
    line-height: 1
    font-size: #{title_font_size}px
    color: #FFFFFF
    user-select: none;
    cursor: default;

  .memo-display
    margin-top: 8px
    font-size: #{memo_font_size}px
    color: #FFFFFF
    white-space: pre-wrap;
    word-wrap: break-word;
    cursor: text;
    height: calc(100% - 40px);
    overflow-y: auto;
    line-height: 1.5;

  .memo-display:hover {
    background-color: rgba(0, 0, 0, 0.15);
    border-radius: 8px;
  }

  .memo-editor
    display: none
    margin-top: 8px
    width: 100%
    height: calc(100% - 40px)
    font-size: #{memo_font_size}px
    font-family: Helvetica, sans-serif
    color: #FFFFFF
    background-color: rgba(0, 0, 0, 0.4)
    border: none
    border-radius: 8px
    padding: 6px
    resize: none
    outline: none
    line-height: 1.5
    box-sizing: border-box;

  .copyBtn {
    position: absolute;
    bottom: 15px;
    right: 15px;
    padding: 3px 8px;
    font-size: 9px;
    color: rgba(255, 255, 255, 0.6);
    cursor: pointer;
    user-select: none;
    background-color: rgba(0, 0, 0, 0.5);
    border-radius: 4px;
    transition: 0.3s;
  }

  .copyBtn:hover {
    background-color: rgba(0, 0, 0, 0.7);
    color: rgba(255, 255, 255, 0.9);
  }
"""

render: () -> """
  <div class='container'>
    <div class='txt-title'>
      <span class="title">Text</span>
    </div>
    <hr style="border: 0; height: 2px; background-color: #FFFFFF; user-select: none;">
    <div class='memo-display'></div>
    <textarea class='memo-editor' placeholder="Click here to edit..."></textarea>
    <span class="copyBtn">Copy</span>
  </div>
"""
