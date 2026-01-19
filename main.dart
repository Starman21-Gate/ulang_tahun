import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Birthday Reminder',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
        useMaterial3: true,
        fontFamily: 'Arial',
      ),
      home: const MyHomePage(title: 'Birthday Reminder'),
    );
  }
}

class Birthday {
  final String name;
  final DateTime date;

  Birthday({required this.name, required this.date});
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final List<Birthday> _birthdays = [];
  final TextEditingController _nameController = TextEditingController();
  DateTime? _selectedDate;

  void _addBirthday() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Add new Birthday?',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 30),
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        hintText: 'Name',
                        prefixIcon: const Icon(Icons.person),
                        border: UnderlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () async {
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                        );
                        if (pickedDate != null) {
                          setState(() {
                            _selectedDate = pickedDate;
                          });
                        }
                      },
                      child: TextField(
                        enabled: false,
                        decoration: InputDecoration(
                          hintText: _selectedDate != null
                              ? '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}'
                              : 'Picked Date',
                          prefixIcon: const Icon(Icons.calendar_today),
                          border: UnderlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 50,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () {
                        if (_nameController.text.isNotEmpty &&
                            _selectedDate != null) {
                          setState(() {
                            _birthdays.add(
                              Birthday(
                                name: _nameController.text,
                                date: _selectedDate!,
                              ),
                            );
                            _nameController.clear();
                            _selectedDate = null;
                          });
                          Navigator.pop(context);
                          this.setState(() {});
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please fill all fields'),
                            ),
                          );
                        }
                      },
                      child: const Text(
                        'Add Birthday',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 50,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        side: const BorderSide(color: Colors.purple),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                EventsPage(birthdays: _birthdays),
                          ),
                        );
                      },
                      child: const Text(
                        'View Events',
                        style: TextStyle(color: Colors.purple),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        title: Text(widget.title, style: const TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: _birthdays.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/balloons.png',
                    width: 200,
                    height: 200,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.cake,
                        size: 100,
                        color: Colors.purple,
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'No birthdays added yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _birthdays.length,
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final birthday = _birthdays[index];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.person, color: Colors.purple),
                    title: Text(birthday.name),
                    subtitle: Text(
                      '${birthday.date.year}-${birthday.date.month.toString().padLeft(2, '0')}-${birthday.date.day.toString().padLeft(2, '0')}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          _birthdays.removeAt(index);
                        });
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.purple,
        onPressed: _addBirthday,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class EventsPage extends StatefulWidget {
  final List<Birthday> birthdays;

  const EventsPage({super.key, required this.birthdays});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  late DateTime _currentDate;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _currentDate = DateTime.now();
  }

  List<Birthday> _getBirthdaysForDate(DateTime date) {
    return widget.birthdays.where((birthday) {
      return birthday.date.year == date.year &&
          birthday.date.month == date.month &&
          birthday.date.day == date.day;
    }).toList();
  }

  List<Birthday> _getBirthdaysForMonth(DateTime date) {
    return widget.birthdays.where((birthday) {
      return birthday.date.year == date.year &&
          birthday.date.month == date.month;
    }).toList();
  }

  bool _hasBirthdayOnDate(DateTime date) {
    return widget.birthdays.any((birthday) {
      return birthday.date.year == date.year &&
          birthday.date.month == date.month &&
          birthday.date.day == date.day;
    });
  }

  void _previousMonth() {
    setState(() {
      _currentDate = DateTime(
        _currentDate.year,
        _currentDate.month - 1,
        _currentDate.day,
      );
    });
  }

  void _nextMonth() {
    setState(() {
      _currentDate = DateTime(
        _currentDate.year,
        _currentDate.month + 1,
        _currentDate.day,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedBirthdays = _selectedDate != null
        ? _getBirthdaysForDate(_selectedDate!)
        : [];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        title: const Text('Events', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: _previousMonth,
                    ),
                    Text(
                      '${_monthName(_currentDate.month)} ${_currentDate.year}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_forward),
                      onPressed: _nextMonth,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildCalendarGrid(),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: selectedBirthdays.isEmpty
                ? Center(
                    child: Text(
                      _selectedDate == null
                          ? 'Select a date'
                          : 'No birthdays on this date',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: selectedBirthdays.length,
                    itemBuilder: (context, index) {
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey, width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          selectedBirthdays[index].name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  Widget _buildCalendarGrid() {
    final firstDayOfMonth = DateTime(_currentDate.year, _currentDate.month, 1);
    final lastDayOfMonth = DateTime(
      _currentDate.year,
      _currentDate.month + 1,
      0,
    );
    final firstWeekday = firstDayOfMonth.weekday;

    final days = <Widget>[];

    for (int i = 1; i < firstWeekday; i++) {
      days.add(const SizedBox(width: 50, height: 60, child: Text('')));
    }

    for (int day = 1; day <= lastDayOfMonth.day; day++) {
      final date = DateTime(_currentDate.year, _currentDate.month, day);
      final hasBirthday = _hasBirthdayOnDate(date);
      final isSelected =
          _selectedDate != null &&
          _selectedDate!.year == date.year &&
          _selectedDate!.month == date.month &&
          _selectedDate!.day == date.day;

      days.add(
        GestureDetector(
          onTap: () {
            setState(() {
              _selectedDate = date;
            });
          },
          child: Container(
            width: 50,
            height: 60,
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.blue
                  : hasBirthday
                  ? Colors.blue.withOpacity(0.3)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300, width: 1),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day.toString(),
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
                if (hasBirthday)
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white : Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    final weeks = <Widget>[];
    final dayHeaders = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    weeks.add(
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: dayHeaders.map((day) {
          return SizedBox(
            width: 50,
            child: Text(
              day,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          );
        }).toList(),
      ),
    );

    weeks.add(const SizedBox(height: 8));

    for (int i = 0; i < days.length; i += 7) {
      weeks.add(
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: days.sublist(i, i + 7 < days.length ? i + 7 : days.length),
        ),
      );
      if (i + 7 < days.length) {
        weeks.add(const SizedBox(height: 4));
      }
    }

    return Column(children: weeks);
  }
}
