import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:vacationy/models/models.dart';
import 'package:vacationy/utils/constants.dart';
import 'package:vacationy/providers/auth_provider.dart';
import 'package:vacationy/providers/locale_provider.dart';
import 'package:vacationy/services/vacation_service.dart';
import 'package:vacationy/utils/date_utils.dart' as app_date_utils;
import 'package:vacationy/l10n/app_localizations.dart';
import 'package:vacationy/utils/localization_utils.dart';

class CalendarScreen extends StatefulWidget {
  final bool isTeamView;

  const CalendarScreen({
    super.key,
    this.isTeamView = false,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final VacationService _vacationService = VacationService();
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Jalali _focusedJalali = Jalali.now();
  
  // Cache for events
  Map<DateTime, List<VacationRequest>> _events = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  List<VacationRequest> _getEventsForDay(DateTime day) {
    // Normalize date to remove time
    final normalizedDay = DateTime(day.year, day.month, day.day);
    return _events[normalizedDay] ?? [];
  }

  void _processEvents(List<VacationRequest> requests) {
    _events = {};
    for (var request in requests) {
      // Only show approved requests in team view
      if (widget.isTeamView && request.status != VacationStatus.approved) {
        continue;
      }
      
      // For personal view, show all
      
      // Iterate through each day of the request
      var currentDate = request.startDate;
      final endDate = request.endDate;
      
      while (!currentDate.isAfter(endDate)) {
        final normalizedDate = DateTime(
          currentDate.year, 
          currentDate.month, 
          currentDate.day
        );
        
        if (_events[normalizedDate] == null) {
          _events[normalizedDate] = [];
        }
        _events[normalizedDate]!.add(request);
        
        currentDate = currentDate.add(const Duration(days: 1));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final isPersian = localeProvider.locale.languageCode == 'fa';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isTeamView ? l10n.teamCalendar : l10n.upcomingVacations),
      ),
      body: StreamBuilder<List<VacationRequest>>(
        stream: widget.isTeamView 
            ? _vacationService.getAllRequests(authProvider.userModel!.orgId)
            : _vacationService.getUserRequests(authProvider.firebaseUser!.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final requests = snapshot.data ?? [];
          _processEvents(requests);

          return Column(
            children: [
              if (isPersian)
                _buildPersianCalendar(context)
              else
                _buildGregorianCalendar(context),
              
              const SizedBox(height: 8),
              _buildEventList(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGregorianCalendar(BuildContext context) {
    return TableCalendar<VacationRequest>(
      firstDay: DateTime.utc(2020, 1, 1),
      lastDay: DateTime.utc(2030, 12, 31),
      focusedDay: _focusedDay,
      calendarFormat: _calendarFormat,
      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
      eventLoader: _getEventsForDay,
      startingDayOfWeek: StartingDayOfWeek.monday,
      calendarStyle: const CalendarStyle(
        outsideDaysVisible: false,
      ),
      onDaySelected: (selectedDay, focusedDay) {
        if (!isSameDay(_selectedDay, selectedDay)) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
        }
      },
      onFormatChanged: (format) {
        if (_calendarFormat != format) {
          setState(() {
            _calendarFormat = format;
          });
        }
      },
      onPageChanged: (focusedDay) {
        _focusedDay = focusedDay;
      },
      calendarBuilders: CalendarBuilders(
        markerBuilder: (context, date, events) {
          if (events.isEmpty) return null;
          
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: events.map((event) {
              return Container(
                width: 7,
                height: 7,
                margin: const EdgeInsets.symmetric(horizontal: 0.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: event.status.color,
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  // Custom Persian Calendar Implementation
  Widget _buildPersianCalendar(BuildContext context) {
    final theme = Theme.of(context);
    final monthName = _focusedJalali.formatter.mN;
    final year = _focusedJalali.year;

    return Card(
      margin: const EdgeInsets.all(8),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    setState(() {
                      // Previous month
                      final newMonth = _focusedJalali.month - 1;
                      if (newMonth < 1) {
                        _focusedJalali = _focusedJalali.withYear(_focusedJalali.year - 1).withMonth(12);
                      } else {
                        _focusedJalali = _focusedJalali.withMonth(newMonth);
                      }
                    });
                  },
                ),
                Text(
                  '$monthName $year',
                  style: theme.textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    setState(() {
                      // Next month
                      final newMonth = _focusedJalali.month + 1;
                      if (newMonth > 12) {
                        _focusedJalali = _focusedJalali.withYear(_focusedJalali.year + 1).withMonth(1);
                      } else {
                        _focusedJalali = _focusedJalali.withMonth(newMonth);
                      }
                    });
                  },
                ),
              ],
            ),
          ),
          
          // Days Grid
          _buildPersianMonthGrid(context),
        ],
      ),
    );
  }

  Widget _buildPersianMonthGrid(BuildContext context) {
    // Calculate days in month
    final daysInMonth = _focusedJalali.monthLength;
    final firstDayOfMonth = _focusedJalali.withDay(1);
    // Shamsi Date: 1 = Saturday, 7 = Friday
    // We want to start from Saturday (standard in Iran)
    // weekDay returns 1 for Saturday, so offset is 0
    final startOffset = firstDayOfMonth.weekDay - 1; 

    final weekDays = ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'];

    return Column(
      children: [
        // Weekday headers
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: weekDays.map((d) => Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(d, style: const TextStyle(fontWeight: FontWeight.bold)),
          )).toList(),
        ),
        
        // Days
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: daysInMonth + startOffset,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
          ),
          itemBuilder: (context, index) {
            if (index < startOffset) return const SizedBox();
            
            final day = index - startOffset + 1;
            final jalaliDate = _focusedJalali.withDay(day);
            final gregorianDate = jalaliDate.toDateTime();
            
            final events = _getEventsForDay(gregorianDate);
            final isSelected = _selectedDay != null && 
                isSameDay(_selectedDay, gregorianDate);
            final isToday = isSameDay(DateTime.now(), gregorianDate);

            return InkWell(
              onTap: () {
                setState(() {
                  _selectedDay = gregorianDate;
                  _focusedDay = gregorianDate;
                });
              },
              child: Container(
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: isSelected ? Theme.of(context).primaryColor : null,
                  border: isToday ? Border.all(color: Theme.of(context).primaryColor) : null,
                  shape: BoxShape.circle,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$day',
                      style: TextStyle(
                        color: isSelected ? Colors.white : null,
                      ),
                    ),
                    if (events.isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: events.take(3).map((e) => Container(
                          width: 4,
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color: e.status.color,
                            shape: BoxShape.circle,
                          ),
                        )).toList(),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEventList(BuildContext context) {
    final events = _getEventsForDay(_selectedDay ?? _focusedDay);
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context);

    if (events.isEmpty) {
      return Expanded(
        child: Center(
          child: Text(
            l10n.noVacationsOnDay,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey,
            ),
          ),
        ),
      );
    }

    return Expanded(
      child: ListView.builder(
        itemCount: events.length,
        itemBuilder: (context, index) {
          final request = events[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: ListTile(
              leading: Icon(request.type.icon, color: request.status.color),
              title: Text(LocalizationUtils.getVacationTypeName(l10n, request.type)),
              subtitle: Text(
                '${app_date_utils.DateUtils.formatDate(request.startDate, localeProvider.locale.languageCode)} - ${app_date_utils.DateUtils.formatDate(request.endDate, localeProvider.locale.languageCode)}',
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: request.status.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  LocalizationUtils.getVacationStatusName(l10n, request.status),
                  style: TextStyle(
                    color: request.status.color,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
