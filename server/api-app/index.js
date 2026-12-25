const { createHandler } = require("../src/handler");
const { appActions } = require("../src/actions");

module.exports = createHandler(appActions);
