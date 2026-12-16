<?php

declare(strict_types=1);

namespace RentWealth\Tenancy;

use Closure;
use Illuminate\Support\Str;
use LogicException;

final class OrganizationContext
{
    private ?string $organizationId = null;
    private ?string $userId = null;

    public function active(): bool
    {
        return $this->organizationId !== null;
    }

    public function id(): string
    {
        return $this->organizationId ?? throw new LogicException('Workspace context is required. Use WorkspaceSession after authorization.');
    }

    public function userId(): ?string
    {
        return $this->userId;
    }

    /** Internal context management, not an authorization decision. */
    public function during(string $organizationId, string $userId, Closure $callback): mixed
    {
        if (! Str::isUuid($organizationId) || ! Str::isUuid($userId)) {
            throw new LogicException('Workspace and actor IDs must be valid UUIDs.');
        }
        if ($this->active()) {
            if ($this->id() !== $organizationId || $this->userId !== $userId) {
                throw new LogicException('Cannot change workspace or actor inside an active session.');
            }
            return $callback();
        }
        $this->organizationId = $organizationId;
        $this->userId = $userId;
        try {
            return $callback();
        } finally {
            $this->organizationId = $this->userId = null;
        }
    }
}
