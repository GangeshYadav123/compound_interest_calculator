import 'package:flutter/material.dart';

import '../models/calculation_model.dart';
import '../services/storage_service.dart';

class SavedCalculationsScreen
    extends StatefulWidget {
  const SavedCalculationsScreen({
    super.key,
  });

  @override
  State<SavedCalculationsScreen>
      createState() =>
          _SavedCalculationsScreenState();
}

class _SavedCalculationsScreenState
    extends State<SavedCalculationsScreen> {
  List<CalculationModel> calculations = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();

    _loadCalculations();
  }

  // ============================================================
  // LOAD
  // ============================================================

  Future<void> _loadCalculations() async {
    final data =
        await StorageService.getCalculations();

    setState(() {
      calculations = data.reversed.toList();

      loading = false;
    });
  }

  // ============================================================
  // DELETE
  // ============================================================

  Future<void> _deleteCalculation(
    int originalIndex,
  ) async {
    await StorageService.deleteCalculation(
      originalIndex,
    );

    await _loadCalculations();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Saved Calculations',
        ),

        actions: [
          if (calculations.isNotEmpty)
            IconButton(
              icon: const Icon(
                Icons.delete_sweep,
              ),

              onPressed: _showDeleteAllDialog,
            ),
        ],
      ),

      body: loading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : calculations.isEmpty
              ? _emptyState()
              : RefreshIndicator(
                  onRefresh:
                      _loadCalculations,

                  child: ListView.builder(
                    padding:
                        const EdgeInsets.all(16),

                    itemCount:
                        calculations.length,

                    itemBuilder:
                        (context, index) {
                      final calculation =
                          calculations[index];

                      // Because the list is reversed
                      final originalIndex =
                          calculations.length -
                              1 -
                              index;

                      return _calculationCard(
                        calculation,
                        originalIndex,
                      );
                    },
                  ),
                ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [
            Icon(
              Icons.bookmark_border,
              size: 70,
              color:
                  Colors.grey.shade400,
            ),

            const SizedBox(height: 20),

            const Text(
              'No Saved Calculations',

              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Your saved calculations will appear here.',

              textAlign: TextAlign.center,

              style: TextStyle(
                color:
                    Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // CALCULATION CARD
  // ============================================================

  Widget _calculationCard(
    CalculationModel calculation,
    int originalIndex,
  ) {
    return Card(
      margin:
          const EdgeInsets.only(
        bottom: 14,
      ),

      child: Padding(
        padding:
            const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            Row(
              children: [
                const Icon(
                  Icons.calculate,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    '${calculation.fromDate} → ${calculation.toDate}',

                    style:
                        const TextStyle(
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),

                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                  ),

                  onPressed: () {
                    _deleteCalculation(
                      originalIndex,
                    );
                  },
                ),
              ],
            ),

            const Divider(),

            _row(
              'Principal',
              '₹${calculation.principal.toStringAsFixed(2)}',
            ),

            _row(
              'Rate',
              '${calculation.interestRate}%',
            ),

            _row(
              'Period',
              calculation.timePeriod,
            ),

            _row(
              'Interest',
              '₹${calculation.interestEarned.toStringAsFixed(2)}',
            ),

            const SizedBox(height: 8),

            Container(
              width: double.infinity,

              padding:
                  const EdgeInsets.all(12),

              decoration:
                  BoxDecoration(
                borderRadius:
                    BorderRadius.circular(
                  12,
                ),

                color:
                    Colors.grey.shade100,
              ),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  const Text(
                    'TOTAL AMOUNT',
                    style:
                        TextStyle(
                      fontSize: 12,
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    '₹${calculation.totalAmount.toStringAsFixed(2)}',

                    style:
                        const TextStyle(
                      fontSize: 22,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ROW
  // ============================================================

  Widget _row(
    String title,
    String value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 4,
      ),

      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color:
                    Colors.grey.shade600,
              ),
            ),
          ),

          Text(
            value,
            style:
                const TextStyle(
              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DELETE ALL DIALOG
  // ============================================================

  void _showDeleteAllDialog() {
    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Delete All?',
          ),

          content: const Text(
            'Are you sure you want to delete all saved calculations?',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child:
                  const Text('Cancel'),
            ),

            FilledButton(
              onPressed: () async {
                Navigator.pop(context);

                await StorageService
                    .clearAll();

                await _loadCalculations();
              },

              child:
                  const Text('Delete All'),
            ),
          ],
        );
      },
    );
  }
}