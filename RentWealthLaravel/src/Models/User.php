<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

/** Authentication identity; a user can join several organizations. */
class User extends Authenticatable
{
    use HasUuids;

    protected $table = 'users';
    public $incrementing = false;
    protected $keyType = 'string';
    protected $guarded = ['*'];
    protected $dateFormat = 'Y-m-d H:i:s.uP';

    protected $hidden = ['password_hash', 'mfa_secret_ref'];

    protected $attributes = [
        'status' => 'active',
    ];

    protected function casts(): array
    {
        return [
            'password_hash' => 'hashed',
            'email_verified_at' => 'immutable_datetime',
            'phone_verified_at' => 'immutable_datetime',
            'last_login_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function getAuthPasswordName(): string
    {
        return 'password_hash';
    }

    public function getRememberTokenName(): string
    {
        return ''; // No remember-token column; use a separate audited token store.
    }

    public function tenantIdentity(): HasOne
    {
        return $this->hasOne(TenantIdentity::class, 'user_id', 'id');
    }

    public function documents(): HasMany
    {
        return $this->hasMany(Document::class, 'uploaded_by_user_id', 'id');
    }

    public function platformAdmin(): HasOne
    {
        return $this->hasOne(PlatformAdmin::class, 'user_id', 'id');
    }

    public function supportMessages(): HasMany
    {
        return $this->hasMany(SupportMessage::class, 'author_user_id', 'id');
    }

    public function organizations(): HasMany
    {
        return $this->hasMany(Organization::class, 'owner_user_id', 'id');
    }

    public function organizationMemberships(): HasMany
    {
        return $this->hasMany(OrganizationMembership::class, 'user_id', 'id');
    }

    public function organizationInvitations(): HasMany
    {
        return $this->hasMany(OrganizationInvitation::class, 'accepted_by_user_id', 'id');
    }

    public function organizationStatusHistory(): HasMany
    {
        return $this->hasMany(OrganizationStatusHistory::class, 'changed_by_user_id', 'id');
    }

    public function verificationApplications(): HasMany
    {
        return $this->hasMany(VerificationApplication::class, 'applicant_user_id', 'id');
    }

    public function verificationEvidenceRevisions(): HasMany
    {
        return $this->hasMany(VerificationEvidenceRevision::class, 'submitted_by_user_id', 'id');
    }

    public function verificationApplicationEvents(): HasMany
    {
        return $this->hasMany(VerificationApplicationEvent::class, 'actor_user_id', 'id');
    }

    public function managementAgreementEvents(): HasMany
    {
        return $this->hasMany(ManagementAgreementEvent::class, 'actor_user_id', 'id');
    }

    public function leaseTerms(): HasMany
    {
        return $this->hasMany(LeaseTerm::class, 'accepted_by_user_id', 'id');
    }

    public function installmentPlans(): HasMany
    {
        return $this->hasMany(InstallmentPlan::class, 'accepted_by_user_id', 'id');
    }

    public function unitTransfers(): HasMany
    {
        return $this->hasMany(UnitTransfer::class, 'accepted_by_user_id', 'id');
    }

    public function collectionBlocks(): HasMany
    {
        return $this->hasMany(CollectionBlock::class, 'recorded_by_user_id', 'id');
    }

    public function creditDisputes(): HasMany
    {
        return $this->hasMany(CreditDispute::class, 'opened_by_user_id', 'id');
    }

    public function tenantConsents(): HasMany
    {
        return $this->hasMany(TenantConsent::class, 'granted_by_user_id', 'id');
    }

    public function reportShareGrants(): HasMany
    {
        return $this->hasMany(ReportShareGrant::class, 'created_by_user_id', 'id');
    }

    public function reportAccessLogs(): HasMany
    {
        return $this->hasMany(ReportAccessLog::class, 'accessed_by_user_id', 'id');
    }

    public function documentAccessGrants(): HasMany
    {
        return $this->hasMany(DocumentAccessGrant::class, 'grantee_user_id', 'id');
    }

    public function reportRecipients(): HasMany
    {
        return $this->hasMany(ReportRecipient::class, 'verified_user_id', 'id');
    }

    public function creditReviewCases(): HasMany
    {
        return $this->hasMany(CreditReviewCase::class, 'opened_by_user_id', 'id');
    }

    public function paymentDisputes(): HasMany
    {
        return $this->hasMany(PaymentDispute::class, 'opened_by_user_id', 'id');
    }

    public function maintenanceUpdates(): HasMany
    {
        return $this->hasMany(MaintenanceUpdate::class, 'author_user_id', 'id');
    }

    public function notifications(): HasMany
    {
        return $this->hasMany(Notification::class, 'recipient_user_id', 'id');
    }

    public function organizationAuditLogs(): HasMany
    {
        return $this->hasMany(OrganizationAuditLog::class, 'actor_user_id', 'id');
    }

    public function idempotencyKeys(): HasMany
    {
        return $this->hasMany(IdempotencyKey::class, 'actor_user_id', 'id');
    }

    public function referrals(): HasMany
    {
        return $this->hasMany(Referral::class, 'referrer_user_id', 'id');
    }
}
