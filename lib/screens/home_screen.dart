import 'dart:math';

import 'package:flutter/material.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/calculation_model.dart';
import '../services/number_to_words_service.dart';
import '../services/storage_service.dart';
import 'saved_calculations_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ============================================================
  // DATE TYPE
  // ============================================================

  bool isBS = true;

  // ============================================================
  // BS DATES
  // ============================================================

  NepaliDateTime? fromBSDate;
  NepaliDateTime? toBSDate;

  // ============================================================
  // AD DATES
  // ============================================================

  DateTime? fromADDate;
  DateTime? toADDate;

  // ============================================================
  // INPUT CONTROLLERS
  // ============================================================

  final TextEditingController principalController =
      TextEditingController();

  final TextEditingController rateController =
      TextEditingController();

  // ============================================================
  // RESULT VARIABLES
  // ============================================================

  bool calculated = false;

  double totalAmount = 0.0;

  double interestEarned = 0.0;

  String timePeriod = '';

  // ============================================================
  // INIT STATE
  // ============================================================

  @override
  void initState() {
    super.initState();

    // Today's date
    toBSDate = NepaliDateTime.now();

    toADDate = DateTime.now();
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    principalController.dispose();
    rateController.dispose();

    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Compound Interest',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          IconButton(
            tooltip: 'Saved Calculations',

            icon: const Icon(
              Icons.bookmark,
            ),

            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const SavedCalculationsScreen(),
                ),
              );
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            // ==================================================
            // HEADER
            // ==================================================

            Center(
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    height: 100,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Compound Interest Calculator',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Calculate compound interest using BS or AD dates.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ==================================================
            // DATE TYPE
            // ==================================================

            const Text(
              'Date Type',

              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,

              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment<bool>(
                    value: true,

                    label: Text('BS'),

                    icon: Icon(
                      Icons.calendar_month,
                    ),
                  ),

                  ButtonSegment<bool>(
                    value: false,

                    label: Text('AD'),

                    icon: Icon(
                      Icons.calendar_today,
                    ),
                  ),
                ],

                selected: {isBS},

                onSelectionChanged: (value) {
                  setState(() {
                    isBS = value.first;

                    calculated = false;
                  });
                },
              ),
            ),

            const SizedBox(height: 24),

            // ==================================================
            // FROM DATE
            // ==================================================

            const Text(
              'From Date',

              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            _dateField(
              text: _getFromDateText(),

              icon: Icons.calendar_month,

              onTap: _selectFromDate,
            ),

            const SizedBox(height: 20),

            // ==================================================
            // TO DATE
            // ==================================================

            const Text(
              'To Date',

              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            _dateField(
              text: _getToDateText(),

              icon: Icons.today,

              onTap: _selectToDate,
            ),

            const SizedBox(height: 20),

            // ==================================================
            // PRINCIPAL
            // ==================================================

            const Text(
              'Principal Amount',

              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: principalController,

              keyboardType:
                  const TextInputType.numberWithOptions(
                decimal: true,
              ),

              decoration:
                  const InputDecoration(
                prefixText: 'रु ',

                hintText:
                    'Enter principal amount',

                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            // ==================================================
            // MONTHLY INTEREST RATE
            // ==================================================

            const Text(
              'Monthly Interest Rate',

              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: rateController,

              keyboardType:
                  const TextInputType.numberWithOptions(
                decimal: true,
              ),

              decoration:
                  const InputDecoration(
                hintText:
                    'Enter monthly interest rate',

                suffixText:
                    '% / month',

                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Example: 2.5 means 2.5% per month',

              style: TextStyle(
                fontSize: 12,
                color:
                    Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 30),

            // ==================================================
            // CALCULATE BUTTON
            // ==================================================

            Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6366F1).withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: _calculateInterest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(
                  Icons.auto_graph,
                  color: Colors.white,
                ),
                label: const Text(
                  'Calculate Interest',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            // ==================================================
            // RESULT
            // ==================================================

            if (calculated) ...[
              const SizedBox(height: 30),

              _buildResultCard(),
            ],

            const SizedBox(height: 40),
            
            Center(
              child: Text(
                'Developed by Gangesh Yadav',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SELECT FROM DATE
  // ============================================================

  Future<void> _selectFromDate() async {
    if (isBS) {
      final selected =
          await showMaterialDatePicker(
        context: context,

        initialDate:
            fromBSDate ??
                NepaliDateTime.now(),

        firstDate:
            NepaliDateTime(
          1970,
          1,
          1,
        ),

        lastDate:
            NepaliDateTime(
          2250,
          12,
          30,
        ),
      );

      if (selected != null) {
        setState(() {
          fromBSDate = selected;

          fromADDate =
              selected.toDateTime();

          calculated = false;
        });
      }
    } else {
      final selected =
          await showDatePicker(
        context: context,

        initialDate:
            fromADDate ??
                DateTime.now(),

        firstDate:
            DateTime(1970),

        lastDate:
            DateTime(2250),
      );

      if (selected != null) {
        setState(() {
          fromADDate = selected;

          fromBSDate =
              selected.toNepaliDateTime();

          calculated = false;
        });
      }
    }
  }

  // ============================================================
  // SELECT TO DATE
  // ============================================================

  Future<void> _selectToDate() async {
    if (isBS) {
      final selected =
          await showMaterialDatePicker(
        context: context,

        initialDate:
            toBSDate ??
                NepaliDateTime.now(),

        firstDate:
            NepaliDateTime(
          1970,
          1,
          1,
        ),

        lastDate:
            NepaliDateTime(
          2250,
          12,
          30,
        ),
      );

      if (selected != null) {
        setState(() {
          toBSDate = selected;

          toADDate =
              selected.toDateTime();

          calculated = false;
        });
      }
    } else {
      final selected =
          await showDatePicker(
        context: context,

        initialDate:
            toADDate ??
                DateTime.now(),

        firstDate:
            DateTime(1970),

        lastDate:
            DateTime(2250),
      );

      if (selected != null) {
        setState(() {
          toADDate = selected;

          toBSDate =
              selected.toNepaliDateTime();

          calculated = false;
        });
      }
    }
  }

  // ============================================================
  // FROM DATE TEXT
  // ============================================================

  String _getFromDateText() {
    if (isBS) {
      if (fromBSDate == null) {
        return 'Select starting date';
      }

      return _formatBS(
        fromBSDate!,
      );
    }

    if (fromADDate == null) {
      return 'Select starting date';
    }

    return _formatAD(
      fromADDate!,
    );
  }

  // ============================================================
  // TO DATE TEXT
  // ============================================================

  String _getToDateText() {
    if (isBS) {
      if (toBSDate == null) {
        return 'Select ending date';
      }

      return _formatBS(
        toBSDate!,
      );
    }

    if (toADDate == null) {
      return 'Select ending date';
    }

    return _formatAD(
      toADDate!,
    );
  }

  // ============================================================
  // FORMAT BS
  // ============================================================

  String _formatBS(
    NepaliDateTime date,
  ) {
    return '${date.year}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.day.toString().padLeft(2, '0')}';
  }

  // ============================================================
  // FORMAT AD
  // ============================================================

  String _formatAD(
    DateTime date,
  ) {
    return '${date.year}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.day.toString().padLeft(2, '0')}';
  }

  // ============================================================
  // DATE FIELD
  // ============================================================

  Widget _dateField({
    required String text,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,

      borderRadius:
          BorderRadius.circular(14),

      child: Container(
        width: double.infinity,

        padding:
            const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),

        decoration:
            BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(14),

          border: Border.all(
            color:
                Colors.grey.shade300,
          ),
        ),

        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                text,

                style:
                    const TextStyle(
                  fontSize: 15,
                ),
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // GET BS DAYS IN MONTH
  // ============================================================

  int _getBSDaysInMonth(
    int year,
    int month,
  ) {
    final firstDay =
        NepaliDateTime(
      year,
      month,
      1,
    );

    return firstDay.totalDays;
  }

  // ============================================================
  // CREATE SAFE BS DATE
  // ============================================================

  NepaliDateTime _safeBSDate(
    int year,
    int month,
    int day,
  ) {
    final daysInMonth =
        _getBSDaysInMonth(
      year,
      month,
    );

    final safeDay =
        min(day, daysInMonth);

    return NepaliDateTime(
      year,
      month,
      safeDay,
    );
  }

  // ============================================================
  // CREATE SAFE AD DATE
  // ============================================================

  DateTime _safeADDate(
    int year,
    int month,
    int day,
  ) {
    final lastDay =
        DateTime(
      year,
      month + 1,
      0,
    ).day;

    final safeDay =
        min(day, lastDay);

    return DateTime(
      year,
      month,
      safeDay,
    );
  }

  // ============================================================
  // CALCULATE BS PERIOD
  // ============================================================

  List<int> _calculateBSPeriod(
    NepaliDateTime start,
    NepaliDateTime end,
  ) {
    // ----------------------------------------------------------
    // YEARS
    // ----------------------------------------------------------

    int years =
        end.year - start.year;

    if (years < 0) {
      return [0, 0, 0];
    }

    NepaliDateTime anniversary =
        _safeBSDate(
      start.year + years,
      start.month,
      start.day,
    );

    if (anniversary.isAfter(end)) {
      years--;

      anniversary =
          _safeBSDate(
        start.year + years,
        start.month,
        start.day,
      );
    }

    // ----------------------------------------------------------
    // MONTHS
    // ----------------------------------------------------------

    int months = 0;

    NepaliDateTime current =
        anniversary;

    while (months < 12) {
      int nextMonth =
          current.month + 1;

      int nextYear =
          current.year;

      if (nextMonth > 12) {
        nextMonth = 1;
        nextYear++;
      }

      final next =
          _safeBSDate(
        nextYear,
        nextMonth,
        start.day,
      );

      if (next.isAfter(end)) {
        break;
      }

      current = next;

      months++;
    }

    // ----------------------------------------------------------
    // DAYS
    // ----------------------------------------------------------

    final days =
        end
            .difference(current)
            .inDays;

    return [
      years,
      months,
      days,
    ];
  }

  // ============================================================
  // CALCULATE AD PERIOD
  // ============================================================

  List<int> _calculateADPeriod(
    DateTime start,
    DateTime end,
  ) {
    // ----------------------------------------------------------
    // YEARS
    // ----------------------------------------------------------

    int years =
        end.year - start.year;

    if (years < 0) {
      return [0, 0, 0];
    }

    DateTime anniversary =
        _safeADDate(
      start.year + years,
      start.month,
      start.day,
    );

    if (anniversary.isAfter(end)) {
      years--;

      anniversary =
          _safeADDate(
        start.year + years,
        start.month,
        start.day,
      );
    }

    // ----------------------------------------------------------
    // MONTHS
    // ----------------------------------------------------------

    int months = 0;

    DateTime current =
        anniversary;

    while (months < 12) {
      int nextMonth =
          current.month + 1;

      int nextYear =
          current.year;

      if (nextMonth > 12) {
        nextMonth = 1;
        nextYear++;
      }

      final next =
          _safeADDate(
        nextYear,
        nextMonth,
        start.day,
      );

      if (next.isAfter(end)) {
        break;
      }

      current = next;

      months++;
    }

    // ----------------------------------------------------------
    // DAYS
    // ----------------------------------------------------------

    final days =
        end
            .difference(current)
            .inDays;

    return [
      years,
      months,
      days,
    ];
  }

  // ============================================================
  // CALCULATE INTEREST
  // ============================================================

  void _calculateInterest() {
    // ==========================================================
    // 1. PRINCIPAL
    // ==========================================================

    final principal =
        double.tryParse(
      principalController.text.trim(),
    );

    if (principal == null ||
        principal <= 0) {
      _showError(
        'Please enter a valid principal amount.',
      );

      return;
    }

    // ==========================================================
    // 2. MONTHLY RATE
    // ==========================================================

    final monthlyRate =
        double.tryParse(
      rateController.text.trim(),
    );

    if (monthlyRate == null ||
        monthlyRate <= 0) {
      _showError(
        'Please enter a valid monthly interest rate.',
      );

      return;
    }

    // ==========================================================
    // 3. CHECK FROM DATE
    // ==========================================================

    if (isBS &&
        fromBSDate == null) {
      _showError(
        'Please select the From Date.',
      );

      return;
    }

    if (!isBS &&
        fromADDate == null) {
      _showError(
        'Please select the From Date.',
      );

      return;
    }

    // ==========================================================
    // 4. CHECK TO DATE
    // ==========================================================

    if (isBS &&
        toBSDate == null) {
      _showError(
        'Please select the To Date.',
      );

      return;
    }

    if (!isBS &&
        toADDate == null) {
      _showError(
        'Please select the To Date.',
      );

      return;
    }

    // ==========================================================
    // 5. CALCULATE PERIOD
    // ==========================================================

    int years;
    int months;
    int days;

    DateTime startAD;
    DateTime endAD;

    if (isBS) {
      // --------------------------------------------------------
      // BS PERIOD
      // --------------------------------------------------------

      final period =
          _calculateBSPeriod(
        fromBSDate!,
        toBSDate!,
      );

      years = period[0];
      months = period[1];
      days = period[2];

      startAD =
          fromBSDate!.toDateTime();

      endAD =
          toBSDate!.toDateTime();
    } else {
      // --------------------------------------------------------
      // AD PERIOD
      // --------------------------------------------------------

      final period =
          _calculateADPeriod(
        fromADDate!,
        toADDate!,
      );

      years = period[0];
      months = period[1];
      days = period[2];

      startAD = fromADDate!;
      endAD = toADDate!;
    }

    // ==========================================================
    // 6. DATE VALIDATION
    // ==========================================================

    if (endAD.isBefore(startAD)) {
      _showError(
        'To Date cannot be before From Date.',
      );

      return;
    }

    // ==========================================================
    // 7. MONTHLY RATE DECIMAL
    // ==========================================================

    final monthlyRateDecimal =
        monthlyRate / 100;

    // ==========================================================
    // 8. START WITH PRINCIPAL
    // ==========================================================

    double amount = principal;

    // ==========================================================
    // 9. FULL YEARS
    //
    // Example:
    //
    // Monthly rate = 2.5%
    //
    // Annual equivalent:
    //
    // 2.5 × 12 = 30%
    //
    // For 8 years:
    //
    // P × (1 + 30/100)^8
    // ==========================================================

    if (years > 0) {
      final annualRate =
          monthlyRateDecimal * 12;

      amount *= pow(
        1 + annualRate,
        years,
      );
    }

    // ==========================================================
    // 10. REMAINING MONTHS
    //
    // Example:
    //
    // 2.5% monthly
    //
    // For 3 months:
    //
    // Amount × (1.025)^3
    // ==========================================================

    if (months > 0) {
      amount *= pow(
        1 + monthlyRateDecimal,
        months,
      );
    }

    // ==========================================================
    // 11. REMAINING DAYS
    //
    // One financial month = 30 days
    //
    // Example:
    //
    // 2.5% monthly
    // 2 days
    //
    // 2.5% × 2/30
    // ==========================================================

    if (days > 0) {
      final dailyRate =
          monthlyRateDecimal *
              days /
              30;

      amount *=
          1 + dailyRate;
    }

    // ==========================================================
    // 12. INTEREST
    // ==========================================================

    final interest =
        amount - principal;

    // ==========================================================
    // 13. PERIOD TEXT
    // ==========================================================

    final List<String>
        periodParts = [];

    if (years > 0) {
      periodParts.add(
        '$years '
        '${years == 1 ? 'Year' : 'Years'}',
      );
    }

    if (months > 0) {
      periodParts.add(
        '$months '
        '${months == 1 ? 'Month' : 'Months'}',
      );
    }

    if (days > 0) {
      periodParts.add(
        '$days '
        '${days == 1 ? 'Day' : 'Days'}',
      );
    }

    if (periodParts.isEmpty) {
      periodParts.add(
        '0 Days',
      );
    }

    final period =
        periodParts.join(' ');

    // ==========================================================
    // 14. UPDATE RESULT
    // ==========================================================

    setState(() {
      totalAmount = amount;

      interestEarned =
          interest;

      timePeriod =
          period;

      calculated = true;
    });
  }

  // ============================================================
  // SAVE CALCULATION
  // ============================================================

  Future<void> _saveCalculation() async {
    if (!calculated) {
      _showError(
        'Please calculate the interest first.',
      );

      return;
    }

    final principal =
        double.tryParse(
      principalController.text.trim(),
    );

    if (principal == null) {
      _showError(
        'Invalid principal amount.',
      );

      return;
    }

    final calculation =
        CalculationModel(
      fromDate: isBS
          ? '${_formatBS(fromBSDate!)} BS'
          : '${_formatAD(fromADDate!)} AD',

      toDate: isBS
          ? '${_formatBS(toBSDate!)} BS'
          : '${_formatAD(toADDate!)} AD',

      timePeriod:
          timePeriod,

      interestRate:
          rateController.text.trim(),

      principal:
          principal,

      interestEarned:
          interestEarned,

      totalAmount:
          totalAmount,

      englishWords:
          NumberToWordsService
              .toEnglish(
        totalAmount,
      ),

      nepaliWords:
          NumberToWordsService
              .toNepali(
        totalAmount,
      ),

      dateType:
          isBS ? 'BS' : 'AD',
    );

    await StorageService
        .saveCalculation(
      calculation,
    );

    if (!mounted) return;

    _showMessage(
      'Calculation saved successfully.',
    );
  }

  // ============================================================
  // SHARE CALCULATION
  // ============================================================

  Future<void> _shareCalculation() async {
    if (!calculated) {
      _showError(
        'Please calculate the interest first.',
      );

      return;
    }

    final principal =
        double.tryParse(
      principalController.text.trim(),
    );

    if (principal == null) {
      return;
    }

    final fromDate = isBS
        ? '${_formatBS(fromBSDate!)} BS'
        : '${_formatAD(fromADDate!)} AD';

    final toDate = isBS
        ? '${_formatBS(toBSDate!)} BS'
        : '${_formatAD(toADDate!)} AD';

    final english =
        NumberToWordsService
            .toEnglish(
      totalAmount,
    );

    final nepali =
        NumberToWordsService
            .toNepali(
      totalAmount,
    );

    final text = '''
COMPOUND INTEREST CALCULATOR

From Date:
$fromDate

To Date:
$toDate

Time Period:
$timePeriod

Interest Rate:
${rateController.text}% / month

Annual Equivalent:
${(double.parse(rateController.text) * 12).toStringAsFixed(2)}%

Principal:
${_formatCurrency(principal)}

Interest Earned:
${_formatCurrency(interestEarned)}

TOTAL AMOUNT:
${_formatCurrency(totalAmount)}

Amount in Words:

English:
$english

नेपाली:
$nepali
''';

    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject:
            'Compound Interest Calculation',
      ),
    );
  }

  // ============================================================
  // CURRENCY FORMAT
  // ============================================================

  String _formatCurrency(
    double amount,
  ) {
    return 'रु ${amount.toStringAsFixed(2)}';
  }

  // ============================================================
  // RESULT CARD
  // ============================================================

  Widget _buildResultCard() {
    final principal =
        double.parse(
      principalController.text,
    );

    final annualRate =
        double.parse(
              rateController.text,
            ) *
            12;

    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(20),

      decoration:
          BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(24),

        boxShadow: [
          BoxShadow(
            color:
                const Color(0xFF6366F1).withValues(
              alpha: 0.15,
            ),

            blurRadius: 24,
            spreadRadius: 2,

            offset:
                const Offset(0, 8),
          ),
        ],
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            const Color(0xFFF8FAFC),
          ],
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          // ====================================================
          // RESULT TITLE
          // ====================================================

          const Center(
            child: Text(
              'CALCULATION RESULT',

              style: TextStyle(
                fontSize: 14,
                fontWeight:
                    FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ====================================================
          // FROM DATE
          // ====================================================

          _resultRow(
            'From Date',

            isBS
                ? '${_formatBS(fromBSDate!)} BS'
                : '${_formatAD(fromADDate!)} AD',
          ),

          const SizedBox(height: 12),

          // ====================================================
          // TO DATE
          // ====================================================

          _resultRow(
            'To Date',

            isBS
                ? '${_formatBS(toBSDate!)} BS'
                : '${_formatAD(toADDate!)} AD',
          ),

          const SizedBox(height: 12),

          // ====================================================
          // TIME PERIOD
          // ====================================================

          _resultRow(
            'Time Period',
            timePeriod,
          ),

          const SizedBox(height: 12),

          // ====================================================
          // MONTHLY RATE
          // ====================================================

          _resultRow(
            'Interest Rate',
            '${rateController.text}% / month',
          ),

          const SizedBox(height: 12),

          // ====================================================
          // ANNUAL RATE
          // ====================================================

          _resultRow(
            'Annual Equivalent',
            '${annualRate.toStringAsFixed(2)}%',
          ),

          const SizedBox(height: 20),

          const Divider(),

          const SizedBox(height: 20),

          // ====================================================
          // PRINCIPAL
          // ====================================================

          _resultRow(
            'Principal',
            _formatCurrency(
              principal,
            ),
          ),

          const SizedBox(height: 12),

          // ====================================================
          // INTEREST
          // ====================================================

          _resultRow(
            'Interest Earned',
            _formatCurrency(
              interestEarned,
            ),
          ),

          const SizedBox(height: 20),

          const Divider(),

          const SizedBox(height: 20),

          // ====================================================
          // TOTAL AMOUNT
          // ====================================================

          const Center(
            child: Text(
              'TOTAL AMOUNT',

              style: TextStyle(
                fontSize: 13,
                fontWeight:
                    FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
          ),

          const SizedBox(height: 8),

          Center(
            child: Text(
              _formatCurrency(
                totalAmount,
              ),

              style: const TextStyle(
                fontSize: 30,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Divider(),

          const SizedBox(height: 20),

          // ====================================================
          // WORDS
          // ====================================================

          const Text(
            'Amount in Words',

            style: TextStyle(
              fontSize: 15,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 14),

          // ====================================================
          // ENGLISH
          // ====================================================

          const Text(
            'English',

            style: TextStyle(
              fontSize: 13,
              fontWeight:
                  FontWeight.w600,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            NumberToWordsService
                .toEnglish(
              totalAmount,
            ),

            style: TextStyle(
              fontSize: 14,
              color:
                  Colors.grey.shade700,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 14),

          // ====================================================
          // NEPALI
          // ====================================================

          const Text(
            'नेपाली',

            style: TextStyle(
              fontSize: 13,
              fontWeight:
                  FontWeight.w600,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            NumberToWordsService
                .toNepali(
              totalAmount,
            ),

            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 24),

          // ====================================================
          // SAVE + SHARE
          // ====================================================

          Row(
            children: [
              // ------------------------------------------------
              // SAVE
              // ------------------------------------------------

              Expanded(
                child:
                    OutlinedButton.icon(
                  onPressed:
                      _saveCalculation,

                  icon: const Icon(
                    Icons.bookmark_border,
                  ),

                  label:
                      const Text(
                    'Save',
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // ------------------------------------------------
              // SHARE
              // ------------------------------------------------

              Expanded(
                child:
                    FilledButton.icon(
                  onPressed:
                      _shareCalculation,

                  icon: const Icon(
                    Icons.share,
                  ),

                  label:
                      const Text(
                    'Share',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fade(duration: 500.ms).slideY(begin: 0.1, end: 0);
  }

  // ============================================================
  // RESULT ROW
  // ============================================================

  Widget _resultRow(
    String title,
    String value,
  ) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Expanded(
          child: Text(
            title,

            style: TextStyle(
              fontSize: 14,
              color:
                  Colors.grey.shade600,
            ),
          ),
        ),

        const SizedBox(width: 20),

        Flexible(
          child: Text(
            value,

            textAlign:
                TextAlign.right,

            style: const TextStyle(
              fontSize: 14,
              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // ERROR MESSAGE
  // ============================================================

  void _showError(
    String message,
  ) {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content:
            Text(message),

        behavior:
            SnackBarBehavior.floating,
      ),
    );
  }

  // ============================================================
  // SUCCESS MESSAGE
  // ============================================================

  void _showMessage(
    String message,
  ) {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content:
            Text(message),

        behavior:
            SnackBarBehavior.floating,
      ),
    );
  }
}