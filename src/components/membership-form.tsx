"use client";import {useState} from "react";
const payload = {
  ...Object.fromEntries(fd.entries()),
  interests: String(fd.get("interests") || "")
    .split(",")
    .map((s) => s.trim())
    .filter(Boolean),
};
