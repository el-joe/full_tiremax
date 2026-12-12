<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\IpUtils;
use Symfony\Component\HttpFoundation\Response;

/** Audit H-05: optional IP/CIDR allowlist for /admin (ADMIN_ALLOWED_IPS="1.2.3.4,10.0.0.0/8"; empty = open). */
class AdminIpAllowlist
{
    public function handle(Request $request, Closure $next): Response
    {
        $allowed = array_filter(array_map('trim', explode(',', (string) config('app.admin_allowed_ips'))));
        abort_if($allowed && !IpUtils::checkIp((string) $request->ip(), $allowed), 404);
        return $next($request);
    }
}
