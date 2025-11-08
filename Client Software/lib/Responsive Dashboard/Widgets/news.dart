import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Widgets/side_drawer_menu.dart';
import 'package:flutter_ui_design/Responsive%20Dashboard/Config/responsive.dart';

class NewsPage extends StatelessWidget {
  NewsPage({super.key});

  final List<Map<String, String>> newsItems = [
    {
      "title": "Breaking News: Major Auditing Firm Faces Compliance Issues",
      "description": "NFRA look to intensify scrutiny of audit firms",
      "url":
          "https://economictimes.indiatimes.com/industry/services/consultancy-/-audit/nfra-wants-audit-panels-of-companies-to-ask-auditors-tough-questions/articleshow/117127386.cms#google_vignette/",
    },
    {
      "title": "Audit Assistant CONFERENCE",
      "description": "Efficient and effective audits for SME clients",
      "url":
          "https://economictimes.indiatimes.com/industry/services/consultancy-/-audit/mca-asks-cost-auditors-to-tap-ai-to-better-detect-inefficiency/articleshow/116862459.cms",
    },
    {
      "title": "Trends in 2025",
      "description": "Top 7 Trends in Internal Audit",
      "url":
          "https://economictimes.indiatimes.com/industry/services/consultancy-/-audit/icai-expects-to-finalise-international-networking-guidelines-for-ca-firms-this-fiscal/articleshow/116602289.cms",
    },
    {
      "title": "ICAI setups disciplinary actions",
      "description":
          "ICAI setups disciplinary actions against errant chartered accountants",
      "url":
          "https://economictimes.indiatimes.com/industry/services/consultancy-/-audit/icai-steps-up-disciplinary-actions-against-errant-chartered-accountants/articleshow/116007396.cms",
    },
    {
      "title": "ICAI can't notify",
      "description": "ICAI can't notify audit quality norms",
      "url":
          "https://economictimes.indiatimes.com/industry/services/consultancy-/-audit/icai-cant-notify-audit-quality-norms-says-sg/articleshow/116775850.cms",
    },
  ];

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const SizedBox(
        width: 100,
        child: SideDrawerMenu(
          username: 'user1',
          clientId: '1',
          selectedIndex: 3,
        ),
      ),
      appBar: !Responsive.isDesktop(context)
          ? AppBar(
              elevation: 0,
              backgroundColor: Colors.white,
              leading: IconButton(
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
                icon:
                    const Icon(Icons.menu, color: Color.fromARGB(255, 0, 0, 0)),
              ),
              title: const Text("News"),
              flexibleSpace: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue, Colors.purple],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            )
          : const PreferredSize(
              preferredSize: Size.zero,
              child: SizedBox(),
            ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color.fromARGB(255, 185, 227, 255)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (Responsive.isDesktop(context))
              const Expanded(
                flex: 1,
                child: SideDrawerMenu(
                  username: 'user1',
                  clientId: '1',
                  selectedIndex: 3,
                ),
              ),
            Expanded(
              flex: 14,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ListView.builder(
                  itemCount: newsItems.length,
                  itemBuilder: (context, index) {
                    final news = newsItems[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 12.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 8,
                      child: InkWell(
                        onTap: () {
                          if (news['url'] != null) {
                            _launchURL(news['url']!);
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.blueAccent.shade100,
                                Colors.blueAccent
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                news['title']!,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                news['description']!,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    size: 16,
                                    color: Colors.white70,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    "Jan 25, 2025",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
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
          ],
        ),
      ),
    );
  }
}
