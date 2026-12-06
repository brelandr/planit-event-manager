# SVN Commit Instructions - Fix Blueprint URL

## ✅ Verification Complete

The `readme.txt` file has been updated with the GitHub raw URL in **both locations**:
- Line 17: Main preview link at top of Description section
- Line 91: Direct preview link in "Try It Live" section

Both now use: `https://raw.githubusercontent.com/brelandr/planit-event-manager/main/blueprint.json`

## 📋 Manual Steps to Commit to WordPress.org SVN

Since there are shell execution issues, please run these commands manually in your terminal:

### Step 1: Check out or update SVN repository

```bash
cd /Users/randy/wordpress-plugins

# If SVN directory doesn't exist, check it out:
svn checkout https://plugins.svn.wordpress.org/planit-event-manager/ planit-event-manager-svn

# If SVN directory exists, update it:
cd planit-event-manager-svn
svn update
cd ..
```

### Step 2: Copy updated readme.txt to SVN

```bash
# Copy to trunk
cp /Users/randy/wordpress-plugins/planit-event-manager/readme.txt \
   /Users/randy/wordpress-plugins/planit-event-manager-svn/trunk/readme.txt

# Copy to stable tag (1.0.0)
cp /Users/randy/wordpress-plugins/planit-event-manager/readme.txt \
   /Users/randy/wordpress-plugins/planit-event-manager-svn/tags/1.0.0/readme.txt
```

### Step 3: Verify the changes

```bash
cd /Users/randy/wordpress-plugins/planit-event-manager-svn
svn status trunk/readme.txt tags/1.0.0/readme.txt

# Check the content to verify GitHub URL is present:
grep -n "blueprint-url" trunk/readme.txt
```

You should see the GitHub URL: `https://raw.githubusercontent.com/brelandr/planit-event-manager/main/blueprint.json`

### Step 4: Commit to WordPress.org

```bash
cd /Users/randy/wordpress-plugins/planit-event-manager-svn

svn commit -m "Update readme.txt: Use GitHub raw URL for blueprint to fix Playground fetch error" \
    trunk/readme.txt \
    tags/1.0.0/readme.txt
```

You'll be prompted for your WordPress.org SVN credentials:
- Username: `brelandr`
- Password: Your WordPress.org application password

### Step 5: Verify the commit

After committing, verify the files are updated:
- Check trunk: https://plugins.svn.wordpress.org/planit-event-manager/trunk/readme.txt
- Check tag: https://plugins.svn.wordpress.org/planit-event-manager/tags/1.0.0/readme.txt

Both should show the GitHub raw URL for the blueprint.

## 🎯 Expected Result

After committing and waiting 1-2 hours for WordPress.org cache to refresh:

1. The preview link on your plugin page will use the GitHub URL
2. WordPress Playground will successfully fetch the blueprint
3. The `BlueprintFetchError` will be resolved

## 🔍 Troubleshooting

If you get authentication errors:
- Use your WordPress.org application password (not your main password)
- Make sure you're using the correct username: `brelandr`

If you get "working copy locked" errors:
```bash
cd /Users/randy/wordpress-plugins/planit-event-manager-svn
svn cleanup
```

Then retry the commit.

