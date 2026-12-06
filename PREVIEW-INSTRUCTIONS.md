# PlanIt Event Manager - Preview Instructions

## WordPress Playground Preview

This plugin includes a `blueprint.json` file that allows users to preview the plugin instantly using WordPress Playground - no installation required!

### How It Works

The blueprint automatically:
- Installs WordPress (latest version)
- Installs and activates PlanIt Event Manager
- Creates sample events, venues, organizers, categories, and tags
- Sets up a demo page with calendar and list views
- Configures plugin settings

### For Users

Users can preview the plugin by visiting:
```
https://playground.wordpress.net/?blueprint-url=https://raw.githubusercontent.com/brelandr/planit-event-manager/main/blueprint.json
```

Or by:
1. Going to [WordPress Playground](https://playground.wordpress.net/)
2. Clicking "Import Blueprint"
3. Entering the blueprint URL from the GitHub repository

### GitHub Repository Setup

To make the blueprint accessible:

1. **Commit the blueprint.json file:**
   ```bash
   git add blueprint.json
   git commit -m "Add WordPress Playground blueprint for plugin preview"
   git push origin main
   ```

2. **Verify the file is accessible:**
   The blueprint.json file should be accessible at:
   `https://raw.githubusercontent.com/[username]/[repo-name]/[branch]/blueprint.json`
   
   Replace:
   - `[username]` with your GitHub username (brelandr)
   - `[repo-name]` with your repository name (planit-event-manager)
   - `[branch]` with your main branch (usually `main` or `master`)

3. **Update readme.txt:**
   The readme.txt already includes a "Try It Live" section with the blueprint link.
   Make sure the GitHub repository URL matches your actual repository.

### Testing the Blueprint

After pushing to GitHub, test the blueprint URL:
1. Visit WordPress Playground
2. Import the blueprint using the full GitHub raw URL
3. Verify the plugin installs correctly
4. Check that sample events, venues, and organizers are created
5. Test the calendar and list views

### Customizing the Blueprint

To modify the sample data:
1. Edit `blueprint.json`
2. Adjust the PHP code in the "runPHP" steps
3. Test locally if possible
4. Commit and push changes

The blueprint uses WordPress Playground's Blueprint API. For more information:
- [WordPress Playground Documentation](https://wordpress.github.io/wordpress-playground/)
- [Blueprint Schema](https://playground.wordpress.net/blueprint-schema.json)
