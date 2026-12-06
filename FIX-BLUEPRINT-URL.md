# Fix Blueprint URL Issue

## Problem
WordPress Playground is trying to fetch the blueprint from the SVN URL but it's failing. The readme.txt on WordPress.org still has the old SVN URL instead of the GitHub raw URL.

## Solution

The readme.txt has been updated locally with the GitHub URL, but it needs to be committed to WordPress.org SVN.

### Step 1: Check out SVN (if not already checked out)

```bash
cd /Users/randy/wordpress-plugins
svn checkout https://plugins.svn.wordpress.org/planit-event-manager/ planit-event-manager-svn
```

### Step 2: Update readme.txt in SVN

```bash
cd /Users/randy/wordpress-plugins/planit-event-manager-svn
cp /Users/randy/wordpress-plugins/planit-event-manager/readme.txt trunk/readme.txt
cp /Users/randy/wordpress-plugins/planit-event-manager/readme.txt tags/1.0.0/readme.txt
```

### Step 3: Commit to WordPress.org

```bash
cd /Users/randy/wordpress-plugins/planit-event-manager-svn
svn commit -m "Update readme.txt: Use GitHub raw URL for blueprint to fix Playground fetch error" trunk/readme.txt tags/1.0.0/readme.txt
```

## Verification

After committing, verify the URL is updated:
- Check: https://plugins.svn.wordpress.org/planit-event-manager/trunk/readme.txt
- Check: https://plugins.svn.wordpress.org/planit-event-manager/tags/1.0.0/readme.txt

The preview link should now use:
```
https://playground.wordpress.net/?blueprint-url=https://raw.githubusercontent.com/brelandr/planit-event-manager/main/blueprint.json
```

## Why This Fixes It

1. GitHub raw URLs are more reliably accessible than SVN URLs
2. Better CORS support for WordPress Playground
3. No authentication or access restrictions

