import js from "@eslint/js";
import tseslint from "typescript-eslint";
import eslintReact from "@eslint-react/eslint-plugin";
import globals from "globals";

export default tseslint.config(
  { ignores: ["build", "storybook-static", "node_modules"] },
  js.configs.recommended,
  ...tseslint.configs.recommended,
  {
    files: ["**/*.{js,jsx,ts,tsx}"],
    ...eslintReact.configs["recommended-typescript"],
    languageOptions: {
      ecmaVersion: "latest",
      sourceType: "module",
      globals: { ...globals.browser },
    },
  },
  {
    files: ["**/*.test.{js,jsx,ts,tsx}", "src/setupTests.js"],
    languageOptions: { globals: { ...globals.vitest } },
  },
);
