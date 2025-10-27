# Task Completion Checklist for Snooker Score Board

## Before Submitting Changes

### 1. Code Quality
- [ ] Run `mise run fix` to format and analyze code
- [ ] Ensure no new warnings or errors from `flutter analyze`
- [ ] Verify code follows the project's style guidelines
- [ ] Check that all new code is properly documented

### 2. Testing
- [ ] Run `mise run test` to execute all tests
- [ ] Verify all existing tests pass
- [ ] Add new tests for any new functionality
- [ ] Manually test the feature in the app

### 3. Build Verification
- [ ] Run `flutter build web --debug` to verify web builds correctly
- [ ] Check in Android Studio or VSCode that there are no compilation errors

### 4. Git Workflow
- [ ] Commit changes with a meaningful commit message
- [ ] Follow conventional commit format if applicable
- [ ] Push to branch for review
- [ ] Update related documentation if needed

### 5. UI/UX Verification
- [ ] Check that changes work on different screen sizes
- [ ] Verify animations work as expected
- [ ] Ensure accessibility labels are properly set
- [ ] Test with both light and dark themes if applicable

### 6. Performance
- [ ] Check that there are no performance regressions
- [ ] Verify animations run smoothly
- [ ] Ensure no memory leaks in new code

### 7. Special Considerations for This Project
- [ ] If changing scoring logic, verify snooker rules are correctly implemented
- [ ] If modifying UI, verify it works for all player configurations (2+ players)
- [ ] Test century break detection and celebration features
- [ ] Verify game history persistence works correctly
- [ ] Check that foul handling works properly

### 8. AI/MCP Integration
- [ ] If adding new functionality relevant to AI assistance, consider adding appropriate documentation
- [ ] Verify the feature integrates well with the existing architecture
- [ ] Consider if the changes might affect the MCP server integration