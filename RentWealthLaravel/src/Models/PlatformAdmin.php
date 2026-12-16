<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Approved platform staff accounts. */
class PlatformAdmin extends RentWealthModel
{
    protected $table = 'platform_admins';

    protected $attributes = [
        'status' => 'active',
    ];

    protected function casts(): array
    {
        return [
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id', 'id');
    }

    public function approvedByAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'approved_by_admin_id', 'id');
    }

    public function platformAdmins(): HasMany
    {
        return $this->hasMany(PlatformAdmin::class, 'approved_by_admin_id', 'id');
    }

    public function platformAdminRoleAssignments(): HasMany
    {
        return $this->hasMany(PlatformAdminRoleAssignment::class, 'platform_admin_id', 'id');
    }

    public function platformAuditLogs(): HasMany
    {
        return $this->hasMany(PlatformAuditLog::class, 'platform_admin_id', 'id');
    }

    public function supportTickets(): HasMany
    {
        return $this->hasMany(SupportTicket::class, 'assigned_admin_id', 'id');
    }

    public function supportAccessSessions(): HasMany
    {
        return $this->hasMany(SupportAccessSession::class, 'platform_admin_id', 'id');
    }

    public function organizationDeletionRequests(): HasMany
    {
        return $this->hasMany(OrganizationDeletionRequest::class, 'reviewed_by_admin_id', 'id');
    }

    public function verificationApplications(): HasMany
    {
        return $this->hasMany(VerificationApplication::class, 'assigned_reviewer_admin_id', 'id');
    }

    public function verificationChecks(): HasMany
    {
        return $this->hasMany(VerificationCheck::class, 'performed_by_admin_id', 'id');
    }

    public function verificationDecisions(): HasMany
    {
        return $this->hasMany(VerificationDecision::class, 'reviewer_admin_id', 'id');
    }

    public function managementAgreements(): HasMany
    {
        return $this->hasMany(ManagementAgreement::class, 'verified_by_admin_id', 'id');
    }

    public function payoutAccountVerifications(): HasMany
    {
        return $this->hasMany(PayoutAccountVerification::class, 'reviewed_by_admin_id', 'id');
    }

    public function tenantVerifications(): HasMany
    {
        return $this->hasMany(TenantVerification::class, 'reviewed_by_admin_id', 'id');
    }

    public function scorePolicyVersions(): HasMany
    {
        return $this->hasMany(ScorePolicyVersion::class, 'approved_by_admin_id', 'id');
    }

    public function creditDisputes(): HasMany
    {
        return $this->hasMany(CreditDispute::class, 'reviewed_by_admin_id', 'id');
    }

    public function creditRiskFlagsViaRaisedByAdmin(): HasMany
    {
        return $this->hasMany(CreditRiskFlag::class, 'raised_by_admin_id', 'id');
    }

    public function creditRiskFlagsViaResolvedByAdmin(): HasMany
    {
        return $this->hasMany(CreditRiskFlag::class, 'resolved_by_admin_id', 'id');
    }

    public function creditReviewAccessGrantsViaReviewerAdmin(): HasMany
    {
        return $this->hasMany(CreditReviewAccessGrant::class, 'reviewer_admin_id', 'id');
    }

    public function creditReviewAccessGrantsViaApprovedByAdmin(): HasMany
    {
        return $this->hasMany(CreditReviewAccessGrant::class, 'approved_by_admin_id', 'id');
    }

    public function creditReviewAccessLogs(): HasMany
    {
        return $this->hasMany(CreditReviewAccessLog::class, 'actor_admin_id', 'id');
    }

    public function referralRewards(): HasMany
    {
        return $this->hasMany(ReferralReward::class, 'approved_by_admin_id', 'id');
    }
}
