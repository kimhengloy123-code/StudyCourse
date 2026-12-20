<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('lessons', function (Blueprint $table): void {
            $table->json('sample_data')->nullable()->after('example');
            $table->string('image', 255)->nullable()->after('sample_data');
            $table->string('image_alt', 200)->nullable()->after('image');
        });
    }

    public function down(): void
    {
        Schema::table('lessons', function (Blueprint $table): void {
            $table->dropColumn([
                'sample_data',
                'image',
                'image_alt',
            ]);
        });
    }
};
