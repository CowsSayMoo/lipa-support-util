# Lipa WinUtil Project

This project aims to create a `winutil`-style application for the scripts found in the `Lipa` repository. The primary focus is to rebuild the `endpoint-configuration.ps1` script within the `winutil` framework.

## Reference Projects

The following projects in this workspace should be used as reference:

-   **`winutil-lipa`**: This project serves as the template for the structure, format, and architecture of `lipa-winutil`.
-   **`Lipa`**: This project contains the original PowerShell scripts, primarily `Lipa/scripts/endpoint-configuration.ps1`, whose functionality will be ported to this new utility.

## Development Notes

### PowerShell String Interpolation

When embedding variables in double-quoted strings in PowerShell, be aware of how the parser handles special characters, especially the colon (`:`). A string like `"An error occurred for $username: $_"` will cause a `ParserError` because PowerShell interprets `$username:` as an attempt to use a scoped variable, which is invalid in this context.

To fix this, you must explicitly delimit the variable name. The recommended way is to enclose the variable in curly braces:

**Incorrect:**
```powershell
"An error occurred for $username: $_"
```

**Correct:**
```powershell
"An error occurred for ${username}: $($_.Exception.Message)"
```

Using a subexpression `$($_.Exception.Message)` is also good practice for embedding complex expressions or object properties within a string to ensure they are evaluated correctly and to provide a cleaner output message.

## Agent Preferences

-   **No Compression**: Unless explicitly specified, the agent should *not* compress the repository into a zip file.
