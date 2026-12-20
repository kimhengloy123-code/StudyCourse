<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Lesson extends Model
{
    public $timestamps = false;

    protected $fillable = [
        'course_id',
        'position',
        'title',
        'duration',
        'summary',
        'key_points',
        'practice',
        'example',
        'sample_data',
        'image',
        'image_alt',
        'video',
    ];

    protected $casts = [
        'key_points' => 'array',
        'sample_data' => 'array',
    ];

    public function course(): BelongsTo
    {
        return $this->belongsTo(Course::class);
    }
}
