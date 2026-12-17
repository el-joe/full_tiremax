<?php

namespace App\Notifications;

use Illuminate\Notifications\Notification;

/** In-site notice: a favourite got cheaper (`price_drop`) or an offer started (`offer_available`). */
class CustomerOfferNotification extends Notification
{
    /** @param array{ar: array, en: array} $params wording values per language */
    public function __construct(public string $type, public array $params, public array $extra = []) {}

    public function via(object $notifiable): array
    {
        return ['database'];
    }

    public function toArray(object $notifiable): array
    {
        return ['type' => $this->type, 'params' => $this->params] + $this->extra;
    }
}
