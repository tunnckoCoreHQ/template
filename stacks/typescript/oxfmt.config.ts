import { defineConfig } from "oxfmt";
import ultracite from "ultracite/oxfmt";

// The glossary has a line for each part of a term, so the lines of a text stay.
export default defineConfig({ ...ultracite, proseWrap: "preserve" });
