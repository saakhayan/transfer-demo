import 'package:flutter/material.dart';

void main() {
  runApp(const TransferApp());
}

class TransferApp extends StatelessWidget {
  const TransferApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Transfer Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E6FDE)),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

// --- 1. ЭКРАН ВХОДА ---
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.directions_bus, size: 80, color: Color(0xFF2E6FDE)),
              const SizedBox(height: 20),
              const Text('Вход в приложение', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 40),
              FilledButton.icon(
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Сканировать QR провайдера'),
                onPressed: () {
                  // Имитация сканирования и перехода к SMS
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SmsScreen()));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- 2. ЭКРАН SMS ---
class SmsScreen extends StatelessWidget {
  const SmsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Подтверждение')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text('Введите любой код из 4 цифр'),
            const SizedBox(height: 20),
            TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: '0000', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                // Переход на главный экран
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
              },
              child: const Text('Подтвердить'),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 3. ГЛАВНЫЙ ЭКРАН (ЛИЧНЫЙ КАБИНЕТ) ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int balance = 5000; // Баланс в рублях

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Личный кабинет')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Баланс', style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 8),
                    Text('$balance ₽', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(8)),
                      child: const Text('Скидка 5%', style: TextStyle(color: Colors.green)),
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Сканировать QR в салоне'),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 60)),
              onPressed: () async {
                // Переход на экран сканера. Ждем результата оплаты.
                final newBalance = await Navigator.push<int>(
                  context,
                  MaterialPageRoute(builder: (_) => ScanScreen(currentBalance: balance)),
                );
                
                if (newBalance != null) {
                  setState(() {
                    balance = newBalance;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// --- 4. ЭКРАН СКАНЕРА ---
class ScanScreen extends StatelessWidget {
  final int currentBalance;
  const ScanScreen({super.key, required this.currentBalance});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Сканер QR')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blue, width: 4),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.qr_code, size: 100, color: Colors.grey),
            ),
            const SizedBox(height: 40),
            FilledButton(
              onPressed: () {
                // Имитация успешного сканирования -> переход к оплате
                Navigator.pushReplacement(
                  context, 
                  MaterialPageRoute(builder: (_) => PaymentScreen(currentBalance: currentBalance))
                );
              },
              child: const Text('Имитация: QR найден'),
            )
          ],
        ),
      ),
    );
  }
}

// --- 5. ЭКРАН ОПЛАТЫ ---
class PaymentScreen extends StatefulWidget {
  final int currentBalance;
  const PaymentScreen({super.key, required this.currentBalance});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int count = 1;
  List<bool> isDiscount = [false];
  final int basePrice = 150;

  @override
  Widget build(BuildContext context) {
    // Скидка 5% для полной цены
    int fullPrice = (basePrice * 0.95).round(); 
    // Льготная 50%
    int discountPrice = (basePrice * 0.5).round(); 

    int total = 0;
    for (int i = 0; i < count; i++) {
      total += isDiscount[i] ? discountPrice : fullPrice;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Маршрут 42 · Автобус')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Сколько поездок оплатить', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: count > 1 ? () => setState(() { count--; isDiscount.removeLast(); }) : null,
                      icon: const Icon(Icons.remove_circle, size: 36),
                    ),
                    Text('$count', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                    IconButton(
                      onPressed: count < 10 ? () => setState(() { count++; isDiscount.add(false); }) : null,
                      icon: const Icon(Icons.add_circle, size: 36),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ...List.generate(count, (index) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          CircleAvatar(child: Text('${index + 1}')),
                          const SizedBox(width: 16),
                          Expanded(
                            child: SegmentedButton<bool>(
                              segments: [
                                ButtonSegment(value: false, label: Text('Полная ($fullPrice ₽)')),
                                ButtonSegment(value: true, label: Text('Льготная ($discountPrice ₽)')),
                              ],
                              selected: {isDiscount[index]},
                              onSelectionChanged: (val) {
                                setState(() { isDiscount[index] = val.first; });
                              },
                            ),
                          )
                        ],
                      ),
                    ),
                  );
                })
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Итого:', style: TextStyle(fontSize: 20)),
                    Text('$total ₽', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  onPressed: widget.currentBalance >= total 
                      ? () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => SuccessScreen(newBalance: widget.currentBalance - total)),
                          );
                        } 
                      : null,
                  child: Text(widget.currentBalance >= total ? 'Оплатить $total ₽' : 'Недостаточно средств'),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

// --- 6. ЭКРАН УСПЕХА ---
class SuccessScreen extends StatelessWidget {
  final int newBalance;
  const SuccessScreen({super.key, required this.newBalance});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 100),
              const SizedBox(height: 20),
              const Text('Оплачено!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text('Счётчик у водителя обновлён.', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 40),
              FilledButton(
                onPressed: () {
                  // Возвращаемся на главный экран и передаем новый баланс
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (route) => false,
                  );
                  // В реальном приложении баланс бы подтягивался с сервера,
                  // но для демо мы просто имитируем вход заново.
                },
                child: const Text('Вернуться в кабинет'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
