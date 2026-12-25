const accounts = require("./accounts");
const chats = require("./chats");
const companies = require("./companies");
const reports = require("./reports");
const tasks = require("./tasks");

const pick = (from, names) => Object.fromEntries(names.map((name) => [name, from[name]]));

/** Şirkəti idarə etmək: həm tətbiqdə, həm admin panelində. */
const management = {
  ...pick(accounts, ["createUser", "updateUser", "setPassword", "dismissReset"]),
  ...pick(companies, ["saveCompany", "saveLogo"]),
};

const appActions = {
  ...management,
  ...pick(accounts, ["registerDevice", "removeDevice", "requestPasswordReset"]),
  ...pick(tasks, ["createTask", "updateTask", "setStatus", "returnTask", "saveCustomer"]),
  ...pick(chats, ["sendMessage", "deleteMessages"]),
  ...pick(reports, ["monthlyReport"]),
};

const adminActions = {
  ...management,
  ...pick(companies, ["createCompany", "setCompanyActive"]),
};

module.exports = { appActions, adminActions };
