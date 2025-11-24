// lib/main.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'models/reminder.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  Hive.registerAdapter(ReminderAdapter());
  await Hive.openBox<Reminder>('reminders');

  tz.initializeTimeZones();
  
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );
  
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  runApp(const ReminderApp());
}

class ReminderApp extends StatelessWidget {
  const ReminderApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Nhắc Việc Pro',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const ReminderHomePage(),
    );
  }
}

class ReminderHomePage extends StatefulWidget {
  const ReminderHomePage({super.key});
  @override
  State<ReminderHomePage> createState() => _ReminderHomePageState();
}

class _ReminderHomePageState extends State<ReminderHomePage> {
  final box = Hive.box<Reminder>('reminders');
  final uuid = const Uuid();

  Future<void> scheduleNotification(Reminder reminder) async {
    await flutterLocalNotificationsPlugin.zonedSchedule(
      reminder.id.hashCode,
      'Nhắc nhở: ${reminder.title}',
      'Đã đến giờ rồi! ⏰',
      tz.TZDateTime.from(reminder.dateTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'reminder_channel',
          'Nhắc việc',
          channelDescription: 'Thông báo nhắc việc hàng ngày',
          importance: Importance.max,
          priority: Priority.high,
          ticker: 'ticker',
          icon: '@mipmap/ic_launcher',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelNotification(String id) async {
    await flutterLocalNotificationsPlugin.cancel(id.hashCode);
  }

  void addReminder(String title, DateTime dateTime) async {
    final reminder = Reminder(
      id: uuid.v4(),
      title: title,
      dateTime: dateTime,
    );
    await box.add(reminder);
    await scheduleNotification(reminder);
    if (mounted) {
  Navigator.pop(context);
}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nhắc Việc Của Tôi'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, Box<Reminder> box, _) {
          final reminders = box.values.toList()
            ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

          if (reminders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off, size: 100, color: Colors.grey[400]),
                  const SizedBox(height: 20),
                  const Text('Chưa có nhắc nhở nào', style: TextStyle(fontSize: 20)),
                  const Text('Nhấn + để thêm nhắc nhở đầu tiên'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: reminders.length,
            itemBuilder: (context, index) {
              final reminder = reminders[index];
              final isPast = reminder.dateTime.isBefore(DateTime.now());
              
              return Dismissible(
                key: Key(reminder.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white, size: 30),
                ),
                onDismissed: (_) async {
                  await cancelNotification(reminder.id);
                  await reminder.delete();
                },
                child: Card(
                  color: reminder.isCompleted
                      ? Colors.grey[300]
                      : (isPast ? Colors.red[50] : null),
                  child: ListTile(
                    leading: Icon(
                      reminder.isCompleted
                          ? Icons.check_circle
                          : Icons.alarm,
                      color: reminder.isCompleted
                          ? Colors.green
                          : (isPast ? Colors.red : Colors.indigo),
                      size: 40,
                    ),
                    title: Text(
                      reminder.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        decoration: reminder.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(
                      DateFormat('dd/MM/yyyy - HH:mm').format(reminder.dateTime),
                      style: TextStyle(
                        color: isPast && !reminder.isCompleted
                            ? Colors.red
                            : null,
                      ),
                    ),
                    trailing: Checkbox(
                      value: reminder.isCompleted,
                      onChanged: (value) {
                        reminder.isCompleted = value!;
                        reminder.save();
                      },
                    ),
                    onTap: () => showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(reminder.title),
                        content: Text(
                          'Thời gian: ${DateFormat('dd/MM/yyyy HH:mm').format(reminder.dateTime)}',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => ReminderForm(onSave: addReminder),
        ),
        child: const Icon(Icons.add_alarm),
      ),
    );
  }
}

class ReminderForm extends StatefulWidget {
  final Function(String, DateTime) onSave;
  const ReminderForm({super.key, required this.onSave});

  @override
  State<ReminderForm> createState() => _ReminderFormState();
}

class _ReminderFormState extends State<ReminderForm> {
  final titleCtrl = TextEditingController();
  DateTime selectedDateTime = DateTime.now().add(const Duration(minutes: 5));

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 20, right: 20, top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: titleCtrl,
            decoration: const InputDecoration(labelText: 'Nội dung nhắc nhở'),
            autofocus: true,
          ),
          const SizedBox(height: 20),
          ListTile(
            title: Text('Thời gian: ${DateFormat('dd/MM/yyyy HH:mm').format(selectedDateTime)}'),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: selectedDateTime,
                firstDate: DateTime.now(),
                lastDate: DateTime(2030),
              );
              if (date != null) {
                final time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                );
                if (time != null) {
                  setState(() {
                    selectedDateTime = DateTime(
                      date.year, date.month, date.day,
                      time.hour, time.minute,
                    );
                  });
                }
              }
            },
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              if (titleCtrl.text.isNotEmpty) return; 
              if (!mounted) return;
              widget.onSave(titleCtrl.text, selectedDateTime);
              },
            child: const Text('Lên lịch nhắc nhở'),
          ),
        ],
      ),
    );
  }
}