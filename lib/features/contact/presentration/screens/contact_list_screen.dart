import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:open_mail/open_mail.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/widgets/custom_dialog.dart';
import '../../../auth/presentration/bloc/auth_bloc.dart';
import '../../../notification/data/models/notification_model.dart';
import '../../../notification/presentation/pages/notification_list_screen.dart';
import '../../domain/entities/contacts.dart';
import '../bloc/contact_bloc.dart';
import '../bloc/contact_state.dart';

class ContactListScreen extends StatefulWidget {
  const ContactListScreen({super.key});

  @override
  State<ContactListScreen> createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<Contacts> _contacts = [
    Contacts(
      name: "Md. Zillur Rahman",
      designation: "Senior Director",
      phone: "01847-099513",
      email: "mzrahman@shakti.org.bd",
      branchCode: "Head Office",
      photoUrl: "https://randomuser.me/api/portraits/men/75.jpg",
    ),
    Contacts(
      name: "Md. Shirajur Rahman Akash",
      designation: "Director",
      phone: "018470-99603",
      email: "msrahman@shakti.org.bd",
      branchCode: "Head Office",
      photoUrl: "https://randomuser.me/api/portraits/men/32.jpg",
    ),
    Contacts(
      name: "Mohammad Zayed Zulfiquar",
      designation: "Deputy Director",
      phone: "01847-099636",
      email: "mzzulfiquar@shakti.org.bd",
      branchCode: "Head Office",
      photoUrl: "https://randomuser.me/api/portraits/men/40.jpg",
    ),
    Contacts(
      name: "Amir Hamza Mohammad Kayes",
      designation: "Solution Architect",
      phone: "01847-099602",
      email: "ahmkayes@shakti.org.bd",
      branchCode: "Head Office",
      photoUrl: "https://randomuser.me/api/portraits/men/40.jpg",
    ),
    Contacts(
      name: "Shariful islam Shajjad",
      designation: "Manager Grade-1",
      phone: "01847-372015",
      email: "SIshajjad@shakti.org.bd",
      branchCode: "Head Office",
      photoUrl: "https://randomuser.me/api/portraits/men/40.jpg",
    ),
  ];
  List<Contacts> _filteredContacts = [];
  int? _expandedIndex;

  @override
  void initState() {
    super.initState();
    _filteredContacts = _contacts;

    _searchController.addListener(() {
      final query = _searchController.text.toLowerCase();
      setState(() {
        _filteredContacts = _contacts.where((contact) {
          return contact.name!.toLowerCase().contains(query) ||
              contact.designation!.toLowerCase().contains(query) ||
              contact.phone!.toLowerCase().contains(query) ||
              contact.email!.toLowerCase().contains(query) ||
              contact.branchCode!.toLowerCase().contains(query);
        }).toList();
      });
    });

    // Fetch contacts from Bloc
    //context.read<ContactBloc>().add(FetchContactEvent());

   // _searchController.addListener(_onSearchChanged);
  }

  /*void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    final state = context.read<ContactBloc>().state;
    if (state is ContactLoaded) {
      setState(() {
        _filteredContacts = state.contacts.data!
            .where((contact) =>
        contact.name.toLowerCase().contains(query) ||
            contact.designation.toLowerCase().contains(query) ||
            contact.phone.toLowerCase().contains(query) ||
            contact.email.toLowerCase().contains(query) ||
            contact.branchCode.toLowerCase().contains(query))
            .toList();
      });
    }
  }*/

  Future<void> _launchDialer(String number) async {
    final Uri uri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _launchEmail(String email, BuildContext context) async {
    final emailContent = EmailContent(
      to: [email],
      subject: '',
      body: '',
      // Optional: cc: ['cc@example.com'], bcc: ['bcc@example.com']
    );

    // Step 1: Get list of available email apps
    final apps = await OpenMail.getMailApps();

    if (apps.isEmpty) {
      if (context.mounted) {
        _showErrorDialog(context,
            'No email client found. Please install one like Outlook or Gmail.');
      }
      return;
    }

    // Step 2: Find and attempt to open Outlook specifically
    MailApp? outlookApp;
    for (final app in apps) {
      if (app.name.toLowerCase().contains('outlook')) {
        outlookApp = app;
        break;
      }
    }

    bool opened = false;
    if (outlookApp != null) {
      try {
        await OpenMail.composeNewEmailInSpecificMailApp(
          mailApp: outlookApp,
          emailContent: emailContent,
        );
        opened = true;
      } catch (e) {
        debugPrint('Failed to open Outlook: $e');
      }
    }

    if (opened) {
      return;
    }

    // Step 3: Fallback to default or picker
    try {
      final result = await OpenMail.composeNewEmailInMailApp(
        nativePickerTitle: 'Choose Email App',
        emailContent: emailContent,
      );

      if (!result.didOpen && !result.canOpen) {
        if (context.mounted) {
          _showErrorDialog(context, 'No suitable email client available.');
        }
      }
    } catch (e) {
      if (context.mounted) {
        _showErrorDialog(context, 'Failed to open email app: $e');
      }
    }
  }

  Future<void> launchEmailOutlook(String email) async {
    final outlookUri = Uri(
      scheme: 'mailto',
      path: email,
      query: Uri.encodeFull('subject=&body='),
    );

    // Try Outlook package first
    if (await canLaunchUrl(outlookUri)) {
      await launchUrl(
        outlookUri,
        mode: LaunchMode.externalApplication,
      );
    } else {
      // Fallback to default email client
      await launchEmail(email);
    }
  }
  Future<void> launchEmail(String email) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      query: Uri.encodeFull('subject=&body='),
    );

    if (!await launchUrl(
      emailUri,
      mode: LaunchMode.externalApplication,
    )) {
      throw 'Could not launch email client';
    }
  }


  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        state.maybeWhen(
          loggedOut: () {
            // Navigate to login screen after logout
            GoRouter.of(context).go('/login');
          },
          orElse: () {},
        );
      },
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, dynamic result) => _handlePop(),
        child: Scaffold(
          backgroundColor: const Color(0xFFF2F5F9),
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(108),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Shakti Contacts",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Row(
                            children: [
                              ValueListenableBuilder(
                                valueListenable: Hive.box<NotificationModel>('notifications').listenable(),
                                builder: (context, Box<NotificationModel> box, _) {
                                  final unreadCount = box.values.where((n) => !n.isRead).length;

                                  return Stack(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.notifications, color: Colors.white),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(builder: (_) => const NotificationListScreen()),
                                          );
                                        },
                                      ),
                                      if (unreadCount > 0)
                                        Positioned(
                                          right: 6,
                                          top: 6,
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(
                                                color: Colors.red, shape: BoxShape.circle),
                                            constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                                            child: Text(
                                              unreadCount > 9 ? '9+' : unreadCount.toString(),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),

                              IconButton(
                                icon: const Icon(Icons.logout, color: Colors.red),
                                onPressed: () {
                                  _logoutDialog();
                                },
                              ),
                            ],
                          ),

                        ],
                      ),

                      //const SizedBox(height: 12),
                      // 🔍 Search Bar inside app header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: TextField(
                            controller: _searchController,
                            style: const TextStyle(color: Colors.white),
                            cursorColor: Colors.white,
                            decoration: InputDecoration(
                              hintText: "Search name, phone, or branch...",
                              hintStyle: TextStyle(
                                  color: Colors.white.withOpacity(0.8)),
                              prefixIcon:
                                  const Icon(Icons.search, color: Colors.white),
                              border: InputBorder.none,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          /*
          BlocBuilder<ContactBloc, ContactState>(
        builder: (context, state) {
          if (state is ContactLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ContactError) {
            return Center(child: Text(state.message));
          } else if (state is ContactLoaded) {
            // Initialize filtered contacts if first load
            if (_searchController.text.isEmpty && _filteredContacts.isEmpty) {
              _filteredContacts = state.contacts.data ?? [];
            }

            if (_filteredContacts.isEmpty) {
              return const Center(
                child: Text(
                  "No contacts found 😕",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              );
            }

            return
          */
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _filteredContacts.isEmpty
                ? const Center(
                    key: ValueKey('empty'),
                    child: Text(
                      "No contacts found 😕",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    key: const ValueKey('list'),
                    physics: const BouncingScrollPhysics(),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    itemCount: _filteredContacts.length,
                    itemBuilder: (context, index) {
                      final contact = _filteredContacts[index];
                      final isExpanded = _expandedIndex == index;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade300,
                              offset: const Offset(0, 3),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            setState(() {
                              _expandedIndex = isExpanded ? null : index;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14.0),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Hero(
                                      tag: contact.name ?? '',
                                      child: CircleAvatar(
                                        radius: 30,
                                        backgroundImage: NetworkImage(
                                            contact.photoUrl ?? ''),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            contact.name ?? '',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w400,
                                              fontSize: 17,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            contact.designation ?? '',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey.shade700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    AnimatedRotation(
                                      duration:
                                          const Duration(milliseconds: 300),
                                      turns: isExpanded ? 0.5 : 0,
                                      child: Icon(
                                        Icons.expand_more_rounded,
                                        color: Colors.blue.shade600,
                                        size: 28,
                                      ),
                                    )
                                  ],
                                ),
                                /*AnimatedCrossFade(
                            duration: const Duration(milliseconds: 300),
                            crossFadeState: isExpanded
                                ? CrossFadeState.showFirst
                                : CrossFadeState.showSecond,
                            firstChild: Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Divider(height: 10),
                                  const SizedBox(height: 6),
                                  GestureDetector(
                                    onTap: () => _launchDialer(contact.phone),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.phone,
                                            color: Colors.blue, size: 20),
                                        const SizedBox(width: 8),
                                        Text(
                                          contact.phone,
                                          style: const TextStyle(
                                              fontSize: 14, color: Colors.blue),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  GestureDetector(
                                    onTap: () => _launchEmail(contact.email, context),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.email,
                                            color: Colors.redAccent, size: 20),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            contact.email,
                                            style: const TextStyle(
                                                fontSize: 14,
                                                color: Colors.redAccent),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(Icons.place,
                                          color: Colors.green, size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        contact.branchCode,
                                        style: const TextStyle(
                                            fontSize: 14, color: Colors.black87),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            secondChild: const SizedBox.shrink(),
                          ),*/
                                AnimatedCrossFade(
                                  duration: const Duration(milliseconds: 300),
                                  crossFadeState: isExpanded
                                      ? CrossFadeState.showFirst
                                      : CrossFadeState.showSecond,
                                  firstChild: Padding(
                                    padding: const EdgeInsets.only(top: 12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Divider(height: 10),
                                        const SizedBox(height: 6),

                                        // Phone
                                        GestureDetector(
                                          onTap: () => _launchDialer(
                                              contact.phone ?? ''),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 8),
                                            decoration: BoxDecoration(
                                              color: Colors.blue.shade50,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(Icons.phone,
                                                    color: Colors.blue,
                                                    size: 20),
                                                const SizedBox(width: 8),
                                                Text(
                                                  contact.phone ?? '',
                                                  style: const TextStyle(
                                                      fontSize: 14,
                                                      color: Colors.blue),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),

                                        // Email
                                        GestureDetector(
                                          onTap: () => launchEmailOutlook(
                                              contact.email ?? ''),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 8),
                                            decoration: BoxDecoration(
                                              color: Colors.red.shade50,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(Icons.email,
                                                    color: Colors.redAccent,
                                                    size: 20),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    contact.email ?? '',
                                                    style: const TextStyle(
                                                        fontSize: 14,
                                                        color:
                                                            Colors.redAccent),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),

                                        // Branch
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: Colors.green.shade50,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(Icons.place,
                                                  color: Colors.green,
                                                  size: 20),
                                              const SizedBox(width: 8),
                                              Text(
                                                contact.branchCode ?? '',
                                                style: const TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.black87),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  secondChild: const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }

  Future<RoutePopDisposition> _handlePop() async {
    // If Flutter navigator can pop (GoRouter)
    if (GoRouter.of(context).canPop()) {
      GoRouter.of(context).pop();
      return RoutePopDisposition.pop;
    }

    // At root route: show exit confirmation dialog
    bool exitApp = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CustomDialog(
        title: "Exit",
        description: "Do you really want to exit the app?",
        logo: Icon(
          Icons.exit_to_app,
          color: Colors.red,
          size: 60,
        ),
        // replace with your logo
        txtOnNegativeBtn: "Cancel",
        txtOnPositiveBtn: "Exit",
        onCancel: () {
          Navigator.of(context).pop(false); // return false
        },
        onOk: () {
          Navigator.of(context).pop(true); // return true
        },
      ),
    );

    // Exit or stay
    if (exitApp == true) {
      SystemNavigator.pop(); // close app
      return RoutePopDisposition.pop;
    } else {
      return RoutePopDisposition.doNotPop;
    }
  }

  void _logoutDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CustomDialog(
        title: "Logout",
        description: "Are you sure you want to logout?",
        logo: Icon(
          Icons.logout,
          color: Colors.red,
          size: 60,
        ),
        txtOnNegativeBtn: "Cancel",
        txtOnPositiveBtn: "Yes",
        onCancel: () {
          Navigator.of(context).pop(false); // close dialog
        },
        onOk: () {
          Navigator.of(context).pop(true); // close dialog
          // Dispatch logout event to AuthBloc
          context.read<AuthBloc>().add(const AuthEvent.logoutRequested());
        },
      ),
    );
  }
}
