<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('lessons', function (Blueprint $table): void {
            $table->string('duration', 40)->nullable()->after('title');
            $table->text('summary')->nullable()->after('duration');
            $table->json('key_points')->nullable()->after('summary');
            $table->text('practice')->nullable()->after('key_points');
            $table->text('example')->nullable()->after('practice');
        });
    }

    public function down(): void
    {
        Schema::table('lessons', function (Blueprint $table): void {
            $table->dropColumn([
                'duration',
                'summary',
                'key_points',
                'practice',
                'example',
            ]);
        });
    }
};
