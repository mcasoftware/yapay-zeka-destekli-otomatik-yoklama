<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class Lesson extends Model
{
    protected $fillable = [
        'teacher_id',
        'lesson_code',
        'lesson_name',
        'department',
        'class_name',
        'day',
        'start_time',
        'end_time'
    ];

    public function attendances(): HasMany
    {
        return $this->hasMany(Attendance::class);
    }
    public function students(): BelongsToMany
    {
        return $this->belongsToMany(Student::class);
    }
}