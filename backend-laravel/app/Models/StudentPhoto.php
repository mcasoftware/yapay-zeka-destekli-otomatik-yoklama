<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class StudentPhoto extends Model
{
    protected $fillable = [
        'student_id',
        'photo_path',
        'embedding'
    ];

    public function student(): BelongsTo
    {
        return $this->belongsTo(Student::class);
    }
}