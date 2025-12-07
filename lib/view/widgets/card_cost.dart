part of 'widgets.dart';

class CardCost extends StatelessWidget {
  final Costs data;

  const CardCost(this.data, {super.key});

  @override
  Widget build(BuildContext context) {
    // Sesuaikan dengan field model Costs kamu
    final courierName = data.name ?? '-';
    final courierCode = data.code ?? '-';
    final service     = data.service ?? '-';
    final description = data.description ?? '-';
    final costValue   = (data.cost ?? 0).toInt();
    final etd         = data.etd ?? '-';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          _showDetailDialog(
            context: context,
            courierName: courierName,
            courierCode: courierCode,
            service: service,
            description: description,
            costValue: costValue,
            etd: etd,
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              const Icon(
                Icons.local_shipping,
                size: 32,
                color: Colors.blue,
              ),
              const SizedBox(width: 12),

              // Info singkat di kartu
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      courierName, // tanpa ($courierCode)
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),

                    Text(
                      service,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      // pakai etd apa adanya, tidak ditambah "hari" lagi
                      'Estimasi: $etd',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Harga
              Text(
                'Rp$costValue',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===================== ALERT DIALOG DETAIL =====================

  void _showDetailDialog({
    required BuildContext context,
    required String courierName,
    required String courierCode,
    required String service,
    required String description,
    required int costValue,
    required String etd,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          contentPadding: const EdgeInsets.all(16),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header dialog
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      child: Icon(Icons.local_shipping),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            courierName,   // tanpa ($courierCode)
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Kode: $courierCode · $service',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(),

                _detailRow('Nama Kurir', courierName),
                _detailRow('Kode', courierCode),
                _detailRow('Layanan', service),
                _detailRow('Deskripsi', description),
                _detailRow('Biaya', 'Rp$costValue'),
                // pakai etd apa adanya, tanpa menambah "hari"
                _detailRow('Estimasi Pengiriman', etd),
              ],
            ),
          ),
        );
      },
    );
  }

  // ===================== ROW DETAIL =====================

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
          const Text(' : '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
