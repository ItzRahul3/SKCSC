
"use client";

import { useState } from "react";

const fields = [
  ["full_name", "Full name", "text"],
  ["email", "Email address", "email"],
  ["phone", "Phone number", "tel"],
  ["class_department", "Class / Department", "text"],
  ["student_id", "Student ID", "text"],
];

export function MembershipForm() {
  const [status, setStatus] = useState("");

  async function submit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setStatus("Submitting...");

    const form = e.currentTarget;
    const fd = new FormData(form);

    const payload = {
      ...Object.fromEntries(fd.entries()),
      interests: String(fd.get("interests") || "")
        .split(",")
        .map((s) => s.trim())
        .filter(Boolean),
    };

    try {
      const res = await fetch("/api/membership", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
      });

      const result = await res.json();

      if (!res.ok) {
        setStatus(result.error || "Submission failed.");
        return;
      }

      setStatus("Application submitted successfully!");
      form.reset();
    } catch {
      setStatus("Network error. Please try again.");
    }
  }

  return (
    <form
      onSubmit={submit}
      className="card grid max-w-3xl gap-5 md:grid-cols-2"
    >
      {fields.map(([name, label, type]) => (
        <div key={name}>
          <label htmlFor={name}>{label}</label>
          <input
            id={name}
            name={name}
            type={type}
            required
          />
        </div>
      ))}

      <div>
        <label htmlFor="interests">
          Scientific interests
        </label>
        <input
          id="interests"
          name="interests"
          placeholder="Physics, Astronomy, Robotics"
          required
        />
      </div>

      <div className="md:col-span-2">
        <label htmlFor="motivation">
          Why do you want to join?
        </label>
        <textarea
          id="motivation"
          name="motivation"
          rows={5}
          minLength={20}
          required
        />
      </div>

      <div className="md:col-span-2">
        <button className="btn" type="submit">
          Submit application ↗
        </button>

        {status && (
          <p role="status" className="muted mt-3 text-sm">
            {status}
          </p>
        )}
      </div>
    </form>
  );
}
