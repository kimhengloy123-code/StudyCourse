<?php

namespace App\Http\Middleware;

use App\Services\FirebaseAdminAuth;
use App\Services\LocalAdminAuth;
use Closure;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use RuntimeException;
use Symfony\Component\HttpFoundation\Response;

class RequireFirebaseAdmin
{
    public function handle(Request $request, Closure $next): Response
    {
        $idToken = $request->bearerToken();

        if (!$idToken) {
            return new JsonResponse(['error' => 'Sign in with an administrator Firebase account.'], 401);
        }

        $localAdmin = app(LocalAdminAuth::class)->verifyToken($idToken);
        if ($localAdmin) {
            $request->attributes->set('firebase_admin', $localAdmin);

            return $next($request);
        }

        try {
            $admin = app(FirebaseAdminAuth::class)->verifyAdminToken($idToken);
        } catch (AuthenticationException|RuntimeException) {
            return new JsonResponse(['error' => 'Sign in with an administrator Firebase account.'], 401);
        }

        $request->attributes->set('firebase_admin', $admin);

        return $next($request);
    }
}
