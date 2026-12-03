<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Teacher extends Model
{
    protected $fillable = [
        'first_name',
        'last_name',
        'user_id',
        'email'
    ];

    public function lessons(): HasMany
    {
        return $this->hasMany(Lesson::class);
    }
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}