<?php

namespace App\Models;

use App\Models\Concerns\NormalizesPhone;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class Order extends Model
{
    use HasFactory, SoftDeletes, NormalizesPhone;

    public function phoneSourceColumn(): string
    {
        return 'customer_phone';
    }

    public const TYPE_BASRA = 'basra';
    public const TYPE_DELIVERY = 'delivery';

    public const STATUS_PENDING = 'pending';
    public const STATUS_CONFIRMED = 'confirmed';
    public const STATUS_PROCESSING = 'processing';
    public const STATUS_SHIPPED = 'shipped';
    public const STATUS_DELIVERED = 'delivered';
    public const STATUS_COMPLETED = 'completed';
    public const STATUS_CANCELLED = 'cancelled';
    public const STATUS_REFUNDED = 'refunded';

    protected $fillable = [
        'reference',
        'customer_id',
        'governorate_id',
        'branch_id',
        'type',
        'status',
        'payment_method',
        'payment_status',
        'subtotal',
        'discount',
        'offer_id',
        'shipping_fee',
        'installation_fee',
        'total',
        'customer_name',
        'customer_phone',
        'customer_email',
        'customer_locale',
        'is_guest',
        'guest_token',
        'phone_normalized',
        'shipping_address',
        'tracking_number',
        'daftra_invoice_id',
        'daftra_invoice_url',
        'daftra_meta',
        'notes',
        'cancellation_reason',
        'down_payment',
        'installment_months',
        'payment_proof',
        'placed_at',
    ];

    protected $hidden = ['guest_token'];

    protected $casts = [
        'subtotal' => 'decimal:2',
        'discount' => 'decimal:2',
        'shipping_fee' => 'decimal:2',
        'installation_fee' => 'decimal:2',
        'total' => 'decimal:2',
        'down_payment' => 'decimal:2',
        'daftra_meta' => 'array',
        'is_guest' => 'boolean',
        'placed_at' => 'datetime',
    ];

    public function customer(): BelongsTo
    {
        return $this->belongsTo(Customer::class);
    }

    public function governorate(): BelongsTo
    {
        return $this->belongsTo(Governorate::class);
    }

    public function branch(): BelongsTo
    {
        return $this->belongsTo(Branch::class);
    }

    public function installments(): HasMany
    {
        return $this->hasMany(OrderInstallment::class)->orderBy('sequence');
    }

    public function items(): HasMany
    {
        return $this->hasMany(OrderItem::class);
    }

    public function statusLogs(): HasMany
    {
        return $this->hasMany(OrderStatusLog::class);
    }

    public function bookings(): HasMany
    {
        return $this->hasMany(Booking::class);
    }

    public function whatsappLogs(): HasMany
    {
        return $this->hasMany(WhatsappLog::class);
    }

    public function payments(): HasMany
    {
        return $this->hasMany(Payment::class);
    }
}
