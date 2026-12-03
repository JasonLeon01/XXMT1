---@meta

---@class Source.Windows.WindowMessage.Presentation
---@field texture  sf.Texture | nil
---@field rect     sf.IntRect
---@field lower    boolean
---@field animated boolean
---@field interval number
---@field cursorX  number
---@field purchase boolean?

---@class Source.Windows.WindowMessage.Controller: Internal.UIBase.UiController
---@field host             Source.Windows.WindowMessage
---@field ui               Internal.UI.WindowMessage
---@field _inDialogue      boolean
---@field _presentation    Source.Windows.WindowMessage.Presentation
---@field _allowCancel     boolean
---@field _armed           boolean
---@field _selectionResult integer | nil
---@field _onFinished      fun() | nil
---@field _options         string[]
---@field _lines           string[]
---@field _group           string
---@field _pageLines integer
---@field _page            integer
---@field _index           integer
local Controller = {}

function Controller:init() end
---@return boolean
function Controller:isInDialogue() end
---@return boolean
function Controller:isAwaitingMessageConfirm() end
---@return integer | nil
function Controller:getSelectionResult() end
---@return boolean
function Controller:confirmMessage() end
function Controller:cancelDialogue() end
function Controller:onReturn() end
---@param presentation Source.Windows.WindowMessage.Presentation
---@param name         string
---@param message      string
---@param done         fun()
function Controller:setMessage(presentation, name, message, done) end
---@param presentation Source.Windows.WindowMessage.Presentation
---@param name         string
---@param message      string
---@param options      string[]
---@param allowCancel  boolean
---@param done         fun()
function Controller:setSelection(presentation, name, message, options, allowCancel, done) end
---@param name    string
---@param message string
function Controller:refreshMessage(name, message) end
---@param name    string
---@param message string
---@param options string[]
function Controller:refreshSelection(name, message, options) end
---@param presentation Source.Windows.WindowMessage.Presentation
---@param done         fun()
---@param allowCancel  boolean
function Controller:_start(presentation, done, allowCancel) end
---@param name    string
---@param message string
function Controller:_setContent(name, message) end
---@param index integer
function Controller:_finish(index) end
---@return boolean
function Controller:_choosing() end
---@return boolean
function Controller:_moreText() end
function Controller:_showPage() end
function Controller:_moveCursor() end
---@param index integer
---@return boolean
function Controller:_selectChoice(index) end
