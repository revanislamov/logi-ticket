/** Müştəriyə yalnız `code` və `field` gedir, daxili səbəb yalnız loqa yazılır. */
class ApiError extends Error {
  constructor(status, code, field) {
    super(field ? `${code}: ${field}` : code);
    this.status = status;
    this.code = code;
    this.field = field;
  }
}
const invalid = (field) => new ApiError(400, "invalid", field);
const denied = () => new ApiError(403, "denied");
const missing = (what) => new ApiError(404, "not-found", what);

module.exports = { ApiError, invalid, denied, missing };
