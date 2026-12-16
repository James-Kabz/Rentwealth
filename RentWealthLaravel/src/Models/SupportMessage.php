<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Support conversation with explicitly identified author. */
class SupportMessage extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'support_messages';
    public const UPDATED_AT = null;

    protected $hidden = ['body_ciphertext'];

    protected function casts(): array
    {
        return [
            'created_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function supportTicket(): BelongsTo
    {
        return $this->belongsTo(SupportTicket::class, 'support_ticket_id', 'id');
    }

    public function authorUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'author_user_id', 'id');
    }

    public function attachmentDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'attachment_document_id', 'id');
    }
}
