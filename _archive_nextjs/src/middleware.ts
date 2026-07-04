import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";

/**
 * Middleware checks cookies for session tokens and roles,
 * routing users to their respective contexts: customer, helper, or admin.
 */
export function middleware(request: NextRequest) {
  const session = request.cookies.get("__session")?.value;
  const role = request.cookies.get("user_role")?.value;
  const { pathname } = request.nextUrl;

  // Protect Customer paths
  if (pathname.startsWith("/customer") && (!session || role !== "customer")) {
    return NextResponse.redirect(new URL("/login", request.url));
  }

  // Protect Helper paths
  if (pathname.startsWith("/helper") && (!session || role !== "helper")) {
    return NextResponse.redirect(new URL("/login", request.url));
  }

  // Protect Admin paths
  if (pathname.startsWith("/admin") && (!session || role !== "admin")) {
    return NextResponse.redirect(new URL("/login", request.url));
  }

  // If authenticated and visiting root or login, redirect to respective dashboard
  if ((pathname === "/" || pathname === "/login") && session) {
    if (role === "customer") {
      return NextResponse.redirect(new URL("/customer/home", request.url));
    } else if (role === "helper") {
      return NextResponse.redirect(new URL("/helper/dashboard", request.url));
    } else if (role === "admin") {
      return NextResponse.redirect(new URL("/admin/dashboard", request.url));
    }
  }

  return NextResponse.next();
}

export const config = {
  matcher: [
    "/customer/:path*",
    "/helper/:path*",
    "/admin/:path*",
    "/login",
    "/",
  ],
};
