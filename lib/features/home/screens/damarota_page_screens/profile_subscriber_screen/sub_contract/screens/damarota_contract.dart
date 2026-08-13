import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/sub_contract/screens/sub_contract_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// كارت الباقة اللى كان HTML واتحوّل لـ Flutter
class DamarotaPackageCard extends StatelessWidget {
  final bool isContract;
  final String fullName;
  const DamarotaPackageCard(
      {super.key, this.isContract = false, this.fullName = ''});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        decoration: const BoxDecoration(
          color: DamarotaColors.whiteBackground,
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
          decoration: BoxDecoration(
            color: DamarotaColors.lightGray,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: DamarotaColors.dtDarker),
            boxShadow: const [
              BoxShadow(
                color: Color.fromARGB(51, 181, 149, 124),
                blurRadius: 25,
                offset: Offset(0, 0),
              ),
              BoxShadow(
                color: Color.fromARGB(51, 0, 0, 0),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(),
              const SizedBox(height: 8),
              _buildPackageSection(),
              const SizedBox(height: 16),
              _buildAdsSection(),
              const SizedBox(height: 4),
              _buildPostsSection(),
              const SizedBox(height: 8),
              _buildFooter(),
              const SizedBox(height: 8),
              _buildSignatureSection(isContract, fullName),
            ],
          ),
        ),
      ),
    );
  }

  // 1. Header (Logo + Title + Tagline)
  static Widget _buildHeader() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'DAMAROTA',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28.sp,
            fontWeight: FontWeight.w900,
            letterSpacing: 4,
            color: DamarotaColors.matteBlack,
            shadows: const [
              Shadow(
                blurRadius: 5,
                color: DamarotaColors.dtAccent,
                offset: Offset(0, 0),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        // Tech divider (gradient line)
        Container(
          height: 1,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                DamarotaColors.dtAccent,
                Colors.transparent,
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Integrated Social Platform For Motor Business',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w900,
            color: DamarotaColors.matteBlack,
            shadows: const [
              Shadow(
                blurRadius: 5,
                color: DamarotaColors.dtAccent,
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Your Single Destination To Real Motor World,From Trade To Investment',
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
          style: TextStyle(
            fontSize: 10.sp,
            fontWeight: FontWeight.bold,
            color: DamarotaColors.matteBlack,
            height: 1.2,
          ),
        ),
      ],
    );
  }

  // 2. Package section (title + price + core highlights + banner + small line)
  static Widget _buildPackageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Package title box
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: DamarotaColors.matteBlack,
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Color.fromARGB(127, 181, 149, 124),
                blurRadius: 15,
                offset: Offset(0, 0),
              ),
            ],
          ),
          child: Center(
            child: Text(
              'Integrated Business Solutions Package - Unlimited',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: DamarotaColors.whiteBackground,
                fontSize: 12.sp,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Price + 3 main features
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Price
            Expanded(
              flex: 35,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    '1',
                    style: TextStyle(
                      fontSize: 48.sp,
                      fontWeight: FontWeight.w900,
                      color: DamarotaColors.matteBlack,
                      shadows: const [
                        Shadow(
                          blurRadius: 5,
                          color: DamarotaColors.dtAccent,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'AED',
                    style: TextStyle(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.w700,
                      color: DamarotaColors.matteBlack,
                      shadows: const [
                        Shadow(
                          blurRadius: 5,
                          color: DamarotaColors.dtAccent,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // 3 stacked features
            const Expanded(
              flex: 65,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FeatureItem(
                    icon: Icons.work_outline,
                    text: 'Ideal for Showrooms,Auctions&Companies',
                    fontSize: 10,
                    bold: true,
                    tight: true,
                  ),
                  FeatureItem(
                    icon: Icons.article_outlined,
                    text: 'Publish Your Ads with Unlimited Validity',
                    fontSize: 10,
                    bold: true,
                    tight: true,
                  ),
                  FeatureItem(
                    icon: Icons.tune,
                    text: 'Advanced,Easy&Premium Marketing Tools',
                    fontSize: 10,
                    bold: true,
                    tight: true,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Boost banner
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
          decoration: BoxDecoration(
            color: DamarotaColors.matteBlack,
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Color.fromARGB(51, 255, 255, 255),
                blurRadius: 15,
              ),
            ],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.rocket_launch_outlined,
                size: 20,
                color: DamarotaColors.whiteBackground,
              ),
              SizedBox(width: 8),
              Text(
                'Boost Your Car Business Now',
                style: TextStyle(
                  color: DamarotaColors.whiteBackground,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),

        // Compact feature line
        Container(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
          decoration: BoxDecoration(
            color: Color.fromARGB(51, 181, 149, 124),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CompactLineItem('0% Sales Commission'),
              CompactLineDivider(),
              CompactLineItem('1 AED Daily for 1 Yr'),
              CompactLineDivider(),
              CompactLineItem('Refund for inactivity'),
            ],
          ),
        ),
      ],
    );
  }

  // 3. Ads Features Section
  static Widget _buildAdsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: const BoxDecoration(
            color: DamarotaColors.dtAccent,
            borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: const Row(
            children: [
              Icon(Icons.campaign_outlined,
                  size: 20, color: DamarotaColors.matteBlack),
              SizedBox(width: 8),
              Text(
                'Ads Features and Services',
                style: TextStyle(
                  color: DamarotaColors.matteBlack,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),

        // Content
        Container(
          decoration: BoxDecoration(
            color: DamarotaColors.contentGray,
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(8)),
            border: Border.all(
              color: DamarotaColors.dtAccent.withOpacity(0.3),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          child: Column(
            children: const [
              // Core features
              SectionTitle('Core Features:'),
              SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  FeatureChip(
                    icon: Icons.check_circle_outline,
                    text: 'Unlimited Ad Posting',
                  ),
                  FeatureChip(
                    icon: Icons.check_circle_outline,
                    text: 'Unlimited Ad Photos',
                  ),
                  FeatureChip(
                    icon: Icons.check_circle_outline,
                    text: 'Unlimited Ad Validity',
                  ),
                ],
              ),
              SizedBox(height: 10),

              // Interactive & Promotional Services (2 columns, 12 items)
              SectionTitle('Interactive & Promotional Services:'),
              SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: FeatureColumn(
                      items: [
                        'Unlimited Ad Editing',
                        'Unlimited Ad Refresh',
                        'Unlimited Featured Ads',
                        'Ad Liking',
                        'Ad Sharing',
                        'Ad Boost Service',
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: FeatureColumn(
                      items: [
                        'Save Ads',
                        'Ad Views',
                        'WhatsApp Communication',
                        'Phone Communication',
                        'Tweet Service for Ads',
                        '"Beep" Service (Tag a Friend)',
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 4. Posts Features Section
  static Widget _buildPostsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: const BoxDecoration(
            color: DamarotaColors.dtAccent,
            borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: Row(
            children: [
              Icon(Icons.rss_feed_outlined,
                  size: 20, color: DamarotaColors.matteBlack),
              SizedBox(width: 8.w),
              Text(
                'Post Features and Services',
                style: TextStyle(
                  color: DamarotaColors.matteBlack,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),

        // Content
        Container(
          decoration: BoxDecoration(
            color: DamarotaColors.contentGray,
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(8)),
            border: Border.all(
              color: DamarotaColors.dtAccent.withOpacity(0.3),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          child: Column(
            children: const [
              SectionTitle('Core Features:'),
              SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  FeatureChip(
                    icon: Icons.bolt_outlined,
                    text: 'Unlimited Trend Posts',
                  ),
                  FeatureChip(
                    icon: Icons.battery_charging_full_outlined,
                    text: 'Unlimited Flash Posts',
                  ),
                  FeatureChip(
                    icon: Icons.speed_outlined,
                    text: 'Unlimited Turbo Posts',
                  ),
                ],
              ),
              SizedBox(height: 10),
              SectionTitle('Interactive & Promotional Services:'),
              SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: FeatureColumn(
                      items: [
                        'Unlimited Post Editing',
                        'Unlimited Post Refresh',
                        'Unlimited Post Reposting',
                        'Unlimited Post Promotion',
                        'Post Boost Service',
                        'Post Liking',
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: FeatureColumn(
                      items: [
                        'Post Sharing',
                        'Post Views',
                        'WhatsApp Communication',
                        'Phone Communication',
                        'Post Listing Page',
                        '"Beep" Service (Tag a Friend)',
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 5. Membership + slogan
  static Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: DamarotaColors.dtAccent.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DamarotaColors.dtDarker, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color.fromARGB(76, 181, 149, 124),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        children: const [
          Text(
            '\'Co-Founder Partner\' Membership',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: DamarotaColors.dtAyod,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              shadows: [
                Shadow(
                  blurRadius: 5,
                  color: DamarotaColors.dtAccent,
                ),
              ],
            ),
          ),
          SizedBox(height: 6),
          Text(
            'All Roads Lead to Damarota',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: DamarotaColors.dtAccent,
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // 6. Signature section
  static Widget _buildSignatureSection(bool isContract, String fullName) {
    return Column(
      children: [
        SizedBox(height: 4),
        Row(
          children: [
            Expanded(
                child: SignatureBox(
                    label: 'First Party',
                    isContract: isContract,
                    fullName: fullName)),
            SizedBox(width: 12),
            Expanded(
                child: SignatureBox(
                    label: 'Second Party',
                    isContract: isContract,
                    fullName: fullName)),
          ],
        ),
      ],
    );
  }
}
