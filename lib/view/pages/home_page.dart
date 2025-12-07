part of 'pages.dart';

/// ========================== HOME WITH BOTTOM NAV ==========================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = const <Widget>[
      DomesticPage(),
      InternationalPage(),
      ExtraPage(),
    ];
  }

  String get _title {
    switch (_selectedIndex) {
      case 0:
        return 'Domestic';
      case 1:
        return 'International';
      default:
        return 'Page 3';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,      // header biru
        foregroundColor: Colors.black,     // teks & icon putih
        title: Text(_title),
        centerTitle: true,
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,      // navbar biru
        selectedItemColor: Colors.black,   // icon & label putih (selected)
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping),
            label: 'Domestic',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.luggage),
            label: 'International',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Page 3',
          ),
        ],
      ),
    );
  }
}

/// ======================================================================
///  PAGE 1 - DOMESTIC
/// ======================================================================

class DomesticPage extends StatefulWidget {
  const DomesticPage({super.key});

  @override
  State<DomesticPage> createState() => _DomesticPageState();
}

class _DomesticPageState extends State<DomesticPage> {
  late HomeViewModel homeViewModel;

  final weightController = TextEditingController();

  final List<String> courierOptions = ["jne", "pos", "tiki", "lion", "sicepat"];
  String selectedCourier = "jne";

  int? selectedProvinceOriginId;
  int? selectedCityOriginId;
  int? selectedProvinceDestinationId;
  int? selectedCityDestinationId;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeViewModel = Provider.of<HomeViewModel>(context, listen: false);
      if (homeViewModel.provinceList.status == Status.notStarted) {
        homeViewModel.getProvinceList();
      }
    });
  }

  @override
  void dispose() {
    weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              // ---------------- CARD FORM DOMESTIC ----------------
              Card(
                color: Colors.white,
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: selectedCourier,
                              items: courierOptions
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c.toUpperCase()),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                setState(() {
                                  selectedCourier = v ?? "jne";
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              controller: weightController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Berat (gr)',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Origin",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                if (vm.provinceList.status ==
                                    Status.loading) {
                                  return const SizedBox(
                                    height: 40,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                          color: Colors.black),
                                    ),
                                  );
                                }
                                if (vm.provinceList.status == Status.error) {
                                  return Text(
                                    vm.provinceList.message ?? 'Error',
                                    style:
                                        const TextStyle(color: Colors.red),
                                  );
                                }

                                final provinces =
                                    vm.provinceList.data ?? [];
                                if (provinces.isEmpty) {
                                  return const Text('Tidak ada provinsi');
                                }

                                return DropdownButton<int>(
                                  isExpanded: true,
                                  value: selectedProvinceOriginId,
                                  hint: const Text('Pilih provinsi'),
                                  items: provinces
                                      .map(
                                        (p) => DropdownMenuItem<int>(
                                          value: p.id,
                                          child: Text(p.name ?? ''),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (newId) {
                                    setState(() {
                                      selectedProvinceOriginId = newId;
                                      selectedCityOriginId = null;
                                    });
                                    if (newId != null) {
                                      vm.getCityOriginList(newId);
                                    }
                                  },
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                if (vm.cityOriginList.status ==
                                    Status.notStarted) {
                                  return const Text(
                                    'Pilih provinsi dulu',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  );
                                }
                                if (vm.cityOriginList.status ==
                                    Status.loading) {
                                  return const SizedBox(
                                    height: 40,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                          color: Colors.black),
                                    ),
                                  );
                                }
                                if (vm.cityOriginList.status ==
                                    Status.error) {
                                  return Text(
                                    vm.cityOriginList.message ?? 'Error',
                                    style:
                                        const TextStyle(color: Colors.red),
                                  );
                                }

                                final cities =
                                    vm.cityOriginList.data ?? [];
                                if (cities.isEmpty) {
                                  return const Text(
                                    'Tidak ada kota',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  );
                                }

                                final validIds =
                                    cities.map((c) => c.id).toSet();
                                final validValue =
                                    validIds.contains(selectedCityOriginId)
                                        ? selectedCityOriginId
                                        : null;

                                return DropdownButton<int>(
                                  isExpanded: true,
                                  value: validValue,
                                  hint: const Text('Pilih kota'),
                                  items: cities
                                      .map(
                                        (c) => DropdownMenuItem<int>(
                                          value: c.id,
                                          child: Text(c.name ?? ''),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (newId) {
                                    setState(() {
                                      selectedCityOriginId = newId;
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Destination",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                if (vm.provinceList.status ==
                                    Status.loading) {
                                  return const SizedBox(
                                    height: 40,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                          color: Colors.black),
                                    ),
                                  );
                                }
                                if (vm.provinceList.status == Status.error) {
                                  return Text(
                                    vm.provinceList.message ?? 'Error',
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  );
                                }

                                final provinces =
                                    vm.provinceList.data ?? [];
                                if (provinces.isEmpty) {
                                  return const Text('Tidak ada provinsi');
                                }

                                return DropdownButton<int>(
                                  isExpanded: true,
                                  value: selectedProvinceDestinationId,
                                  hint: const Text('Pilih provinsi'),
                                  items: provinces
                                      .map(
                                        (p) => DropdownMenuItem<int>(
                                          value: p.id,
                                          child: Text(p.name ?? ''),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (newId) {
                                    setState(() {
                                      selectedProvinceDestinationId = newId;
                                      selectedCityDestinationId = null;
                                    });
                                    if (newId != null) {
                                      vm.getCityDestinationList(newId);
                                    }
                                  },
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                if (vm.cityDestinationList.status ==
                                    Status.notStarted) {
                                  return const Text(
                                    'Pilih provinsi dulu',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  );
                                }
                                if (vm.cityDestinationList.status ==
                                    Status.loading) {
                                  return const SizedBox(
                                    height: 40,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                          color: Colors.black),
                                    ),
                                  );
                                }
                                if (vm.cityDestinationList.status ==
                                    Status.error) {
                                  return Text(
                                    vm.cityDestinationList.message ?? 'Error',
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  );
                                }

                                final cities =
                                    vm.cityDestinationList.data ?? [];
                                if (cities.isEmpty) {
                                  return const Text(
                                    'Tidak ada kota',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  );
                                }

                                final validIds =
                                    cities.map((c) => c.id).toSet();
                                final validValue =
                                    validIds.contains(
                                            selectedCityDestinationId)
                                        ? selectedCityDestinationId
                                        : null;

                                return DropdownButton<int>(
                                  isExpanded: true,
                                  value: validValue,
                                  hint: const Text('Pilih kota'),
                                  items: cities
                                      .map(
                                        (c) => DropdownMenuItem<int>(
                                          value: c.id,
                                          child: Text(c.name ?? ''),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (newId) {
                                    setState(() {
                                      selectedCityDestinationId = newId;
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (selectedCityOriginId != null &&
                                selectedCityDestinationId != null &&
                                weightController.text.isNotEmpty &&
                                selectedCourier.isNotEmpty) {
                              final weight =
                                  int.tryParse(weightController.text) ?? 0;
                              if (weight <= 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content:
                                        Text('Berat harus lebih dari 0'),
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                                return;
                              }

                              homeViewModel.checkShipmentCost(
                                selectedCityOriginId!.toString(),
                                "city",
                                selectedCityDestinationId!.toString(),
                                "city",
                                weight,
                                selectedCourier,
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Lengkapi semua field!'),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: const EdgeInsets.all(16),
                          ),
                          child: const Text(
                            "Hitung Ongkir",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ---------------- CARD HASIL ONGKIR DOMESTIC ----------------
              Card(
                color: Colors.blue[50],
                elevation: 2,
                child: Consumer<HomeViewModel>(
                  builder: (context, vm, _) {
                    switch (vm.costList.status) {
                      case Status.loading:
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Colors.black,
                            ),
                          ),
                        );
                      case Status.error:
                        return Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Center(
                            child: Text(
                              vm.costList.message ?? 'Error',
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        );
                      case Status.completed:
                        if (vm.costList.data == null ||
                            vm.costList.data!.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(
                              child: Text("Tidak ada data ongkir."),
                            ),
                          );
                        }
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: vm.costList.data?.length ?? 0,
                          itemBuilder: (context, index) => CardCost(
                            vm.costList.data!.elementAt(index),
                          ),
                        );
                      default:
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: Text(
                              "Pilih kota dan klik Hitung Ongkir terlebih dulu.",
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                        );
                    }
                  },
                ),
              ),
            ],
          ),
        ),

        Consumer<HomeViewModel>(
          builder: (context, vm, _) {
            if (vm.isLoading) {
              return Container(
                color: Colors.black54,
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }
}

/// ======================================================================
///  PAGE 2 - INTERNATIONAL (Origin Indonesia + provinsi & kota)
/// ======================================================================

class InternationalPage extends StatefulWidget {
  const InternationalPage({super.key});

  @override
  State<InternationalPage> createState() => _InternationalPageState();
}

class _InternationalPageState extends State<InternationalPage> {
  final weightController = TextEditingController();
  final destinationSearchController = TextEditingController();

  final List<String> courierOptions = ["jne", "pos", "tiki"];
  String selectedCourier = "jne";

  bool lowestPrice = true; // Termurah / Termahal

  int? selectedProvinceOriginId;
  int? selectedCityOriginId;
  int? selectedDestinationCountryId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = Provider.of<HomeViewModel>(context, listen: false);
      if (vm.provinceList.status == Status.notStarted) vm.getProvinceList();
    });
  }

  @override
  void dispose() {
    weightController.dispose();
    destinationSearchController.dispose();
    super.dispose();
  }

  void _onHitungOngkir(BuildContext context, HomeViewModel vm) {
    if (selectedCityOriginId == null ||
        selectedDestinationCountryId == null ||
        weightController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Lengkapi origin, destination, dan berat."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final weight = int.tryParse(weightController.text) ?? 0;
    if (weight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Berat harus lebih dari 0"),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    vm.checkInternationalShipmentCost(
      selectedCityOriginId!,        // kota origin Indonesia
      selectedDestinationCountryId!,// negara tujuan
      weight,
      selectedCourier,
      lowestPrice,                  // termurah / termahal
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeViewModel>(
      builder: (context, vm, _) {
        return Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ================= Kurir & Berat =================
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButton<String>(
                          value: selectedCourier,
                          isExpanded: true,
                          items: courierOptions
                              .map((c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(c.toUpperCase()),
                                  ))
                              .toList(),
                          onChanged: (v) => setState(() {
                            selectedCourier = v ?? "jne";
                          }),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: weightController,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: "Berat (gr)"),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ================= Origin (Indonesia) =================
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Origin (Indonesia)",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildProvinceOriginDropdown(vm),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildCityOriginDropdown(vm),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ================= Termurah / Termahal =================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Sorting Harga:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          const Text("Termurah"),
                          Switch(
                            value: lowestPrice,
                            onChanged: (val) =>
                                setState(() => lowestPrice = val),
                          ),
                          const Text("Termahal"),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ================= Search Negara =================
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Destination (International)",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: destinationSearchController,
                          decoration: const InputDecoration(
                            labelText: "Cari negara (min 3 huruf)",
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.search),
                        onPressed: () {
                          vm.searchInternationalDestination(
                              destinationSearchController.text);
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  _buildDestinationList(vm),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _onHitungOngkir(context, vm),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.all(16),
                      ),
                      child: const Text(
                        "Hitung Ongkir Internasional",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ================= HASIL ONGKIR =================
                  _buildResult(vm),
                ],
              ),
            ),

            if (vm.isLoading)
              Container(
                color: Colors.black54,
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
          ],
        );
      },
    );
  }

  // ---------- Origin dropdown helpers ----------

  Widget _buildProvinceOriginDropdown(HomeViewModel vm) {
    if (vm.provinceList.status == Status.loading) {
      return const SizedBox(
        height: 40,
        child: Center(
          child: CircularProgressIndicator(color: Colors.black),
        ),
      );
    }

    if (vm.provinceList.status == Status.error) {
      return Text(
        vm.provinceList.message ?? 'Error provinsi',
        style: const TextStyle(color: Colors.red, fontSize: 12),
      );
    }

    final provinces = vm.provinceList.data ?? [];
    if (provinces.isEmpty) {
      return const Text(
        'Tidak ada provinsi',
        style: TextStyle(fontSize: 12, color: Colors.grey),
      );
    }

    return DropdownButton<int>(
      isExpanded: true,
      value: selectedProvinceOriginId,
      hint: const Text('Provinsi'),
      items: provinces
          .map(
            (p) => DropdownMenuItem<int>(
              value: p.id,
              child: Text(p.name ?? ''),
            ),
          )
          .toList(),
      onChanged: (newId) {
        setState(() {
          selectedProvinceOriginId = newId;
          selectedCityOriginId = null;
        });
        if (newId != null) {
          vm.getCityOriginList(newId);
        }
      },
    );
  }

  Widget _buildCityOriginDropdown(HomeViewModel vm) {
    if (vm.cityOriginList.status == Status.notStarted) {
      return const Text(
        'Pilih provinsi dulu',
        style: TextStyle(fontSize: 12, color: Colors.grey),
      );
    }

    if (vm.cityOriginList.status == Status.loading) {
      return const SizedBox(
        height: 40,
        child: Center(
          child: CircularProgressIndicator(color: Colors.black),
        ),
      );
    }

    if (vm.cityOriginList.status == Status.error) {
      return Text(
        vm.cityOriginList.message ?? 'Error kota',
        style: const TextStyle(color: Colors.red, fontSize: 12),
      );
    }

    final cities = vm.cityOriginList.data ?? [];
    if (cities.isEmpty) {
      return const Text(
        'Tidak ada kota',
        style: TextStyle(fontSize: 12, color: Colors.grey),
      );
    }

    final validIds = cities.map((c) => c.id).toSet();
    final validValue =
        validIds.contains(selectedCityOriginId) ? selectedCityOriginId : null;

    return DropdownButton<int>(
      isExpanded: true,
      value: validValue,
      hint: const Text('Kota'),
      items: cities
          .map(
            (c) => DropdownMenuItem<int>(
              value: c.id,
              child: Text(c.name ?? ''),
            ),
          )
          .toList(),
      onChanged: (newId) {
        setState(() {
          selectedCityOriginId = newId;
        });
      },
    );
  }

  // ---------- Destination international list ----------

  Widget _buildDestinationList(HomeViewModel vm) {
    switch (vm.internationalDestinationList.status) {
      case Status.loading:
        return const LinearProgressIndicator();
      case Status.error:
        return Text(
          vm.internationalDestinationList.message ?? "Error",
          style: const TextStyle(color: Colors.red),
        );
      case Status.completed:
        final data = vm.internationalDestinationList.data ?? [];
        if (data.isEmpty) {
          return const Text("Tidak ditemukan negara.");
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: data.length,
          itemBuilder: (context, i) {
            final item = data[i];

            return ListTile(
              tileColor: selectedDestinationCountryId == item.countryId
                  ? Colors.blue[50]
                  : Colors.grey[200],
              title: Text(item.countryName ?? ""),
              onTap: () => setState(() {
                selectedDestinationCountryId = item.countryId;
              }),
            );
          },
        );

      default:
        return const SizedBox.shrink();
    }
  }

  // ---------- Hasil ongkir international ----------

  Widget _buildResult(HomeViewModel vm) {
    switch (vm.internationalCostList.status) {
      case Status.loading:
        return const CircularProgressIndicator();

      case Status.error:
        return Text(
          vm.internationalCostList.message ?? "Error",
          style: const TextStyle(color: Colors.red),
        );

      case Status.completed:
        final data = vm.internationalCostList.data ?? [];
        if (data.isEmpty) return const Text("Tidak ada data ongkir.");

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: data.length,
          itemBuilder: (_, i) => CardCost(data[i]),
        );

      default:
        return const Text("Masukkan data terlebih dahulu");
    }
  }
}

/// ======================================================================
///  PAGE 3 - HELLO WORLD
/// ======================================================================

class ExtraPage extends StatelessWidget {
  const ExtraPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        "Hello World",
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
