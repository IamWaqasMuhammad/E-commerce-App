import 'package:material_ui/material_ui.dart';

class ProfileSupportFaq extends StatelessWidget {
  const ProfileSupportFaq({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExpansionTile(
          title: Text('Where can I see my orders?'),
          children: [
            ListTile(
              subtitle: Text(
                'Open Profile and tap Order History to review orders placed in the app.',
              ),
            ),
          ],
        ),
        ExpansionTile(
          title: Text('How do I pay for an order?'),
          children: [
            ListTile(
              subtitle: Text(
                'Zayra uses Cash on Delivery. Review your total at checkout and pay when your order arrives.',
              ),
            ),
          ],
        ),
        ExpansionTile(
          title: Text('How do I change my delivery address?'),
          children: [
            ListTile(
              subtitle: Text(
                'Use Edit Profile to save a default address. You can review or change the shipping address before placing an order.',
              ),
            ),
          ],
        ),
        ExpansionTile(
          title: Text('What if I forget my password?'),
          children: [
            ListTile(
              subtitle: Text(
                'Open Reset Password in Settings to request a reset link by email. For a Google account, sign in with Google.',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
