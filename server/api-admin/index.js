const { createHandler } = require("../src/handler");
const { adminActions } = require("../src/actions");

module.exports = createHandler(adminActions);
