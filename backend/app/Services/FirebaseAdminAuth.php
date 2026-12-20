<?php

namespace App\Services;

use Illuminate\Auth\AuthenticationException;
use Kreait\Firebase\Exception\AuthException;
use Kreait\Firebase\Factory;
use InvalidArgumentException;
use RuntimeException;

class FirebaseAdminAuth
{
    /**
     * @return array{id: string, username: string}
     */
    public function verifyAdminToken(string $idToken): array
    {
        $credentials = config('firebase.credentials');

        if (!\is_string($credentials) || !\is_file($credentials)) {
            throw new RuntimeException(
                'Set FIREBASE_CREDENTIALS to a valid Firebase service-account JSON file.',
            );
        }

        $auth = (new Factory)
            ->withServiceAccount($credentials)
            ->createAuth();

        try {
            $claims = $auth->verifyIdToken($idToken, true)->claims();
        } catch (AuthException|InvalidArgumentException) {
            throw new AuthenticationException('Firebase sign-in could not be verified.');
        }

        if ($claims->get('admin') !== true) {
            throw new AuthenticationException('This Firebase account is not an administrator.');
        }

        $id = $claims->get('sub');
        if (!\is_string($id) || $id === '') {
            throw new AuthenticationException('Firebase sign-in could not be verified.');
        }

        $email = $claims->get('email');

        return [
            'id' => $id,
            'username' => \is_string($email) && $email !== '' ? $email : $id,
        ];
    }
}
