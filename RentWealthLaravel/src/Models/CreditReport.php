<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Immutable report snapshot, including policy identity and corrected/superseded report linkage. */
class CreditReport extends RentWealthModel
{
    use AppendOnly;

    protected $table = 'credit_reports';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'issued_at' => 'immutable_datetime',
            'valid_until' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
        ];
    }

    public function tenantIdentity(): BelongsTo
    {
        return $this->belongsTo(TenantIdentity::class, 'tenant_identity_id', 'id');
    }

    public function scoreSnapshot(): BelongsTo
    {
        return $this->belongsTo(ScoreSnapshot::class, 'score_snapshot_id', 'id');
    }

    public function artifactDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'artifact_document_id', 'id');
    }

    public function supersedesReport(): BelongsTo
    {
        return $this->belongsTo(CreditReport::class, 'supersedes_report_id', 'id');
    }

    public function creditReports(): HasMany
    {
        return $this->hasMany(CreditReport::class, 'supersedes_report_id', 'id');
    }

    public function reportShareGrants(): HasMany
    {
        return $this->hasMany(ReportShareGrant::class, 'credit_report_id', 'id');
    }
}
