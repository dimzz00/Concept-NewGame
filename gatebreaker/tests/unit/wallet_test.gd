extends "res://tests/TestCase.gd"

const Wallet = preload("res://src/application/wallet.gd")

func test_spend_exact_succeeds() -> void:
	var wallet = Wallet.new(10, 0)
	assert_true(wallet.spend(10, 0), "saldo tepat sama -> berhasil")
	assert_eq(wallet.credits(), 0, "saldo menjadi 0")

func test_spend_insufficient_rejects() -> void:
	var wallet = Wallet.new(9, 0)
	assert_false(wallet.spend(10, 0), "kurang 1 -> ditolak")
	assert_eq(wallet.credits(), 9, "saldo tidak berubah")

func test_earn_increases() -> void:
	var wallet = Wallet.new(0, 0)
	wallet.earn_credits(5)
	assert_eq(wallet.credits(), 5, "earn menambah kredit")

func test_never_negative() -> void:
	var wallet = Wallet.new(0, 0)
	assert_false(wallet.spend(100, 0), "tak bisa spend dari saldo kosong")
	assert_eq(wallet.credits(), 0, "saldo tidak negatif")

func test_energy_capped() -> void:
	var wallet = Wallet.new(0, 0, 10)
	wallet.earn_energy(100)
	assert_eq(wallet.energy(), 10, "energy clamp ke cap")

func test_total_earned_tracks_earn() -> void:
	var wallet = Wallet.new(0, 0)
	wallet.earn_credits(30)
	wallet.earn_credits(20)
	assert_eq(wallet.total_earned_credits(), 50, "total earned akumulatif")