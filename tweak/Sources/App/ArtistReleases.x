#import "Core/SGViewTree.h"
#import "Redesigned/Artist/ArtistDiscography.h"
#import "Redesigned/Kit/SGRPass.h"

static Class releasesPage;
static NSString *const listID = @"Releases.Page.CollectionView";

// A diffable update can lay out only the collection, not its controller.
static void snapshotChanged(UICollectionView *list) {
    if (![list.accessibilityIdentifier isEqual:listID]) return;
    UIResponder *owner = list.nextResponder;
    while (owner && ![owner isKindOfClass:UIViewController.class]) owner = owner.nextResponder;
    if ([owner isKindOfClass:releasesPage]) [((UIViewController *)owner).viewIfLoaded setNeedsLayout];
}

%hook UICollectionView
- (void)reloadData {
    %orig;
    snapshotChanged((UICollectionView *)self);
}
%end

%hook UICollectionViewLayout
- (void)prepareForCollectionViewUpdates:(NSArray<UICollectionViewUpdateItem *> *)updates {
    %orig;
    snapshotChanged(((UICollectionViewLayout *)self).collectionView);
}
%end

// Show all is a separate destination shared by both looks, not a Music page hook.
%ctor {
    releasesPage = NSClassFromString(@"CreatorPages_ReleasesPageImpl.ReleasesViewController");
    if (!releasesPage) return;
    %init;
    SGRPassController(releasesPage, ^(UIViewController *page) {
        static char listKey;
        UICollectionView *list = (id)SGFindRemembered(page.viewIfLoaded, &listKey, ^BOOL(UIView *view) {
            return [view isKindOfClass:UICollectionView.class] && [view.accessibilityIdentifier isEqual:listID];
        });
        [SGRArtistDiscography layoutReleases:list controller:page];
    });
}
