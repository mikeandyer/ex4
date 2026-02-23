"use client";

import { useState } from "react";

export default function LoginPage() {
  const [showPassword, setShowPassword] = useState(false);

  return (
    <div className="min-h-screen bg-[#f0f0f1] flex flex-col items-center justify-center px-4">
      {/* WordPress logo */}
      <div className="mb-6">
        <svg
          xmlns="http://www.w3.org/2000/svg"
          viewBox="0 0 122.52 122.523"
          className="w-[84px] h-[84px]"
          fill="#3c434a"
        >
          <g>
            <path d="M8.708 61.26c0 20.803 12.089 38.779 29.619 47.299L13.258 39.871a52.354 52.354 0 0 0-4.55 21.389zM96.74 58.608c0-6.495-2.333-10.993-4.334-14.494-2.664-4.329-5.161-7.995-5.161-12.324 0-4.831 3.664-9.328 8.825-9.328.233 0 .454.029.681.042-9.35-8.566-21.807-13.796-35.49-13.796-18.36 0-34.513 9.42-43.91 23.688 1.233.037 2.395.063 3.382.063 5.497 0 14.006-.667 14.006-.667 2.833-.167 3.167 3.994.337 4.329 0 0-2.847.335-6.015.501L48.2 93.547l11.501-34.493-8.188-22.434c-2.83-.166-5.511-.501-5.511-.501-2.832-.166-2.5-4.496.332-4.329 0 0 8.679.667 13.843.667 5.496 0 14.006-.667 14.006-.667 2.835-.167 3.168 3.994.337 4.329 0 0-2.853.335-6.015.501l18.992 56.494 5.242-17.517c2.272-7.269 4.001-12.49 4.001-16.989z" />
            <path d="M62.184 65.857l-15.768 45.819a52.516 52.516 0 0 0 14.846 2.142c6.12 0 11.989-1.058 17.452-2.979a4.451 4.451 0 0 1-.374-.724L62.184 65.857zM107.376 36.046c.226 1.674.354 3.471.354 5.404 0 5.333-.996 11.328-3.996 18.824l-16.053 46.413c15.624-9.111 26.133-26.038 26.133-45.427.001-9.137-2.333-17.729-6.438-25.214z" />
            <path d="M61.262 0C27.483 0 0 27.481 0 61.26c0 33.783 27.483 61.263 61.262 61.263 33.778 0 61.258-27.48 61.258-61.263C122.52 27.481 95.04 0 61.262 0zm0 119.715c-32.23 0-58.453-26.223-58.453-58.455 0-32.23 26.222-58.451 58.453-58.451 32.229 0 58.45 26.221 58.45 58.451 0 32.232-26.221 58.455-58.45 58.455z" />
          </g>
        </svg>
      </div>

      {/* Login card */}
      <div className="bg-white shadow-md w-full max-w-[320px] p-6">
        <form>
          <div className="mb-4">
            <label
              htmlFor="user_login"
              className="block text-[14px] font-semibold text-[#1d2327] mb-1"
            >
              Username or Email Address
            </label>
            <input
              id="user_login"
              type="text"
              className="w-full border border-[#8c8f94] rounded-sm px-2 py-1.5 text-[14px] focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1] outline-none"
              autoComplete="username"
            />
          </div>

          <div className="mb-4">
            <label
              htmlFor="user_pass"
              className="block text-[14px] font-semibold text-[#1d2327] mb-1"
            >
              Password
            </label>
            <div className="relative">
              <input
                id="user_pass"
                type={showPassword ? "text" : "password"}
                className="w-full border border-[#8c8f94] rounded-sm px-2 py-1.5 text-[14px] pr-10 focus:border-[#2271b1] focus:shadow-[0_0_0_1px_#2271b1] outline-none"
                autoComplete="current-password"
              />
              <button
                type="button"
                onClick={() => setShowPassword(!showPassword)}
                className="absolute right-2 top-1/2 -translate-y-1/2 bg-transparent border-0 cursor-pointer text-[#50575e] hover:text-[#2271b1] p-0"
                aria-label={showPassword ? "Hide password" : "Show password"}
              >
                <svg
                  className="w-5 h-5"
                  fill="none"
                  viewBox="0 0 24 24"
                  stroke="currentColor"
                  strokeWidth={1.5}
                >
                  {showPassword ? (
                    <>
                      <path
                        strokeLinecap="round"
                        strokeLinejoin="round"
                        d="M3.98 8.223A10.477 10.477 0 001.934 12c1.292 4.338 5.31 7.5 10.066 7.5.993 0 1.953-.138 2.863-.395M6.228 6.228A10.45 10.45 0 0112 4.5c4.756 0 8.773 3.162 10.065 7.498a10.523 10.523 0 01-4.293 5.774M6.228 6.228L3 3m3.228 3.228l3.65 3.65m7.894 7.894L21 21m-3.228-3.228l-3.65-3.65m0 0a3 3 0 10-4.243-4.243m4.242 4.242L9.88 9.88"
                      />
                    </>
                  ) : (
                    <>
                      <path
                        strokeLinecap="round"
                        strokeLinejoin="round"
                        d="M2.036 12.322a1.012 1.012 0 010-.639C3.423 7.51 7.36 4.5 12 4.5c4.638 0 8.573 3.007 9.963 7.178.07.207.07.431 0 .639C20.577 16.49 16.64 19.5 12 19.5c-4.638 0-8.573-3.007-9.963-7.178z"
                      />
                      <path
                        strokeLinecap="round"
                        strokeLinejoin="round"
                        d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"
                      />
                    </>
                  )}
                </svg>
              </button>
            </div>
          </div>

          <div className="flex items-center justify-between mb-4">
            <label className="flex items-center gap-1.5 text-[13px] text-[#50575e] cursor-pointer">
              <input type="checkbox" className="accent-[#2271b1]" />
              Remember Me
            </label>
          </div>

          <button
            type="submit"
            className="w-full bg-[#2271b1] text-white text-[13px] px-3 py-2 rounded-sm border-0 cursor-pointer hover:bg-[#135e96] transition-colors font-semibold"
          >
            Log In
          </button>
        </form>
      </div>

      {/* Lost password link */}
      <div className="mt-4">
        <a
          href="#"
          className="text-[13px] text-[#50575e] no-underline hover:text-[#2271b1] transition-colors"
        >
          Lost your password?
        </a>
      </div>

      {/* Back to site link */}
      <div className="mt-5">
        <a
          href="/"
          className="text-[13px] text-[#50575e] no-underline hover:text-[#2271b1] transition-colors"
        >
          &larr; Go to My WordPress Site
        </a>
      </div>
    </div>
  );
}
