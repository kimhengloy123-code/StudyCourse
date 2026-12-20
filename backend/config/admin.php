<?php

return [
    'email' => env('ADMIN_EMAIL', 'kimhengloy123@gmail.com'),
    'password' => env('ADMIN_PASSWORD', ''),
    'token_ttl_seconds' => 60 * 60 * 24 * 7, // 7 days
];
