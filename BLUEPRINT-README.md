# Blueprint.json - WordPress.org Live Preview

This `blueprint.json` file enables the **Live Preview** feature on WordPress.org, allowing users to see your plugin in action directly from the plugin repository.

## What It Does

When users search for "PlanIt Event Manager" or click "More Details" on the plugin page, they can click **"Try it in Playground"** to see a live demo of your event calendar plugin.

## How It Works

The blueprint creates a fully functional WordPress site with:

1. **WordPress Installation** - Latest WordPress version
2. **Plugin Installation** - Automatically installs and activates PlanIt Event Manager
3. **Sample Data**:
   - 6 Event Categories (Conferences, Workshops, Concerts, Festivals, Webinars, Networking)
   - 10 Event Tags (Free, Networking, Technology, Music, Business, Education, etc.)
   - 4 Venues (Convention Center, Community Park, Tech Hub, Downtown Event Hall)
   - 4 Organizers (Tech Events Network, Community Arts Council, Business Leaders Association, Professional Development Institute)
   - 10 Sample Events (spread across upcoming dates)

4. **Demo Pages**:
   - Homepage with links to the event calendar
   - Demo page showcasing calendar and list views
   - Events archive page at `/events/`

## Landing Page

The preview opens at `/events/` - the events archive page where users can immediately see:
- Calendar view with populated events
- Event list view
- Event categories and tags
- Venue and organizer information

## SEO Benefits

The sample events include natural mentions of "Event Calendar" in their descriptions, which helps with:
- Search visibility on WordPress.org
- Demonstrating plugin capabilities
- Showing real-world usage examples

## Testing the Blueprint Locally

You can test the blueprint using WordPress Playground:

1. Go to: https://playground.wordpress.net/
2. Click "Import Blueprint"
3. Paste the contents of `blueprint.json`
4. Click "Load Blueprint"

## WordPress.org Integration

Once your plugin is approved on WordPress.org:

1. The blueprint.json file will be automatically detected
2. A "Try it in Playground" button will appear on your plugin page
3. Users can preview your plugin without installing it
4. The preview works in search results and on the plugin details page

## Requirements

- File must be named exactly `blueprint.json`
- Must be in the root of your plugin directory
- Must be valid JSON
- Must use the WordPress Playground blueprint schema

## Current Configuration

- **Landing Page**: `/events/` (Events archive)
- **PHP Version**: 8.2
- **WordPress Version**: Latest
- **Sample Events**: 10 events with dates spread across the next month
- **Event Types**: Mix of conferences, workshops, concerts, webinars, and networking events

## Updating the Blueprint

When you add new features to your plugin, consider updating the blueprint to showcase them:

1. Add sample data that demonstrates new features
2. Update the demo page content
3. Add more event examples if needed
4. Test the blueprint in Playground before committing

---

**Note**: The blueprint uses the plugin slug `planit-event-manager` which must match your WordPress.org plugin slug exactly.
