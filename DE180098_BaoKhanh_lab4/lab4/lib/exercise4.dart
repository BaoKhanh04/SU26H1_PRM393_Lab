import 'package:flutter/material.dart';

class Member {
  final String name;
  final String initials;
  final Color avatarColor;
  final String role;
  final String email;

  Member({
    required this.name,
    required this.initials,
    required this.avatarColor,
    required this.role,
    required this.email,
  });
}

class TeamGroup {
  final String teamName;
  final List<Member> members;

  TeamGroup({
    required this.teamName,
    required this.members,
  });
}

class Exercise4Screen extends StatelessWidget {
  const Exercise4Screen({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock data matching the screenshot
    final List<TeamGroup> teams = [
      TeamGroup(
        teamName: 'Team A',
        members: [
          Member(
            name: 'Klay Lewis',
            initials: 'KL',
            avatarColor: const Color(0xFFF48FB1), // Pink/Coral pink
            role: 'Lead Android Developer',
            email: 'klay.lewis@company.com',
          ),
          Member(
            name: 'Ehsan Woodard',
            initials: 'EW',
            avatarColor: const Color(0xFFBA68C8), // Purple
            role: 'Senior UI/UX Designer',
            email: 'ehsan.woodard@company.com',
          ),
          Member(
            name: 'River Bains',
            initials: 'RB',
            avatarColor: const Color(0xFF90A4AE), // Slate/grey
            role: 'DevOps Engineer',
            email: 'river.bains@company.com',
          ),
        ],
      ),
      TeamGroup(
        teamName: 'Team B',
        members: [
          Member(
            name: 'Toyah Downs',
            initials: 'TD',
            avatarColor: const Color(0xFFE57373), // Coral red
            role: 'Flutter Specialist',
            email: 'toyah.downs@company.com',
          ),
          Member(
            name: 'Tyla Kane',
            initials: 'TK',
            avatarColor: const Color(0xFF4DB6AC), // Teal
            role: 'QA Automation Engineer',
            email: 'tyla.kane@company.com',
          ),
        ],
      ),
      TeamGroup(
        teamName: 'Team C',
        members: [
          Member(
            name: 'Marcus Romero',
            initials: 'MR',
            avatarColor: const Color(0xFFFFB74D), // Warm orange
            role: 'Product Owner',
            email: 'marcus.romero@company.com',
          ),
          Member(
            name: 'Farrah Parkes',
            initials: 'FP',
            avatarColor: const Color(0xFF9575CD), // Deep purple
            role: 'Backend Architect',
            email: 'farrah.parkes@company.com',
          ),
        ],
      ),
    ];

    void showMemberDetails(BuildContext context, Member member, String team) {
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (context) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: member.avatarColor,
                  child: Text(
                    member.initials,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  member.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$team • ${member.role}',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Email Address'),
                  subtitle: Text(member.email),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[600],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text('Group List View Demo'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          itemCount: teams.length,
          itemBuilder: (context, groupIndex) {
            final group = teams[groupIndex];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8.0, top: 12.0, bottom: 8.0),
                  child: Text(
                    group.teamName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                ...group.members.map((member) {
                  return Card(
                    color: Colors.white,
                    elevation: 1.5,
                    shadowColor: Colors.black12,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    margin: const EdgeInsets.only(bottom: 12.0),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: member.avatarColor,
                        child: Text(
                          member.initials,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      title: Text(
                        member.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                      trailing: Icon(
                        Icons.chevron_right,
                        color: Colors.grey[400],
                      ),
                      onTap: () => showMemberDetails(context, member, group.teamName),
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}
