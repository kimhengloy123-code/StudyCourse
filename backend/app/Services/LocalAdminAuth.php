<?php

namespace App\Services;

use Illuminate\Support\Facades\Hash;

class LocalAdminAuth
{
    private const TOKEN_PREFIX = 'local.';

    /**
     * @return array{token: string, admin: array{id: string, username: string}}|null
     */
    public function attempt(string $email, string $password): ?array
    {
        $configuredEmail = trim((string) config('admin.email', ''));
        $configuredPassword = (string) config('admin.password', '');

        if ($configuredEmail === '' || $configuredPassword === '') {
            return null;
        }

        if (strtolower(trim($email)) !== strtolower($configuredEmail)) {
            return null;
        }

        $passwordMatches = str_starts_with($configuredPassword, '$2y$') || str_starts_with($configuredPassword, '$argon2')
            ? Hash::check($password, $configuredPassword)
            : hash_equals($configuredPassword, $password);

        if (!$passwordMatches) {
            return null;
        }

        $admin = [
            'id' => 'local-admin',
            'username' => $configuredEmail,
        ];

        return [
            'token' => $this->issueToken($admin),
            'admin' => $admin,
        ];
    }

    /**
     * @return array{id: string, username: string}|null
     */
    public function verifyToken(?string $token): ?array
    {
        if (!\is_string($token) || !str_starts_with($token, self::TOKEN_PREFIX)) {
            return null;
        }

        $raw = substr($token, strlen(self::TOKEN_PREFIX));
        $parts = explode('.', $raw, 2);
        if (count($parts) !== 2) {
            return null;
        }

        [$payloadB64, $signature] = $parts;
        $expectedSignature = $this->sign($payloadB64);
        if (!hash_equals($expectedSignature, $signature)) {
            return null;
        }

        $decoded = json_decode($this->base64UrlDecode($payloadB64), true);
        if (!\is_array($decoded)) {
            return null;
        }

        $exp = $decoded['exp'] ?? 0;
        $email = $decoded['email'] ?? '';
        $sub = $decoded['sub'] ?? '';
        $configuredEmail = trim((string) config('admin.email', ''));

        if (!\is_int($exp) || $exp < time()) {
            return null;
        }

        if (!\is_string($email) || $email === '' || strtolower($email) !== strtolower($configuredEmail)) {
            return null;
        }

        return [
            'id' => \is_string($sub) && $sub !== '' ? $sub : 'local-admin',
            'username' => $email,
        ];
    }

    /**
     * @param  array{id: string, username: string}  $admin
     */
    private function issueToken(array $admin): string
    {
        $ttl = (int) config('admin.token_ttl_seconds', 60 * 60 * 24 * 7);
        $payload = json_encode([
            'sub' => $admin['id'],
            'email' => $admin['username'],
            'exp' => time() + max(300, $ttl),
        ], JSON_THROW_ON_ERROR);

        $payloadB64 = $this->base64UrlEncode($payload);

        return self::TOKEN_PREFIX.$payloadB64.'.'.$this->sign($payloadB64);
    }

    private function sign(string $payloadB64): string
    {
        $key = (string) config('app.key', 'studycourse-local-admin-key');

        return $this->base64UrlEncode(hash_hmac('sha256', $payloadB64, $key, true));
    }

    private function base64UrlEncode(string $value): string
    {
        return rtrim(strtr(base64_encode($value), '+/', '-_'), '=');
    }

    private function base64UrlDecode(string $value): string
    {
        $padding = strlen($value) % 4;
        if ($padding > 0) {
            $value .= str_repeat('=', 4 - $padding);
        }

        return base64_decode(strtr($value, '-_', '+/')) ?: '';
    }
}
