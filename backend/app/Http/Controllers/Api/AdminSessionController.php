<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\FirebaseAdminAuth;
use App\Services\LocalAdminAuth;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use RuntimeException;

class AdminSessionController extends Controller
{
    public function login(Request $request, LocalAdminAuth $localAdminAuth): JsonResponse
    {
        $validated = $request->validate([
            'email' => ['required', 'email', 'max:254'],
            'password' => ['required', 'string', 'max:255'],
        ]);

        $session = $localAdminAuth->attempt($validated['email'], $validated['password']);
        if (!$session) {
            return response()->json([
                'error' => 'Invalid admin email or password.',
            ], 401);
        }

        return response()->json($session);
    }

    public function show(
        Request $request,
        LocalAdminAuth $localAdminAuth,
        FirebaseAdminAuth $firebaseAdminAuth,
    ): JsonResponse {
        $idToken = $request->bearerToken();
        if (!$idToken) {
            return response()->json(['admin' => null]);
        }

        $localAdmin = $localAdminAuth->verifyToken($idToken);
        if ($localAdmin) {
            return response()->json(['admin' => $localAdmin]);
        }

        try {
            $admin = $firebaseAdminAuth->verifyAdminToken($idToken);
        } catch (AuthenticationException|RuntimeException) {
            return response()->json(['admin' => null]);
        }

        return response()->json(['admin' => $admin]);
    }

    public function logout(): JsonResponse
    {
        return response()->json(['admin' => null]);
    }
}
