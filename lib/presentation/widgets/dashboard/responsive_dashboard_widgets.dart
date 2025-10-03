import 'package:flutter/material.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../core/theme/app_theme.dart';

// Responsive Stats Card
class ResponsiveStatsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;
  final VoidCallback? onTap;

  const ResponsiveStatsCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.all(isMobile ? 10 : 12),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: isMobile ? 20 : 24,
                    ),
                  ),
                  if (onTap != null)
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: AppTheme.neutralGray,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: color,
                        fontSize: ResponsiveUtils.getScaledFontSize(context, 28),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: ResponsiveUtils.getScaledFontSize(context, 16),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: ResponsiveUtils.getScaledFontSize(context, 14),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Responsive Quick Action Button
class ResponsiveQuickActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const ResponsiveQuickActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    
    return Card(
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(isMobile ? 12 : 16),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: isMobile ? 24 : 32,
                ),
              ),
              SizedBox(height: isMobile ? 8 : 12),
              Text(
                label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: ResponsiveUtils.getScaledFontSize(context, 16),
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Responsive Section Header
class ResponsiveSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;

  const ResponsiveSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 24,
        vertical: 8,
      ),
      child: isMobile && action != null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTitleSection(context),
                const SizedBox(height: 8),
                action!,
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildTitleSection(context)),
                if (action != null) action!,
              ],
            ),
    );
  }

  Widget _buildTitleSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontSize: ResponsiveUtils.getScaledFontSize(context, 20),
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: ResponsiveUtils.getScaledFontSize(context, 14),
            ),
          ),
      ],
    );
  }
}

// Responsive Welcome Card
class ResponsiveWelcomeCard extends StatelessWidget {
  final String greeting;
  final String role;
  final String subtitle;
  final Color color;
  final Widget? additionalInfo;

  const ResponsiveWelcomeCard({
    super.key,
    required this.greeting,
    required this.role,
    required this.subtitle,
    required this.color,
    this.additionalInfo,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color,
            color.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: ResponsiveUtils.getScaledFontSize(context, 24),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            role,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: ResponsiveUtils.getScaledFontSize(context, 16),
            ),
          ),
          if (additionalInfo != null) ...[
            const SizedBox(height: 16),
            additionalInfo!,
          ],
        ],
      ),
    );
  }
}

// Responsive Activity List
class ResponsiveActivityList extends StatelessWidget {
  final List<ActivityItem> activities;
  final int? maxItems;

  const ResponsiveActivityList({
    super.key,
    required this.activities,
    this.maxItems,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    final itemsToShow = maxItems ?? (isMobile ? 3 : 5);
    final displayActivities = activities.take(itemsToShow).toList();
    
    return Card(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: displayActivities.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final activity = displayActivities[index];
          return ListTile(
            contentPadding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 20,
              vertical: isMobile ? 8 : 12,
            ),
            leading: CircleAvatar(
              backgroundColor: activity.color.withValues(alpha: 0.1),
              child: Icon(
                activity.icon,
                color: activity.color,
                size: 20,
              ),
            ),
            title: Text(
              activity.title,
              style: TextStyle(
                fontSize: ResponsiveUtils.getScaledFontSize(context, 16),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              activity.subtitle,
              style: TextStyle(
                fontSize: ResponsiveUtils.getScaledFontSize(context, 14),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Text(
              activity.time,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: ResponsiveUtils.getScaledFontSize(context, 12),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Activity Item Model
class ActivityItem {
  final String title;
  final String subtitle;
  final String time;
  final IconData icon;
  final Color color;

  const ActivityItem({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    required this.color,
  });
}

// Responsive Dashboard Layout
class ResponsiveDashboardLayout extends StatelessWidget {
  final Widget welcomeCard;
  final List<Widget> statsCards;
  final List<Widget> quickActions;
  final Widget? activitiesSection;
  final List<Widget>? additionalSections;

  const ResponsiveDashboardLayout({
    super.key,
    required this.welcomeCard,
    required this.statsCards,
    required this.quickActions,
    this.activitiesSection,
    this.additionalSections,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveContainer(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Card
            welcomeCard,
            const SizedBox(height: 24),
            
            // Stats Overview
            ResponsiveSectionHeader(
              title: 'Overview',
              subtitle: 'Key metrics and statistics',
            ),
            ResponsiveGrid(
              mobileColumns: 2,
              tabletColumns: 3,
              desktopColumns: 4,
              childAspectRatio: ResponsiveUtils.responsive(
                context,
                mobile: 1.1,
                tablet: 1.2,
                desktop: 1.3,
              ),
              children: statsCards,
            ),
            
            const SizedBox(height: 24),
            
            // Quick Actions
            ResponsiveSectionHeader(
              title: 'Quick Actions',
              subtitle: 'Frequently used functions',
            ),
            ResponsiveGrid(
              mobileColumns: 2,
              tabletColumns: 3,
              desktopColumns: ResponsiveUtils.isLargeDesktop(context) ? 6 : 4,
              childAspectRatio: ResponsiveUtils.responsive(
                context,
                mobile: 1.0,
                tablet: 1.1,
                desktop: 1.2,
              ),
              children: quickActions,
            ),
            
            if (activitiesSection != null) ...[
              const SizedBox(height: 24),
              activitiesSection!,
            ],
            
            if (additionalSections != null) ...[
              const SizedBox(height: 24),
              ...additionalSections!,
            ],
            
            // Bottom padding for mobile navigation
            SizedBox(height: ResponsiveUtils.isMobile(context) ? 100 : 24),
          ],
        ),
      ),
    );
  }
}
