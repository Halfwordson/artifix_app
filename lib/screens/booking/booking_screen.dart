// lib/screens/booking/booking_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:artifix_app/models/booking.dart';
import 'package:artifix_app/services/booking_service.dart';
import 'package:artifix_app/components/booking_card.dart';
import 'package:artifix_app/utils/csv_export.dart';
import 'package:artifix_app/services/auth_service.dart';
import 'package:artifix_app/models/booking_status.dart';
import 'package:artifix_app/components/empty_state.dart';

enum BookingSort { newestFirst, oldestFirst, statusHandledLast, statusHandledFirst }
enum BookingFilter { all, availableOnly, handledOnly }

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  // Sort/filter
  BookingSort _sort = BookingSort.newestFirst;
  BookingFilter _filter = BookingFilter.all;

  // Export spinner
  bool _isExporting = false;

  // Sök
  bool _showSearch = false;
  final _searchCtrl = TextEditingController();
  String _query = '';
  Timer? _debounce;

  // Notifiering för “nya sedan sist”
  int _lastCount = 0;
  // Scroll + to-top FAB
  final ScrollController _listCtrl = ScrollController();
  bool _showToTop = false;
  bool _isLoadingMore = false;
  bool _noMore = false;
  final List<Booking> _buffer = [];

  @override
  void initState() {
    super.initState();
    _listCtrl.addListener(() {
      final shouldShow = _listCtrl.offset > 600;
      if (shouldShow != _showToTop && mounted) {
        setState(() => _showToTop = shouldShow);
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _listCtrl.dispose();
    super.dispose();
  }

  // 🔎 Debounced search
  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() => _query = value.trim().toLowerCase());
    });
  }

  // Actions
  Future<void> _handleMarkAsHandled(String id) async {
    try {
      await BookingService.markAsHandled(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Bokningen markerad som hanterad')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Misslyckades markera: $e')),
      );
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore) return;
    setState(() => _isLoadingMore = true);
    try {
      DateTime? cursor;
      if (_buffer.isNotEmpty) {
        // listan är sorterad desc på createdAt
        cursor = _buffer.last.createdAt;
      }
      // applicera serverfilter om UI-filtreringen kräver det
      BookingStatus? serverFilter;
      if (_filter == BookingFilter.availableOnly) serverFilter = BookingStatus.available;
      if (_filter == BookingFilter.handledOnly) serverFilter = BookingStatus.handled;

      final page = await BookingService.getBookingsPage(
        limit: 50,
        startAfter: cursor,
        statusEqual: serverFilter,
      );
      if (!mounted) return;
      setState(() {
        _buffer.addAll(page);
        if (page.isEmpty) _noMore = true;
      });
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _handleClaim(String id) async {
    try {
      final uid = AuthService.currentUser?.uid;
      final email = AuthService.currentUser?.email;
      if (uid == null) throw Exception('Ingen användare');
      await BookingService.claimBooking(id: id, userId: uid, userEmail: email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Uppdrag claimat')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Misslyckades att claima: $e')),
      );
    }
  }

  Future<void> _handleDelete(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Bekräfta borttagning'),
        content: const Text('Vill du ta bort denna bokning?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Avbryt')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Ta bort')),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await BookingService.deleteBooking(id);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('🗑️ Bokning borttagen')),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Fel vid borttagning: $e')),
        );
      }
    }
  }

  Future<void> _handleExportWithCurrentFilters() async {
    setState(() => _isExporting = true);
    try {
      // Hämta färsk data och tillämpa samma pipeline som i UI
      final all = await BookingService.getAllBookings();
      final visible = _apply(all);
      CSVExport.exportBookings(visible);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('📄 Export genomförd')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Exportfel: $e')),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _handleRefreshRole() async {
    await AuthService.refreshIdToken();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('🔄 Roll uppdaterad (token uppfräschad)')),
    );
  }

  Future<void> _handleLogout() async {
    await AuthService.logout();
    if (mounted) context.go('/login');
  }

  // Pipeline: sök + filter + sort
  List<Booking> _apply(List<Booking> input) {
    Iterable<Booking> data = input;

    // Sök
    if (_query.isNotEmpty) {
      data = data.where((b) {
        final title = (b.title ?? '').toLowerCase();
        final desc = (b.description ?? '').toLowerCase();
        final status = (b.status?.value ?? '').toLowerCase();
        return title.contains(_query) || desc.contains(_query) || status.contains(_query);
      });
    }

    // Filter
    switch (_filter) {
      case BookingFilter.availableOnly:
        data = data.where((b) => b.status == BookingStatus.available);
        break;
      case BookingFilter.handledOnly:
        data = data.where((b) => b.status == BookingStatus.handled);
        break;
      case BookingFilter.all:
        break;
    }

    final list = data.toList();

    // Sort
    int dateCompare(Booking a, Booking b) =>
        (a.date ?? DateTime(0)).compareTo(b.date ?? DateTime(0));

    int statusKey(Booking b) {
      final s = b.status;
      if (s == BookingStatus.handled) return 1;
      if (s == BookingStatus.available) return 0;
      return 2; // okända sist
    }

    switch (_sort) {
      case BookingSort.newestFirst:
        list.sort((a, b) => dateCompare(b, a)); // nyast först
        break;
      case BookingSort.oldestFirst:
        list.sort(dateCompare); // äldst först
        break;
      case BookingSort.statusHandledLast:
        list.sort((a, b) {
          final c = statusKey(a).compareTo(statusKey(b));
          if (c != 0) return c;
          return dateCompare(b, a);
        });
        break;
      case BookingSort.statusHandledFirst:
        list.sort((a, b) {
          final c = statusKey(b).compareTo(statusKey(a)); // inverterad ordning
          if (c != 0) return c;
          return dateCompare(b, a);
        });
        break;
    }

    return list;
  }

  String _sortLabel(BookingSort s) {
    switch (s) {
      case BookingSort.newestFirst:
        return 'Senaste först';
      case BookingSort.oldestFirst:
        return 'Äldsta först';
      case BookingSort.statusHandledLast:
        return 'Status (hanterade sist)';
      case BookingSort.statusHandledFirst:
        return 'Status (hanterade först)';
    }
  }

  String _filterLabel(BookingFilter f) {
    switch (f) {
      case BookingFilter.all:
        return 'Alla';
      case BookingFilter.availableOnly:
        return 'Tillgängliga';
      case BookingFilter.handledOnly:
        return 'Hanterade';
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleWidget = _showSearch
        ? TextField(
            controller: _searchCtrl,
            autofocus: true,
            onChanged: _onQueryChanged,
            decoration: const InputDecoration(
              hintText: 'Sök: titel, beskrivning eller status…',
              border: InputBorder.none,
            ),
          )
        : const Text('Bokningar (Admin)');

    return Scaffold(
      appBar: AppBar(
        title: titleWidget,
        actions: [
          // 🔍 Toggle sök
          IconButton(
            tooltip: _showSearch ? 'Stäng sök' : 'Sök',
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                _query = '';
                _searchCtrl.clear();
              });
            },
          ),
          // 🔽 Sort
          DropdownButtonHideUnderline(
            child: DropdownButton<BookingSort>(
              value: _sort,
              alignment: Alignment.centerLeft,
              onChanged: (val) {
                if (val == null) return;
                setState(() => _sort = val);
              },
              items: BookingSort.values
                  .map((s) => DropdownMenuItem(value: s, child: Text(_sortLabel(s))))
                  .toList(),
            ),
          ),
          // 📂 Filter (popup)
          PopupMenuButton<BookingFilter>(
            tooltip: 'Filter',
            icon: const Icon(Icons.filter_list),
            initialValue: _filter,
            onSelected: (val) => setState(() => _filter = val),
            itemBuilder: (_) => BookingFilter.values.map((f) {
              return PopupMenuItem(
                value: f,
                child: Row(
                  children: [
                    if (_filter == f) const Icon(Icons.check, size: 18),
                    const SizedBox(width: 6),
                    Text(_filterLabel(f)),
                  ],
                ),
              );
            }).toList(),
          ),
          // 👤 Experter (Admin)
          IconButton(
            icon: const Icon(Icons.support_agent),
            tooltip: 'Experter',
            onPressed: () => context.push('/admin/experts'),
          ),
          // 📞 Samtalsloggar (Admin)
          IconButton(
            icon: const Icon(Icons.call),
            tooltip: 'Samtalsloggar',
            onPressed: () => context.push('/admin/call-sessions'),
          ),
          // 🔐 Logout
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logga ut',
            onPressed: _handleLogout,
          ),
          // 🔄 Uppdatera roll (claims)
          IconButton(
            icon: const Icon(Icons.verified_user),
            tooltip: 'Uppdatera roll',
            onPressed: _handleRefreshRole,
          ),
          // 📤 Export
          if (_isExporting)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.download),
              tooltip: 'Exportera CSV (nuvarande vy)',
              onPressed: _handleExportWithCurrentFilters,
            ),
          // ➕ Ny bokning
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Ny bokning',
            onPressed: () => context.push('/bookings/new'),
          ),
        ],
      ),
      body: StreamBuilder<List<Booking>>(
        stream: BookingService.getBookingsStream(limit: 100), // 🔥 realtid med paginering light
        builder: (context, snapshot) {
          // Litet "nya sedan sist"-ping
          final items = snapshot.data ?? const <Booking>[];
          if (snapshot.hasData && _lastCount != 0 && items.length > _lastCount) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              final diff = items.length - _lastCount;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('🔔 $diff nya bokning(ar)')),
              );
            });
          }
          _lastCount = items.length;

          if (snapshot.connectionState == ConnectionState.waiting && items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('❌ Fel vid hämtning: ${snapshot.error}'));
          }
          if (items.isEmpty) {
            return const Center(child: Text('📭 Inga bokningar att visa.'));
          }

          // slå samman stream-data med bufferten (utan dubbletter)
          final merged = <String, Booking>{};
          for (final b in items) { merged[b.id] = b; }
          for (final b in _buffer) { merged[b.id] = b; }
          final visible = _apply(merged.values.toList());

          if (items.isNotEmpty && visible.isEmpty) {
            return const EmptyState(
              icon: Icons.inbox_outlined,
              title: 'Inget matchar',
              message: 'Ändra sökningen eller justera ditt filter.',
            );
          }

          return RefreshIndicator(
            // Streamen uppdaterar själv — låt “pull to refresh” bara blinka till
            onRefresh: () async => Future<void>.delayed(const Duration(milliseconds: 250)),
            child: ListView.builder(
              controller: _listCtrl,
              itemCount: visible.length + 2,
              itemBuilder: (context, index) {
                // Header med antal
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Row(
                      children: [
                        Text('Syns: ${visible.length} av totalt: ${items.length}',
                            style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  );
                }
                // Bokningsrader
                if (index <= visible.length) {
                  final booking = visible[index - 1];
                  return BookingCard(
                    booking: booking,
                    onClaim: booking.status == BookingStatus.available ? () => _handleClaim(booking.id) : null,
                    onHandle: booking.status != BookingStatus.handled
                        ? () => _handleMarkAsHandled(booking.id)
                        : null,
                    onDelete: () => _handleDelete(booking.id),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: _isLoadingMore
                        ? const CircularProgressIndicator(strokeWidth: 2)
                        : _noMore
                            ? const Text('— Inga fler —')
                            : OutlinedButton.icon(
                                onPressed: _loadMore,
                                icon: const Icon(Icons.expand_more),
                                label: const Text('Ladda fler'),
                              ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: _showToTop
          ? FloatingActionButton.small(
              onPressed: () {
                _listCtrl.animateTo(0,
                    duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
              },
              tooltip: 'Till toppen',
              child: const Icon(Icons.keyboard_arrow_up),
            )
          : null,
    );
  }
}
