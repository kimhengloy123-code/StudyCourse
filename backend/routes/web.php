<?php

use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Route;

$serveFrontend = static function () {
    $spaIndex = public_path('app.html');
    if (File::isFile($spaIndex)) {
        return response()->file($spaIndex, [
            'Content-Type' => 'text/html; charset=UTF-8',
        ]);
    }

    return view('welcome');
};

Route::get('/', $serveFrontend);

Route::get('/{any}', $serveFrontend)
    ->where('any', '^(?!api(?:/|$)|storage(?:/|$)|up(?:/|$)).*$');
