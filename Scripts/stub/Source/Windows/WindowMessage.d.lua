---@meta

---@class Source.Windows.WindowMessage.Controller: Internal.UIBase.UiController
---@field host             Source.Windows.WindowMessage
---@field ui               Internal.UI.WindowMessage
---@field _inDialogue      boolean
---@field _options         string[]
---@field _allowCancel     boolean
---@field _armed           boolean
---@field _selectionResult integer | nil
---@field _onFinished      fun() | nil
---@field _message         string
---@field _name            string
---@field _key             string | nil
---@field _index           integer
---@field _choiceX         number
---@field _firstChoiceY    number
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

---@param _       sf.Vector2f | nil
---@param name    string
---@param message string
---@param done    fun()
---@param key     string?
function Controller:setMessage(_, name, message, done, key) end

---@param _           sf.Vector2f | nil
---@param name        string
---@param options     string[]
---@param allowCancel boolean
---@param done        fun()
---@param key         string?
function Controller:setSelection(_, name, options, allowCancel, done, key) end

---@param name    string
---@param message string
function Controller:refreshMessage(name, message) end

---@param name    string
---@param options string[]
function Controller:refreshSelection(name, options) end

---@param index integer
function Controller:_finish(index) end

---@param done   fun()
---@param cancel boolean
function Controller:_start(done, cancel) end

function Controller:_layout() end

---@param original boolean
function Controller:_positionOptions(original) end
