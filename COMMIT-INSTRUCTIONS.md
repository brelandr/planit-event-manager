# WordPress.org SVN Commit Instructions

## Status
✅ Plugin files have been prepared and staged for commit to WordPress.org SVN

## Location
SVN checkout: `/Users/randy/wordpress-plugins/planit-event-manager-svn`

## Files Ready
- **Trunk**: All plugin files (35 files)
- **Tag**: Version 1.0.0 created

## To Commit

1. **Navigate to SVN directory:**
   ```bash
   cd /Users/randy/wordpress-plugins/planit-event-manager-svn
   ```

2. **Review what will be committed:**
   ```bash
   svn status
   ```

3. **Commit to WordPress.org:**
   ```bash
   svn commit -m "Initial release: PlanIt Event Manager v1.0.0"
   ```

4. **Enter credentials when prompted:**
   - Username: Your WordPress.org username
   - Password: Your WordPress.org password (or application password)

## After Commit

Once committed, your plugin will be live at:
- **Plugin page**: https://wordpress.org/plugins/planit-event-manager/
- **SVN URL**: https://plugins.svn.wordpress.org/planit-event-manager/

## Notes

- The commit includes both `trunk/` (development version) and `tags/1.0.0/` (stable release)
- WordPress.org will automatically sync the plugin within a few minutes after commit
- Users can install via: `Plugins > Add New > Search "PlanIt Event Manager"`

