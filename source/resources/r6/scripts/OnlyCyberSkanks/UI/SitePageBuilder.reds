module OnlyCyberSkanks.UI

import OnlyCyberSkanks.Data.*
import OnlyCyberSkanks.Integrations.*

public class OnlyCyberSkanksPageController extends inkLogicController {
    private let m_game: GameInstance;
    private let m_root: wref<inkCompoundWidget>;
    private let m_gallery: ref<PhotoGalleryBridge>;

    // Screen & tab state (0 = Upload, 1 = Gallery, 2 = Contact, 3 = Ranks, 4 = Income, 5 = Requests)
    private let m_isLoggedIn: Bool;
    private let m_activeTab: Int32;
    private let m_passwordEntered: Bool;
    private let m_loginPhotoIndex: Int32;
    private let m_lastLoginPreviewHash: Uint32;
    private let m_hasLoadedLoginPreview: Bool;

    // Upload page state (only un-uploaded captures)
    private let m_uploadIndex: Int32;
    private let m_uploadIsNSFW: Bool;
    private let m_lastUploadPreviewHash: Uint32;
    private let m_hasLoadedUploadPreview: Bool;

    // Gallery page state (only published / uploaded captures)
    private let m_publishedIndex: Int32;
    private let m_galleryFilter: Int32;
    private let m_lastPublishedPreviewHash: Uint32;
    private let m_hasLoadedPublishedPreview: Bool;
    private let m_photoBrightnessLevel: Int32;

    // Cached filtered shot lists (avoids O(N*M) linear filtering on every click/scroll)
    private let m_cachedUnused: array<ref<PhotoModeShot>>;
    private let m_cachedPublished: array<ref<PhotoModeShot>>;
    private let m_shotListsDirty: Bool;

    // Contact Me page state (earned from subscriber growth)
    private let m_contactIndex: Int32;

    // Root panels
    private let m_loginPanel: wref<inkVerticalPanel>;
    private let m_dashboardPanel: wref<inkVerticalPanel>;

    // Tab panels inside dashboard
    private let m_uploadPage: wref<inkVerticalPanel>;
    private let m_galleryPage: wref<inkVerticalPanel>;
    private let m_contactPage: wref<inkVerticalPanel>;
    private let m_ranksPage: wref<inkVerticalPanel>;
    private let m_incomePage: wref<inkVerticalPanel>;
    private let m_whaleRequestPage: wref<inkVerticalPanel>;

    // Tab button backgrounds & Contact badge label
    private let m_tabUploadBg: wref<inkRectangle>;
    private let m_tabGalleryBg: wref<inkRectangle>;
    private let m_tabContactBg: wref<inkRectangle>;
    private let m_tabContactLabel: wref<inkText>;
    private let m_tabRanksBg: wref<inkRectangle>;
    private let m_tabIncomeBg: wref<inkRectangle>;
    private let m_tabWhaleRequestsBg: wref<inkRectangle>;
    private let m_whaleRequestActiveText: wref<inkText>;
    private let m_whaleRequestHistoryHeader: wref<inkText>;
    private let m_whaleRequestHistoryContainer: wref<inkVerticalPanel>;
    private let m_whaleRequestUploadBtn: wref<inkCanvas>;

    // Login screen widgets
    private let m_loginSubtitleText: wref<inkText>;
    private let m_loginPhotoHeader: wref<inkText>;
    private let m_loginPhotoNavRow: wref<inkHorizontalPanel>;
    private let m_loginPreviewImage: wref<inkImage>;
    private let m_loginPreviewPlaceholder: wref<inkText>;
    private let m_loginPhotoTitleText: wref<inkText>;
    private let m_loginPasswordText: wref<inkText>;
    private let m_loginStatusText: wref<inkText>;
    private let m_loginSubmitLabel: wref<inkText>;

    // Shared dashboard header widgets
    private let m_accountHolderText: wref<inkText>;
    private let m_statsText: wref<inkText>;

    // Upload page widgets (unused captures only)
    private let m_uploadPreviewImage: wref<inkImage>;
    private let m_uploadPreviewPlaceholder: wref<inkText>;
    private let m_uploadTitleText: wref<inkText>;
    private let m_uploadBadgeText: wref<inkText>;
    private let m_uploadCaptionText: wref<inkText>;
    private let m_uploadCollabText: wref<inkText>;
    private let m_uploadWhaleReqText: wref<inkText>;
    private let m_uploadFeedBtnBg: wref<inkRectangle>;
    private let m_uploadFeedBtnLabel: wref<inkText>;
    private let m_uploadBrightnessLabel: wref<inkText>;
    private let m_promoStatusText: wref<inkText>;
    private let m_statusText: wref<inkText>;

    // Gallery page widgets (published portfolio only)
    private let m_galFilterAllBg: wref<inkRectangle>;
    private let m_galFilterAllLabel: wref<inkText>;
    private let m_galFilterSfwBg: wref<inkRectangle>;
    private let m_galFilterSfwLabel: wref<inkText>;
    private let m_galFilterNsfwBg: wref<inkRectangle>;
    private let m_galFilterNsfwLabel: wref<inkText>;
    private let m_publishedPreviewImage: wref<inkImage>;
    private let m_publishedPreviewPlaceholder: wref<inkText>;
    private let m_publishedCounterText: wref<inkText>;
    private let m_galleryBrightnessLabel: wref<inkText>;
    private let m_galleryReplyLabel: wref<inkText>;
    private let m_publishedTitleText: wref<inkText>;
    private let m_publishedMetaText: wref<inkText>;
    private let m_publishedCaptionText: wref<inkText>;
    private let m_publishedCommentsContainer: wref<inkVerticalPanel>;
    private let m_galleryHighlightsText: wref<inkText>;
    private let m_galleryStatusText: wref<inkText>;

    // Contact Me page widgets
    private let m_contactConditionsText: wref<inkText>;
    private let m_contactBookedText: wref<inkText>;
    private let m_contactRepinBtn: wref<inkCanvas>;
    private let m_contactCancelBtn: wref<inkCanvas>;
    private let m_contactFromText: wref<inkText>;
    private let m_contactMsgText: wref<inkText>;
    private let m_contactReqText: wref<inkText>;
    private let m_contactRewardText: wref<inkText>;
    private let m_contactStatusText: wref<inkText>;
    private let m_contactInboxContainer: wref<inkVerticalPanel>;
    private let m_contactLoyalContainer: wref<inkVerticalPanel>;

    // Ranks page widgets
    private let m_roadmapPage: Int32;
    private let m_roadmapPage1Bg: wref<inkRectangle>;
    private let m_roadmapPage2Bg: wref<inkRectangle>;
    private let m_rankProgressText: wref<inkText>;
    private let m_ranksBarFill: wref<inkRectangle>;
    private let m_leaderboardContainer: wref<inkVerticalPanel>;
    private let m_rankRoadmapContainer: wref<inkVerticalPanel>;
    private let m_ranksNAHeader: wref<inkText>;
    private let m_ranksNAText: wref<inkText>;
    private let m_ranksNASubText: wref<inkText>;

    // Income page widgets
    private let m_incomePendingText: wref<inkText>;
    private let m_incomeStatusText: wref<inkText>;
    private let m_incomeOCSContainer: wref<inkVerticalPanel>;
    private let m_incomeNAContainer: wref<inkVerticalPanel>;
    private let m_incomeRankBarLabel: wref<inkText>;
    private let m_incomeRankBarFill: wref<inkRectangle>;
    private let m_incomeBCBarLabel: wref<inkText>;
    private let m_incomeBCBarOuter: wref<inkCanvas>;
    private let m_incomeBCBarFill: wref<inkRectangle>;

    // Persistent Right-Hand Creator Sidebar widgets
    private let m_sidebarFrame: wref<inkCanvas>;
    private let m_sideDailyText: wref<inkText>;
    private let m_sideDailyBarFill: wref<inkRectangle>;
    private let m_sideRivalText: wref<inkText>;
    private let m_sideRankBarLabel: wref<inkText>;
    private let m_sideRankBarFill: wref<inkRectangle>;
    private let m_sideMeetupText: wref<inkText>;
    private let m_sideStalkerHeader: wref<inkText>;
    private let m_sideStalkerText: wref<inkText>;
    private let m_sideActivityContainer: wref<inkVerticalPanel>;

    public func Initialize(
        game: GameInstance,
        requestsHandler: wref<inkISystemRequestsHandler>,
        preloadedGallery: ref<PhotoGalleryBridge>,
        root: ref<inkCompoundWidget>
    ) -> Void {
        this.m_game = game;
        this.m_root = root;
        this.m_isLoggedIn = false;
        this.m_activeTab = 0;
        this.m_passwordEntered = false;
        this.m_loginPhotoIndex = 0;
        this.m_lastLoginPreviewHash = 0u;
        this.m_hasLoadedLoginPreview = false;
        this.m_uploadIndex = 0;
        this.m_uploadIsNSFW = false;
        this.m_lastUploadPreviewHash = 0u;
        this.m_hasLoadedUploadPreview = false;
        this.m_publishedIndex = 0;
        this.m_galleryFilter = 0;
        this.m_lastPublishedPreviewHash = 0u;
        this.m_hasLoadedPublishedPreview = false;
        this.m_photoBrightnessLevel = 0;
        this.m_shotListsDirty = true;
        this.m_contactIndex = 0;
        this.m_roadmapPage = 0;

        NABridge.SetBrowserOpen(game, true);

        this.BuildLayout(root);

        root.RegisterToCallback(n"OnGalleryReady", this, n"OnGalleryReady");

        if IsDefined(preloadedGallery) {
            this.m_gallery = preloadedGallery;
            this.m_gallery.SetEventTarget(root, n"OnGalleryReady");
            // Lazily trigger the first disk scan only when the player opens Only CyberSkanks
            if !this.m_gallery.IsLoaded() && !this.m_gallery.IsLoading() {
                this.m_gallery.RequestScreenshots();
            }
            // Pre-select V's saved avatar immediately if shots are already preloaded
            if this.m_gallery.GetShotCount() > 0 {
                let sys = OnlyCyberSkanksSystem.GetInstance(game);
                if IsDefined(sys) {
                    let savedIdx = this.m_gallery.FindShotIndexByHash(sys.GetProfilePhotoHash());
                    if savedIdx >= 0 {
                        this.m_loginPhotoIndex = savedIdx;
                    }
                }
            }
        } else {
            this.m_gallery = new PhotoGalleryBridge();
            if !this.m_gallery.Initialize(game, requestsHandler, root, n"OnGalleryReady", true) {
                let err = "Could not access Photo Mode gallery handler (requires Cyberpunk 2077 2.2+).";
                if IsDefined(this.m_loginStatusText) {
                    this.m_loginStatusText.SetText(err);
                }
                if IsDefined(this.m_statusText) {
                    this.m_statusText.SetText(err);
                }
            }
        }

        this.RefreshUI();
    }

    public func Shutdown() -> Void {
        NABridge.SetBrowserOpen(this.m_game, false);
        if IsDefined(this.m_root) {
            this.m_root.UnregisterFromCallback(n"OnGalleryReady", this, n"OnGalleryReady");
            this.m_root = null;
        }
        if IsDefined(this.m_gallery) {
            // Keep preloaded gallery alive on the site listener; only detach page callback
            this.m_gallery.ClearEventTarget();
            this.m_gallery = null;
        }
        ArrayClear(this.m_cachedUnused);
        ArrayClear(this.m_cachedPublished);
        this.m_shotListsDirty = true;
    }

    protected cb func OnUninitialize() -> Bool {
        this.Shutdown();
        return true;
    }

    private func BuildLayout(root: ref<inkCompoundWidget>) -> Void {
        let bg = new inkRectangle();
        bg.SetName(n"Background");
        bg.SetAnchor(inkEAnchor.Fill);
        bg.SetTintColor(new HDRColor(0.09, 0.05, 0.15, 1.0));
        bg.Reparent(root);

        this.BuildLoginScreen(root);
        this.BuildDashboardScreen(root);
    }

    // ========================================================================
    // LOGIN / ACCOUNT HOLDER VERIFICATION SCREEN
    // ========================================================================

    private func BuildDashboardScreen(root: ref<inkCompoundWidget>) -> Void {
        let mainCol = new inkVerticalPanel();
        mainCol.SetName(n"DashboardPanel");
        mainCol.SetAnchor(inkEAnchor.Fill);
        mainCol.SetMargin(new inkMargin(44.0, 16.0, 44.0, 16.0));
        mainCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 12.0));
        mainCol.SetVisible(false);
        mainCol.Reparent(root);
        this.m_dashboardPanel = mainCol;

        // Top Header + Navigation Tabs Row
        let topBar = new inkHorizontalPanel();
        topBar.SetChildMargin(new inkMargin(0.0, 0.0, 24.0, 0.0));
        topBar.Reparent(mainCol);

        let brandCol = new inkVerticalPanel();
        brandCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 4.0));
        brandCol.Reparent(topBar);

        let title = this.CreateText("ONLY CYBERSKANKS", 54, new HDRColor(1.0, 0.25, 0.66, 1.0));
        title.Reparent(brandCol);

        let accountHolder = this.CreateText(
            "Account Holder: V  |  NETdir://onlycyberskanks.net",
            26,
            new HDRColor(0.40, 0.95, 1.0, 1.0)
        );
        accountHolder.Reparent(brandCol);
        this.m_accountHolderText = accountHolder;

        // Navigation Buttons Row: UPLOAD | GALLERY | CONTACT | RANKS | INCOME | REQUESTS | LOG OUT
        let navTabs = new inkHorizontalPanel();
        navTabs.SetMargin(new inkMargin(10.0, 10.0, 0.0, 0.0));
        navTabs.SetChildMargin(new inkMargin(0.0, 0.0, 10.0, 0.0));
        navTabs.Reparent(topBar);

        let uploadTab = this.CreateTabButton("UPLOAD", n"OnTabUpload", 160.0);
        this.m_tabUploadBg = uploadTab.GetWidget(n"Bg") as inkRectangle;
        uploadTab.Reparent(navTabs);

        let galleryTab = this.CreateTabButton("GALLERY", n"OnTabGallery", 170.0);
        this.m_tabGalleryBg = galleryTab.GetWidget(n"Bg") as inkRectangle;
        galleryTab.Reparent(navTabs);

        let contactTab = this.CreateTabButton("CONTACT", n"OnTabContact", 210.0);
        this.m_tabContactBg = contactTab.GetWidget(n"Bg") as inkRectangle;
        this.m_tabContactLabel = contactTab.GetWidget(n"Label") as inkText;
        contactTab.Reparent(navTabs);

        let ranksTab = this.CreateTabButton("RANKS", n"OnTabRanks", 155.0);
        this.m_tabRanksBg = ranksTab.GetWidget(n"Bg") as inkRectangle;
        ranksTab.Reparent(navTabs);

        let incomeTab = this.CreateTabButton("INCOME", n"OnTabIncome", 165.0);
        this.m_tabIncomeBg = incomeTab.GetWidget(n"Bg") as inkRectangle;
        incomeTab.Reparent(navTabs);

        let whaleRequestsTab = this.CreateTabButton("REQUESTS", n"OnTabWhaleRequests", 185.0);
        this.m_tabWhaleRequestsBg = whaleRequestsTab.GetWidget(n"Bg") as inkRectangle;
        whaleRequestsTab.Reparent(navTabs);

        let logoutBtn = this.CreateButton("LOG OUT", n"OnLogout", new HDRColor(0.24, 0.20, 0.36, 1.0), 165.0);
        logoutBtn.Reparent(navTabs);

        // Shared Quick Stats Strip
        let statsText = this.CreateText("", 34, new HDRColor(1.0, 1.0, 1.0, 1.0));
        statsText.Reparent(mainCol);
        this.m_statsText = statsText;

        // Widescreen 2-Column Body: Main Active Tab (Left) + Persistent Creator Sidebar (Right)
        let contentRow = new inkHorizontalPanel();
        contentRow.SetName(n"ContentRow");
        contentRow.SetChildMargin(new inkMargin(0.0, 0.0, 30.0, 0.0));
        contentRow.Reparent(mainCol);

        let mainStage = new inkVerticalPanel();
        mainStage.SetName(n"MainStage");
        mainStage.Reparent(contentRow);

        // Build the 6 Tab Pages inside MainStage
        this.BuildUploadPage(mainStage);
        this.BuildGalleryPage(mainStage);
        this.BuildContactPage(mainStage);
        this.BuildRanksPage(mainStage);
        this.BuildIncomePage(mainStage);
        this.BuildWhaleRequestsPage(mainStage);

        // Build Persistent Right-Hand Creator Sidebar (sized to sit strictly inside Keystone borders)
        this.BuildCreatorSidebar(contentRow);
    }

    // ------------------------------------------------------------------------
    // PERSISTENT RIGHT-HAND CREATOR SIDEBAR (FITS INSIDE KEYSTONE FRAME)
    // ------------------------------------------------------------------------

    private func BuildCreatorSidebar(parent: ref<inkHorizontalPanel>) -> Void {
        let sideOuter = new inkCanvas();
        sideOuter.SetName(n"CreatorSidebarFrame");
        sideOuter.SetSize(new Vector2(640.0, 860.0));
        sideOuter.Reparent(parent);
        this.m_sidebarFrame = sideOuter;

        let sideBorder = new inkRectangle();
        sideBorder.SetAnchor(inkEAnchor.Fill);
        sideBorder.SetTintColor(new HDRColor(0.55, 0.16, 0.48, 0.90));
        sideBorder.Reparent(sideOuter);

        let sideInner = new inkCanvas();
        sideInner.SetAnchor(inkEAnchor.Fill);
        sideInner.SetMargin(new inkMargin(4.0, 4.0, 4.0, 4.0));
        sideInner.Reparent(sideOuter);

        let sideBg = new inkRectangle();
        sideBg.SetAnchor(inkEAnchor.Fill);
        sideBg.SetTintColor(new HDRColor(0.07, 0.04, 0.13, 1.0));
        sideBg.Reparent(sideInner);

        let sideCol = new inkVerticalPanel();
        sideCol.SetAnchor(inkEAnchor.Fill);
        sideCol.SetMargin(new inkMargin(22.0, 18.0, 22.0, 18.0));
        sideCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 12.0));
        sideCol.Reparent(sideInner);

        // 1. Daily Creator Goal
        let dailyHeader = this.CreateText("DAILY CREATOR GOAL", 30, new HDRColor(1.0, 0.88, 0.35, 1.0));
        dailyHeader.Reparent(sideCol);

        let dailyText = this.CreateText("", 24, new HDRColor(0.95, 0.96, 1.0, 1.0));
        dailyText.SetWrapping(true, 588.0);
        dailyText.Reparent(sideCol);
        this.m_sideDailyText = dailyText;

        let dailyBarOuter = new inkCanvas();
        dailyBarOuter.SetSize(new Vector2(588.0, 20.0));
        dailyBarOuter.Reparent(sideCol);

        let dailyTrack = new inkRectangle();
        dailyTrack.SetAnchor(inkEAnchor.Fill);
        dailyTrack.SetTintColor(new HDRColor(0.18, 0.16, 0.28, 1.0));
        dailyTrack.Reparent(dailyBarOuter);

        let dailyFill = new inkRectangle();
        dailyFill.SetAnchor(inkEAnchor.TopLeft);
        dailyFill.SetSize(new Vector2(0.0, 20.0));
        dailyFill.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
        dailyFill.Reparent(dailyBarOuter);
        this.m_sideDailyBarFill = dailyFill;

        // 2. Next Rival Target + Visual Rank Progress Bar
        let rivalHeader = this.CreateText("CHART TARGET & RANK", 30, new HDRColor(1.0, 0.30, 0.68, 1.0));
        rivalHeader.SetMargin(new inkMargin(0.0, 10.0, 0.0, 0.0));
        rivalHeader.Reparent(sideCol);

        let rivalText = this.CreateText("", 24, new HDRColor(1.0, 0.88, 0.35, 1.0));
        rivalText.SetWrapping(true, 588.0);
        rivalText.Reparent(sideCol);
        this.m_sideRivalText = rivalText;

        let rankBarLabel = this.CreateText("", 23, new HDRColor(0.86, 0.92, 1.0, 1.0));
        rankBarLabel.SetWrapping(true, 588.0);
        rankBarLabel.Reparent(sideCol);
        this.m_sideRankBarLabel = rankBarLabel;

        let rankBarOuter = new inkCanvas();
        rankBarOuter.SetSize(new Vector2(588.0, 20.0));
        rankBarOuter.Reparent(sideCol);

        let rankTrack = new inkRectangle();
        rankTrack.SetAnchor(inkEAnchor.Fill);
        rankTrack.SetTintColor(new HDRColor(0.18, 0.16, 0.28, 1.0));
        rankTrack.Reparent(rankBarOuter);

        let rankFill = new inkRectangle();
        rankFill.SetAnchor(inkEAnchor.TopLeft);
        rankFill.SetSize(new Vector2(0.0, 20.0));
        rankFill.SetTintColor(new HDRColor(0.95, 0.22, 0.62, 1.0));
        rankFill.Reparent(rankBarOuter);
        this.m_sideRankBarFill = rankFill;

        // 3. Active Meetup Status
        let meetupHeader = this.CreateText("ACTIVE MEETUP STATUS", 30, new HDRColor(0.30, 0.98, 0.65, 1.0));
        meetupHeader.SetMargin(new inkMargin(0.0, 10.0, 0.0, 0.0));
        meetupHeader.Reparent(sideCol);

        let meetupText = this.CreateText("", 24, new HDRColor(0.92, 0.96, 1.0, 1.0));
        meetupText.SetWrapping(true, 588.0);
        meetupText.Reparent(sideCol);
        this.m_sideMeetupText = meetupText;

        // 3b. Stalker DM Alert (@V_Watch3r — hidden until Stage 1 at 250+ subs)
        let stalkerHeader = this.CreateText("", 28, new HDRColor(1.0, 0.22, 0.28, 1.0));
        stalkerHeader.SetMargin(new inkMargin(0.0, 10.0, 0.0, 0.0));
        stalkerHeader.SetVisible(false);
        stalkerHeader.Reparent(sideCol);
        this.m_sideStalkerHeader = stalkerHeader;

        let stalkerText = this.CreateText("", 23, new HDRColor(1.0, 0.88, 0.88, 1.0));
        stalkerText.SetWrapping(true, 588.0);
        stalkerText.SetVisible(false);
        stalkerText.Reparent(sideCol);
        this.m_sideStalkerText = stalkerText;

        // 4. Live Activity Feed
        let feedHeader = this.CreateText("LIVE ACTIVITY FEED", 30, new HDRColor(0.40, 0.95, 1.0, 1.0));
        feedHeader.SetMargin(new inkMargin(0.0, 10.0, 0.0, 0.0));
        feedHeader.Reparent(sideCol);

        let activityContainer = new inkVerticalPanel();
        activityContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 6.0));
        activityContainer.Reparent(sideCol);
        this.m_sideActivityContainer = activityContainer;
    }

    // ------------------------------------------------------------------------
    // PAGE 1: UPLOAD (ONLY UN-UPLOADED PHOTO MODE CAPTURES)
    // ------------------------------------------------------------------------

    private func CreateTabButton(label: String, callbackName: CName, width: Float) -> ref<inkCanvas> {
        let btn = new inkCanvas();
        btn.SetSize(new Vector2(width, 64.0));
        btn.SetInteractive(true);
        btn.RegisterToCallback(n"OnRelease", this, callbackName);

        let bg = new inkRectangle();
        bg.SetName(n"Bg");
        bg.SetAnchor(inkEAnchor.Fill);
        bg.SetTintColor(new HDRColor(0.20, 0.20, 0.30, 1.0));
        bg.Reparent(btn);

        let txt = this.CreateText(label, 30, new HDRColor(1.0, 1.0, 1.0, 1.0));
        txt.SetName(n"Label");
        txt.SetAnchor(inkEAnchor.Centered);
        txt.SetAnchorPoint(new Vector2(0.5, 0.5));
        txt.Reparent(btn);

        return btn;
    }

    private func CreateButton(label: String, callbackName: CName, tint: HDRColor, width: Float) -> ref<inkCanvas> {
        let btn = new inkCanvas();
        btn.SetSize(new Vector2(width, 64.0));
        btn.SetInteractive(true);
        btn.RegisterToCallback(n"OnRelease", this, callbackName);

        let bg = new inkRectangle();
        bg.SetAnchor(inkEAnchor.Fill);
        bg.SetTintColor(tint);
        bg.Reparent(btn);

        let txt = this.CreateText(label, 30, new HDRColor(1.0, 1.0, 1.0, 1.0));
        txt.SetName(n"Label");
        txt.SetAnchor(inkEAnchor.Centered);
        txt.SetAnchorPoint(new Vector2(0.5, 0.5));
        txt.Reparent(btn);

        return btn;
    }

    private func CreateText(content: String, fontSize: Int32, color: HDRColor) -> ref<inkText> {
        let text = new inkText();
        text.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
        text.SetFontStyle(n"Semi-Bold");
        text.SetFontSize(fontSize);
        text.SetTintColor(color);
        text.SetText(content);
        return text;
    }

    protected cb func OnTabUpload(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.m_activeTab = 0;
            this.m_hasLoadedUploadPreview = false;
            this.m_lastUploadPreviewHash = 0u;
            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnTabGallery(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.m_activeTab = 1;
            this.m_hasLoadedPublishedPreview = false;
            this.m_lastPublishedPreviewHash = 0u;
            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnTabContact(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if IsDefined(sys) {
                sys.MarkContactsRead();
            }
            this.m_activeTab = 2;
            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnTabRanks(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if IsDefined(sys) {
                let rank = sys.GetCurrentRank();
                this.m_roadmapPage = (rank.tier >= 6) ? 1 : 0;
            }
            this.m_activeTab = 3;
            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnRoadmapPage1(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.m_roadmapPage = 0;
            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnRoadmapPage2(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.m_roadmapPage = 1;
            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnTabIncome(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.m_activeTab = 4;
            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnTabWhaleRequests(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.m_activeTab = 5;
            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnWhaleRequestGoToUpload(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.m_activeTab = 0;
            this.m_hasLoadedUploadPreview = false;
            this.m_lastUploadPreviewHash = 0u;
            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnGalleryReady(widget: wref<inkWidget>) -> Bool {
        let count = IsDefined(this.m_gallery) ? this.m_gallery.GetShotCount() : 0;
        let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);

        if count == 0 {
            this.m_loginPhotoIndex = 0;
            this.m_uploadIndex = 0;
            this.m_publishedIndex = 0;
        } else if IsDefined(sys) {
            let savedIdx = this.m_gallery.FindShotIndexByHash(sys.GetProfilePhotoHash());
            if savedIdx >= 0 {
                this.m_loginPhotoIndex = savedIdx;
            } else if this.m_loginPhotoIndex >= count {
                this.m_loginPhotoIndex = 0;
            }
        }

        this.m_shotListsDirty = true;
        this.m_hasLoadedLoginPreview = false;
        this.m_lastLoginPreviewHash = 0u;
        this.m_hasLoadedUploadPreview = false;
        this.m_lastUploadPreviewHash = 0u;
        this.m_hasLoadedPublishedPreview = false;
        this.m_lastPublishedPreviewHash = 0u;

        if IsDefined(this.m_statusText) && IsDefined(sys) {
            let unused = this.CollectUnusedShots(sys);
            let unusedCount = ArraySize(unused);
            let capNote = (IsDefined(this.m_gallery) && this.m_gallery.IsFolderCapped())
                ? s" (showing newest \(OCSSettings.GetPhotoSyncLimit(this.m_game)) of \(this.m_gallery.GetTotalFolderCount()) + published)"
                : "";
            if unusedCount > 0 {
                this.m_statusText.SetText(s"Found \(unusedCount) unused Photo Mode capture(s) ready to upload\(capNote).");
            } else if count > 0 {
                this.m_statusText.SetText(s"All Photo Mode captures have already been uploaded\(capNote)! Snap a new photo (N) and hit Refresh.");
            } else {
                this.m_statusText.SetText("No Photo Mode captures found. Snap a photo in Photo Mode (N), then hit Refresh.");
            }
        }

        this.RefreshUI();
        return true;
    }

    private func RefreshUI() -> Void {
        let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
        if !IsDefined(sys) {
            return;
        }
        sys.SimulateRivalActivity();

        if IsDefined(this.m_loginPanel) {
            this.m_loginPanel.SetVisible(!this.m_isLoggedIn);
        }
        if IsDefined(this.m_dashboardPanel) {
            this.m_dashboardPanel.SetVisible(this.m_isLoggedIn);
        }

        if !this.m_isLoggedIn {
            this.RefreshLoginScreen(sys);
            return;
        }

        // Toggle active tab page
        if IsDefined(this.m_uploadPage) {
            this.m_uploadPage.SetVisible(this.m_activeTab == 0);
        }
        if IsDefined(this.m_galleryPage) {
            this.m_galleryPage.SetVisible(this.m_activeTab == 1);
        }
        if IsDefined(this.m_contactPage) {
            this.m_contactPage.SetVisible(this.m_activeTab == 2);
        }
        if IsDefined(this.m_ranksPage) {
            this.m_ranksPage.SetVisible(this.m_activeTab == 3);
        }
        if IsDefined(this.m_incomePage) {
            this.m_incomePage.SetVisible(this.m_activeTab == 4);
        }
        if IsDefined(this.m_whaleRequestPage) {
            this.m_whaleRequestPage.SetVisible(this.m_activeTab == 5);
        }
        // Hide the right-hand Creator Sidebar on GALLERY so photos can fill the full Cinema Split view
        if IsDefined(this.m_sidebarFrame) {
            this.m_sidebarFrame.SetVisible(this.m_activeTab != 1);
        }

        let inactiveTint = new HDRColor(0.18, 0.18, 0.28, 1.0);
        if IsDefined(this.m_tabUploadBg) {
            this.m_tabUploadBg.SetTintColor(this.m_activeTab == 0 ? new HDRColor(0.62, 0.08, 0.36, 1.0) : inactiveTint);
        }
        if IsDefined(this.m_tabGalleryBg) {
            this.m_tabGalleryBg.SetTintColor(this.m_activeTab == 1 ? new HDRColor(0.12, 0.42, 0.58, 1.0) : inactiveTint);
        }
        let unreadContacts = sys.GetUnreadContactCount();
        if IsDefined(this.m_tabContactLabel) {
            this.m_tabContactLabel.SetText(unreadContacts > 0 ? s"CONTACT (\(unreadContacts))" : "CONTACT");
        }
        if IsDefined(this.m_tabContactBg) {
            if this.m_activeTab == 2 {
                this.m_tabContactBg.SetTintColor(new HDRColor(0.45, 0.14, 0.56, 1.0));
            } else if unreadContacts > 0 {
                this.m_tabContactBg.SetTintColor(new HDRColor(0.74, 0.16, 0.44, 1.0));
            } else {
                this.m_tabContactBg.SetTintColor(inactiveTint);
            }
        }
        if IsDefined(this.m_tabRanksBg) {
            this.m_tabRanksBg.SetTintColor(this.m_activeTab == 3 ? new HDRColor(0.58, 0.42, 0.06, 1.0) : inactiveTint);
        }
        if IsDefined(this.m_tabIncomeBg) {
            this.m_tabIncomeBg.SetTintColor(this.m_activeTab == 4 ? new HDRColor(0.06, 0.46, 0.30, 1.0) : inactiveTint);
        }
        if IsDefined(this.m_tabWhaleRequestsBg) {
            this.m_tabWhaleRequestsBg.SetTintColor(this.m_activeTab == 5 ? new HDRColor(0.62, 0.40, 0.08, 1.0) : inactiveTint);
        }

        // Shared header stats
        let rank = sys.GetCurrentRank();
        let pos = sys.GetLeaderboardPosition();

        if IsDefined(this.m_accountHolderText) {
            let profileNote = "No Avatar Set";
            if IsDefined(this.m_gallery) {
                let savedIdx = this.m_gallery.FindShotIndexByHash(sys.GetProfilePhotoHash());
                if savedIdx >= 0 {
                    let pShot = this.m_gallery.GetShot(savedIdx);
                    if IsDefined(pShot) {
                        profileNote = s"Avatar: \(pShot.displayTitle)";
                    }
                }
            }
            this.m_accountHolderText.SetText(s"Account Holder: V  |  \(profileNote)");
        }

        if IsDefined(this.m_statsText) {
            this.m_statsText.SetText(
                s"Chart: #\(pos)  \(rank.badge) \(rank.title)   |   Subs: \(sys.GetSubscribers())   |   Pending: €$\(sys.GetPendingEddies())   |   Lifetime: €$\(sys.GetTotalEarned())"
            );
        }

        if this.m_activeTab == 0 {
            this.RefreshUploadPage(sys);
        } else if this.m_activeTab == 1 {
            this.RefreshGalleryPage(sys);
        } else if this.m_activeTab == 2 {
            this.RefreshContactPage(sys);
        } else if this.m_activeTab == 3 {
            this.RefreshRanksPage(sys);
        } else if this.m_activeTab == 4 {
            this.RefreshIncomePage(sys);
        } else if this.m_activeTab == 5 {
            this.RefreshWhaleRequestsPage(sys);
        }

        this.RefreshCreatorSidebar(sys);
    }

    private func RefreshCreatorSidebar(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        // 1. Daily Creator Goal
        let dailyDone = sys.GetDailyUploadsToday();
        let dailyTarget = sys.GetDailyGoalTarget();
        let dailyComplete = sys.IsDailyGoalComplete();
        if IsDefined(this.m_sideDailyText) {
            if dailyComplete {
                this.m_sideDailyText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                this.m_sideDailyText.SetText(s"[COMPLETED] \(dailyTarget)/\(dailyTarget) Originals today (+€$\(sys.GetDailyGoalReward()) earned)");
            } else {
                this.m_sideDailyText.SetTintColor(new HDRColor(0.95, 0.96, 1.0, 1.0));
                this.m_sideDailyText.SetText(s"Upload \(dailyTarget) Originals today: \(dailyDone)/\(dailyTarget)  (+€$\(sys.GetDailyGoalReward()) & +25 Subs)");
            }
        }
        if IsDefined(this.m_sideDailyBarFill) {
            let ratio = ClampF(Cast<Float>(dailyDone) / Cast<Float>(Max(1, dailyTarget)), 0.0, 1.0);
            this.m_sideDailyBarFill.SetSize(new Vector2(588.0 * ratio, 20.0));
        }

        // 2. Next Rival Target + Visual Rank Progress Bar
        if IsDefined(this.m_sideRivalText) {
            this.m_sideRivalText.SetText(sys.GetNextRivalSummary());
        }

        let rank = sys.GetCurrentRank();
        if sys.HasNextRank() {
            let nextRank = sys.GetNextRank();
            let subs = sys.GetSubscribers();
            let pctFloat = ClampF(Cast<Float>(subs) / Cast<Float>(Max(1, nextRank.minSubscribers)), 0.0, 1.0);
            let pctInt = Cast<Int32>(pctFloat * 100.0);
            if IsDefined(this.m_sideRankBarLabel) {
                this.m_sideRankBarLabel.SetText(
                    s"Next Rank: \(nextRank.title) — \(subs)/\(nextRank.minSubscribers) subs (\(pctInt)%), \(sys.GetOriginalUploadCount())/\(nextRank.minOriginals) orig"
                );
            }
            if IsDefined(this.m_sideRankBarFill) {
                this.m_sideRankBarFill.SetSize(new Vector2(588.0 * pctFloat, 20.0));
            }
        } else {
            if IsDefined(this.m_sideRankBarLabel) {
                this.m_sideRankBarLabel.SetText(s"MAX RANK ACHIEVED — \(rank.badge) \(rank.title) (100%)");
            }
            if IsDefined(this.m_sideRankBarFill) {
                this.m_sideRankBarFill.SetSize(new Vector2(588.0, 20.0));
            }
        }

        // 3. Active Meetup Status
        if IsDefined(this.m_sideMeetupText) {
            if NABridge.HasBookedMeetup(this.m_game) {
                this.m_sideMeetupText.SetTintColor(new HDRColor(1.0, 0.88, 0.30, 1.0));
                this.m_sideMeetupText.SetText(NABridge.GetBookedMeetupSummary(this.m_game));
            } else {
                let unread = sys.GetUnreadContactCount();
                let unlockedOffers = sys.GetUnlockedOffers();
                let offerCount = ArraySize(unlockedOffers);
                if unread > 0 {
                    this.m_sideMeetupText.SetTintColor(new HDRColor(1.0, 0.35, 0.72, 1.0));
                    this.m_sideMeetupText.SetText(s"\(unread) unread fan meetup DM(s)! Open CONTACT to accept and pin a street spot.");
                } else if offerCount > 0 {
                    this.m_sideMeetupText.SetTintColor(new HDRColor(0.86, 0.94, 1.0, 1.0));
                    this.m_sideMeetupText.SetText(s"\(offerCount) fan meetup request(s) waiting in your CONTACT inbox.");
                } else {
                    this.m_sideMeetupText.SetTintColor(new HDRColor(0.76, 0.80, 0.88, 1.0));
                    this.m_sideMeetupText.SetText(s"No active meetup. Next fan DM expected around \(sys.GetNextContactSubGoal()) subs.");
                }
            }
        }

        // 3b. Stalker DM Alert (@V_Watch3r)
        if IsDefined(this.m_sideStalkerHeader) && IsDefined(this.m_sideStalkerText) {
            let stalker = OnlyCyberSkanksStalkerSystem.GetInstance(this.m_game);
            let stStage = (OCSSettings.IsStalkerEnabled(this.m_game) && IsDefined(stalker)) ? stalker.GetStage() : 0;
            if stStage >= 1 {
                this.m_sideStalkerHeader.SetVisible(true);
                this.m_sideStalkerText.SetVisible(true);
                let hCol = new HDRColor(1.0, 0.30, 0.72, 1.0);
                if stStage >= 3 && stStage <= 5 {
                    hCol = new HDRColor(1.0, 0.72, 0.22, 1.0);
                } else if stStage >= 6 && stStage <= 8 {
                    hCol = new HDRColor(1.0, 0.18, 0.24, 1.0);
                } else if stStage >= 9 {
                    hCol = new HDRColor(0.30, 0.98, 0.65, 1.0);
                }
                this.m_sideStalkerHeader.SetTintColor(hCol);
                this.m_sideStalkerHeader.SetText(stalker.GetStageTitle(stStage));
                this.m_sideStalkerText.SetText(s"\"\(stalker.GetStageMessage(stStage))\"");
            } else {
                this.m_sideStalkerHeader.SetVisible(false);
                this.m_sideStalkerText.SetVisible(false);
            }
        }

        // 4. Live Activity Feed
        if IsDefined(this.m_sideActivityContainer) {
            this.m_sideActivityContainer.RemoveAllChildren();
            let log = sys.GetActivityLog();
            if ArraySize(log) == 0 {
                let empty = this.CreateText("No activity yet this session — upload a photo to start!", 24, new HDRColor(0.72, 0.76, 0.86, 1.0));
                empty.Reparent(this.m_sideActivityContainer);
            } else {
                for item in log {
                    let line = this.CreateText(s"> \(item)", 22, new HDRColor(0.88, 0.94, 1.0, 1.0));
                    line.SetWrapping(true, 588.0);
                    line.Reparent(this.m_sideActivityContainer);
                }
            }
        }
    }

    // ========================================================================
    // SECTION: LoginTab.reds
    // ========================================================================


    private func BuildLoginScreen(root: ref<inkCompoundWidget>) -> Void {
        let loginCol = new inkVerticalPanel();
        loginCol.SetName(n"LoginPanel");
        loginCol.SetAnchor(inkEAnchor.Fill);
        loginCol.SetMargin(new inkMargin(70.0, 40.0, 70.0, 40.0));
        loginCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 22.0));
        loginCol.Reparent(root);
        this.m_loginPanel = loginCol;

        let title = this.CreateText("ONLY CYBERSKANKS  —  CREATOR LOGIN", 70, new HDRColor(1.0, 0.25, 0.66, 1.0));
        title.Reparent(loginCol);

        let subtitle = this.CreateText(
            "NETdir://onlycyberskanks.net  |  Upload your Account Holder photo and sign in as V",
            34,
            new HDRColor(0.40, 0.95, 1.0, 1.0)
        );
        subtitle.Reparent(loginCol);
        this.m_loginSubtitleText = subtitle;

        let bodyRow = new inkHorizontalPanel();
        bodyRow.SetName(n"LoginBodyRow");
        bodyRow.SetChildMargin(new inkMargin(0.0, 0.0, 56.0, 0.0));
        bodyRow.Reparent(loginCol);

        // Left: Account Holder Profile Photo Picker
        let photoCol = new inkVerticalPanel();
        photoCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 18.0));
        photoCol.Reparent(bodyRow);

        let photoHeader = this.CreateText("1. ACCOUNT HOLDER PHOTO", 38, new HDRColor(1.0, 0.88, 0.35, 1.0));
        photoHeader.Reparent(photoCol);
        this.m_loginPhotoHeader = photoHeader;

        let previewOuter = new inkCanvas();
        previewOuter.SetName(n"LoginPhotoFrame");
        previewOuter.SetSize(new Vector2(1060.0, 596.0));
        previewOuter.Reparent(photoCol);

        let previewBorder = new inkRectangle();
        previewBorder.SetAnchor(inkEAnchor.Fill);
        previewBorder.SetTintColor(new HDRColor(0.95, 0.20, 0.58, 1.0));
        previewBorder.Reparent(previewOuter);

        let previewInner = new inkCanvas();
        previewInner.SetAnchor(inkEAnchor.Fill);
        previewInner.SetMargin(new inkMargin(6.0, 6.0, 6.0, 6.0));
        previewInner.Reparent(previewOuter);

        let previewBg = new inkRectangle();
        previewBg.SetAnchor(inkEAnchor.Fill);
        previewBg.SetTintColor(new HDRColor(0.05, 0.03, 0.09, 1.0));
        previewBg.Reparent(previewInner);

        let previewImg = new inkImage();
        previewImg.SetName(n"LoginPreviewImage");
        previewImg.SetAnchor(inkEAnchor.Fill);
        previewImg.SetFitToContent(false);
        previewImg.SetVisible(false);
        previewImg.Reparent(previewInner);
        this.m_loginPreviewImage = previewImg;

        let placeholder = this.CreateText("Scanning Pictures\\Cyberpunk 2077...", 32, new HDRColor(0.85, 0.85, 0.92, 1.0));
        placeholder.SetAnchor(inkEAnchor.Centered);
        placeholder.SetAnchorPoint(new Vector2(0.5, 0.5));
        placeholder.Reparent(previewInner);
        this.m_loginPreviewPlaceholder = placeholder;

        let photoTitle = this.CreateText("Loading Photo Mode Gallery...", 32, new HDRColor(1.0, 1.0, 1.0, 1.0));
        photoTitle.Reparent(photoCol);
        this.m_loginPhotoTitleText = photoTitle;

        let photoNavRow = new inkHorizontalPanel();
        photoNavRow.SetChildMargin(new inkMargin(0.0, 0.0, 18.0, 0.0));
        photoNavRow.Reparent(photoCol);
        this.m_loginPhotoNavRow = photoNavRow;

        let prevProfileBtn = this.CreateButton("< Prev Photo", n"OnLoginPrevPhoto", new HDRColor(0.22, 0.22, 0.34, 1.0), 270.0);
        prevProfileBtn.Reparent(photoNavRow);

        let nextProfileBtn = this.CreateButton("Next Photo >", n"OnLoginNextPhoto", new HDRColor(0.22, 0.22, 0.34, 1.0), 270.0);
        nextProfileBtn.Reparent(photoNavRow);

        let refreshProfileBtn = this.CreateButton("Refresh", n"OnRefreshGallery", new HDRColor(0.14, 0.34, 0.50, 1.0), 230.0);
        refreshProfileBtn.Reparent(photoNavRow);

        // Right: Credentials Form
        let formCol = new inkVerticalPanel();
        formCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 22.0));
        formCol.Reparent(bodyRow);

        let credHeader = this.CreateText("2. CREATOR CREDENTIALS", 38, new HDRColor(0.40, 0.95, 1.0, 1.0));
        credHeader.Reparent(formCol);

        let userLabel = this.CreateText("USERNAME", 30, new HDRColor(0.85, 0.88, 0.95, 1.0));
        userLabel.Reparent(formCol);

        let userBox = new inkCanvas();
        userBox.SetSize(new Vector2(720.0, 82.0));
        userBox.Reparent(formCol);

        let userBorder = new inkRectangle();
        userBorder.SetAnchor(inkEAnchor.Fill);
        userBorder.SetTintColor(new HDRColor(0.35, 0.88, 0.98, 1.0));
        userBorder.Reparent(userBox);

        let userFill = new inkRectangle();
        userFill.SetAnchor(inkEAnchor.Fill);
        userFill.SetMargin(new inkMargin(4.0, 4.0, 4.0, 4.0));
        userFill.SetTintColor(new HDRColor(0.12, 0.09, 0.20, 1.0));
        userFill.Reparent(userBox);

        let userValue = this.CreateText("V", 42, new HDRColor(1.0, 1.0, 1.0, 1.0));
        userValue.SetAnchor(inkEAnchor.CenterLeft);
        userValue.SetAnchorPoint(new Vector2(0.0, 0.5));
        userValue.SetMargin(new inkMargin(28.0, 0.0, 0.0, 0.0));
        userValue.Reparent(userBox);

        let passLabel = this.CreateText("PASSWORD (CLICK BOX OR BUTTON TO ENTER)", 30, new HDRColor(0.85, 0.88, 0.95, 1.0));
        passLabel.Reparent(formCol);

        let passBox = new inkCanvas();
        passBox.SetSize(new Vector2(720.0, 82.0));
        passBox.SetInteractive(true);
        passBox.RegisterToCallback(n"OnRelease", this, n"OnEnterFakePassword");
        passBox.Reparent(formCol);

        let passBorder = new inkRectangle();
        passBorder.SetAnchor(inkEAnchor.Fill);
        passBorder.SetTintColor(new HDRColor(0.95, 0.20, 0.58, 1.0));
        passBorder.Reparent(passBox);

        let passFill = new inkRectangle();
        passFill.SetAnchor(inkEAnchor.Fill);
        passFill.SetMargin(new inkMargin(4.0, 4.0, 4.0, 4.0));
        passFill.SetTintColor(new HDRColor(0.12, 0.09, 0.20, 1.0));
        passFill.Reparent(passBox);

        let passValue = this.CreateText("[ Click here to enter password ]", 34, new HDRColor(0.75, 0.78, 0.88, 1.0));
        passValue.SetAnchor(inkEAnchor.CenterLeft);
        passValue.SetAnchorPoint(new Vector2(0.0, 0.5));
        passValue.SetMargin(new inkMargin(28.0, 0.0, 0.0, 0.0));
        passValue.Reparent(passBox);
        this.m_loginPasswordText = passValue;

        let loginBtnRow = new inkHorizontalPanel();
        loginBtnRow.SetChildMargin(new inkMargin(0.0, 0.0, 22.0, 0.0));
        loginBtnRow.Reparent(formCol);

        let typePassBtn = this.CreateButton("ENTER PASSWORD", n"OnEnterFakePassword", new HDRColor(0.32, 0.16, 0.50, 1.0), 340.0);
        typePassBtn.Reparent(loginBtnRow);

        let submitBtn = new inkCanvas();
        submitBtn.SetSize(new Vector2(360.0, 68.0));
        submitBtn.SetInteractive(true);
        submitBtn.RegisterToCallback(n"OnRelease", this, n"OnCompleteLogin");

        let submitBg = new inkRectangle();
        submitBg.SetAnchor(inkEAnchor.Fill);
        submitBg.SetTintColor(new HDRColor(0.62, 0.08, 0.36, 1.0));
        submitBg.Reparent(submitBtn);

        let submitTxt = this.CreateText("SIGN IN AS V", 32, new HDRColor(1.0, 1.0, 1.0, 1.0));
        submitTxt.SetAnchor(inkEAnchor.Centered);
        submitTxt.SetAnchorPoint(new Vector2(0.5, 0.5));
        submitTxt.Reparent(submitBtn);
        this.m_loginSubmitLabel = submitTxt;

        submitBtn.Reparent(loginBtnRow);

        let loginStatus = this.CreateText(
            "Select a Photo Mode capture of V, click ENTER PASSWORD, then SIGN IN.",
            32,
            new HDRColor(0.95, 0.95, 1.0, 1.0)
        );
        loginStatus.Reparent(loginCol);
        this.m_loginStatusText = loginStatus;
    }

    // ========================================================================
    // DASHBOARD SHELL (HEADER + 4 NAVIGATION TABS + 4 PAGES)
    // ========================================================================

    protected cb func OnLoginPrevPhoto(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_gallery) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if IsDefined(sys) && sys.HasAccount() && sys.GetProfilePhotoHash() != 0u {
                return true;
            }
            let count = this.m_gallery.GetShotCount();
            if count > 0 {
                this.m_loginPhotoIndex = (this.m_loginPhotoIndex - 1 + count) % count;
                this.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnLoginNextPhoto(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_gallery) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if IsDefined(sys) && sys.HasAccount() && sys.GetProfilePhotoHash() != 0u {
                return true;
            }
            let count = this.m_gallery.GetShotCount();
            if count > 0 {
                this.m_loginPhotoIndex = (this.m_loginPhotoIndex + 1) % count;
                this.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnEnterFakePassword(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.m_passwordEntered = true;
            if IsDefined(this.m_loginPasswordText) {
                this.m_loginPasswordText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                this.m_loginPasswordText.SetText("* * * * * * * * * * * *");
            }
            if IsDefined(this.m_loginStatusText) {
                this.m_loginStatusText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                this.m_loginStatusText.SetText("Password entered  —  Neural Key verified for V. Click SIGN IN to continue.");
            }
        }
        return true;
    }

    protected cb func OnCompleteLogin(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            if !this.m_passwordEntered {
                this.m_passwordEntered = true;
                if IsDefined(this.m_loginPasswordText) {
                    this.m_loginPasswordText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                    this.m_loginPasswordText.SetText("* * * * * * * * * * * *");
                }
            }

            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            let shot = IsDefined(this.m_gallery) ? this.m_gallery.GetShot(this.m_loginPhotoIndex) : null;
            let profileHash: Uint32 = IsDefined(shot) ? shot.pathHash : 0u;

            if IsDefined(sys) {
                sys.CompleteLogin(profileHash);
            }

            this.m_isLoggedIn = true;
            this.m_activeTab = 0;
            this.m_hasLoadedUploadPreview = false;
            this.m_lastUploadPreviewHash = 0u;
            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnLogout(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.m_isLoggedIn = false;
            this.m_passwordEntered = false;
            this.m_hasLoadedLoginPreview = false;
            this.m_lastLoginPreviewHash = 0u;

            if IsDefined(this.m_loginPasswordText) {
                this.m_loginPasswordText.SetTintColor(new HDRColor(0.75, 0.78, 0.88, 1.0));
                this.m_loginPasswordText.SetText("[ Click here to enter password ]");
            }
            if IsDefined(this.m_loginStatusText) {
                this.m_loginStatusText.SetTintColor(new HDRColor(0.95, 0.95, 1.0, 1.0));
                this.m_loginStatusText.SetText("Signed out. Enter your password to sign back in as V.");
            }

            this.RefreshUI();
        }
        return true;
    }

    // ========================================================================
    // UPLOAD & GALLERY CALLBACKS
    // ========================================================================

    private func RefreshLoginScreen(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        let returning = sys.HasAccount();
        let hasLockedProfile = returning && sys.GetProfilePhotoHash() != 0u;

        if IsDefined(this.m_loginPhotoNavRow) {
            this.m_loginPhotoNavRow.SetVisible(!hasLockedProfile);
        }
        if IsDefined(this.m_loginPhotoHeader) {
            this.m_loginPhotoHeader.SetText(hasLockedProfile ? "ACCOUNT HOLDER: V" : "1. ACCOUNT HOLDER PHOTO");
        }
        let loginRank = sys.GetCurrentRank();
        if IsDefined(this.m_loginSubtitleText) {
            if returning {
                this.m_loginSubtitleText.SetText(
                    s"Welcome back, V!  |  Current Rank: \(loginRank.badge) \(loginRank.title)  (\(sys.GetSubscribers()) subs)"
                );
            } else {
                this.m_loginSubtitleText.SetText(
                    "NETdir://onlycyberskanks.net  |  Upload your Account Holder photo and sign in as V"
                );
            }
        }
        if IsDefined(this.m_loginStatusText) && hasLockedProfile && !this.m_passwordEntered {
            this.m_loginStatusText.SetText("Click ENTER PASSWORD, then SIGN IN AS V to continue.");
        }
        if IsDefined(this.m_loginSubmitLabel) {
            this.m_loginSubmitLabel.SetText(returning ? "SIGN IN AS V" : "CREATE ACCOUNT");
        }

        let count = IsDefined(this.m_gallery) ? this.m_gallery.GetShotCount() : 0;
        let isLoading = IsDefined(this.m_gallery) && this.m_gallery.IsLoading();

        if isLoading && count == 0 {
            if IsDefined(this.m_loginPreviewImage) {
                this.m_loginPreviewImage.SetVisible(false);
            }
            if IsDefined(this.m_loginPreviewPlaceholder) {
                this.m_loginPreviewPlaceholder.SetVisible(true);
                this.m_loginPreviewPlaceholder.SetText("Scanning Pictures\\Cyberpunk 2077...");
            }
            if IsDefined(this.m_loginPhotoTitleText) {
                this.m_loginPhotoTitleText.SetText("Loading Photo Mode Gallery...");
            }
            return;
        }

        if count == 0 {
            if IsDefined(this.m_loginPreviewImage) {
                this.m_loginPreviewImage.SetVisible(false);
            }
            if IsDefined(this.m_loginPreviewPlaceholder) {
                this.m_loginPreviewPlaceholder.SetVisible(true);
                this.m_loginPreviewPlaceholder.SetText("No Photo Mode shots found");
            }
            if IsDefined(this.m_loginPhotoTitleText) {
                this.m_loginPhotoTitleText.SetText("Snap a selfie in Photo Mode (N), then hit Refresh (or Sign In anyway).");
            }
            return;
        }

        if hasLockedProfile {
            let savedIdx = this.m_gallery.FindShotIndexByHash(sys.GetProfilePhotoHash());
            if savedIdx >= 0 {
                this.m_loginPhotoIndex = savedIdx;
            }
        }

        let shot = this.m_gallery.GetShot(this.m_loginPhotoIndex);
        if !IsDefined(shot) {
            return;
        }

        if IsDefined(this.m_loginPreviewPlaceholder) {
            this.m_loginPreviewPlaceholder.SetVisible(false);
        }
        if IsDefined(this.m_loginPreviewImage) {
            this.m_loginPreviewImage.SetVisible(true);
            if !this.m_hasLoadedLoginPreview || this.m_lastLoginPreviewHash != shot.pathHash {
                this.m_gallery.LoadPreview(this.m_loginPreviewImage, shot);
                this.m_lastLoginPreviewHash = shot.pathHash;
                this.m_hasLoadedLoginPreview = true;
            }
        }

        if IsDefined(this.m_loginPhotoTitleText) {
            if hasLockedProfile {
                this.m_loginPhotoTitleText.SetText(s"Verified Profile Photo: \(shot.displayTitle)");
            } else {
                this.m_loginPhotoTitleText.SetText(
                    s"Profile Photo [\(this.m_loginPhotoIndex + 1)/\(count)]: \(shot.displayTitle)"
                );
            }
        }
    }


    // ========================================================================
    // SECTION: UploadTab.reds
    // ========================================================================


    private func BuildUploadPage(parent: ref<inkVerticalPanel>) -> Void {
        let page = new inkVerticalPanel();
        page.SetName(n"UploadPage");
        page.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 16.0));
        page.Reparent(parent);
        this.m_uploadPage = page;

        let sectionHeader = this.CreateText("UPLOAD NEW PHOTO  (ONLY UN-UPLOADED CAPTURES SHOWN)", 34, new HDRColor(1.0, 0.88, 0.35, 1.0));
        sectionHeader.Reparent(page);

        let collabBanner = this.CreateText("", 26, new HDRColor(1.0, 0.35, 0.78, 1.0));
        collabBanner.SetWrapping(true, 1650.0);
        collabBanner.SetVisible(false);
        collabBanner.Reparent(page);
        this.m_uploadCollabText = collabBanner;

        let whaleReqBanner = this.CreateText("", 25, new HDRColor(1.0, 0.85, 0.28, 1.0));
        whaleReqBanner.SetWrapping(true, 1650.0);
        whaleReqBanner.SetVisible(false);
        whaleReqBanner.Reparent(page);
        this.m_uploadWhaleReqText = whaleReqBanner;

        let browserRow = new inkHorizontalPanel();
        browserRow.SetName(n"UploadBrowserRow");
        browserRow.SetChildMargin(new inkMargin(0.0, 0.0, 28.0, 0.0));
        browserRow.Reparent(page);

        // Left: Large 16:9 Live Preview (840x472)
        let previewOuter = new inkCanvas();
        previewOuter.SetName(n"UploadPreviewFrame");
        previewOuter.SetSize(new Vector2(840.0, 472.0));
        previewOuter.Reparent(browserRow);

        let previewBorder = new inkRectangle();
        previewBorder.SetAnchor(inkEAnchor.Fill);
        previewBorder.SetTintColor(new HDRColor(0.95, 0.20, 0.58, 1.0));
        previewBorder.Reparent(previewOuter);

        let previewInner = new inkCanvas();
        previewInner.SetAnchor(inkEAnchor.Fill);
        previewInner.SetMargin(new inkMargin(6.0, 6.0, 6.0, 6.0));
        previewInner.Reparent(previewOuter);

        let previewBg = new inkRectangle();
        previewBg.SetAnchor(inkEAnchor.Fill);
        previewBg.SetTintColor(new HDRColor(0.05, 0.03, 0.09, 1.0));
        previewBg.Reparent(previewInner);

        let previewImg = new inkImage();
        previewImg.SetName(n"UploadPreviewImage");
        previewImg.SetAnchor(inkEAnchor.Fill);
        previewImg.SetFitToContent(false);
        previewImg.SetVisible(false);
        previewImg.Reparent(previewInner);
        this.m_uploadPreviewImage = previewImg;

        let placeholder = this.CreateText("Scanning Pictures\\Cyberpunk 2077...", 32, new HDRColor(0.85, 0.85, 0.92, 1.0));
        placeholder.SetAnchor(inkEAnchor.Centered);
        placeholder.SetAnchorPoint(new Vector2(0.5, 0.5));
        placeholder.Reparent(previewInner);
        this.m_uploadPreviewPlaceholder = placeholder;

        // Right: Selected Unused Photo Details + Upload Controls
        let detailsCol = new inkVerticalPanel();
        detailsCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 14.0));
        detailsCol.Reparent(browserRow);

        // Fixed-height text slots so varying title/caption lengths never shift the buttons below
        let titleSlot = new inkCanvas();
        titleSlot.SetSize(new Vector2(810.0, 92.0));
        titleSlot.Reparent(detailsCol);

        let selectedTitle = this.CreateText("Unused Photo Mode Captures", 34, new HDRColor(1.0, 0.88, 0.35, 1.0));
        selectedTitle.SetAnchor(inkEAnchor.TopLeft);
        selectedTitle.SetWrapping(true, 810.0);
        selectedTitle.Reparent(titleSlot);
        this.m_uploadTitleText = selectedTitle;

        let badgeSlot = new inkCanvas();
        badgeSlot.SetSize(new Vector2(810.0, 42.0));
        badgeSlot.Reparent(detailsCol);

        let selectedBadge = this.CreateText("", 29, new HDRColor(0.30, 0.98, 0.65, 1.0));
        selectedBadge.SetAnchor(inkEAnchor.TopLeft);
        selectedBadge.SetWrapping(true, 810.0);
        selectedBadge.Reparent(badgeSlot);
        this.m_uploadBadgeText = selectedBadge;

        let captionSlot = new inkCanvas();
        captionSlot.SetSize(new Vector2(810.0, 88.0));
        captionSlot.Reparent(detailsCol);

        let selectedCaption = this.CreateText("", 29, new HDRColor(1.0, 1.0, 1.0, 1.0));
        selectedCaption.SetAnchor(inkEAnchor.TopLeft);
        selectedCaption.SetWrapping(true, 810.0);
        selectedCaption.Reparent(captionSlot);
        this.m_uploadCaptionText = selectedCaption;

        let navRow = new inkHorizontalPanel();
        navRow.SetChildMargin(new inkMargin(0.0, 0.0, 12.0, 0.0));
        navRow.Reparent(detailsCol);

        let prevBtn = this.CreateButton("< Prev", n"OnPrevUpload", new HDRColor(0.22, 0.22, 0.34, 1.0), 170.0);
        prevBtn.Reparent(navRow);

        let nextBtn = this.CreateButton("Next >", n"OnNextUpload", new HDRColor(0.22, 0.22, 0.34, 1.0), 170.0);
        nextBtn.Reparent(navRow);

        let refreshBtn = this.CreateButton("Refresh", n"OnRefreshGallery", new HDRColor(0.14, 0.34, 0.50, 1.0), 180.0);
        refreshBtn.Reparent(navRow);

        let captionBtn = this.CreateButton("Vibe / Caption", n"OnRerollCaption", new HDRColor(0.32, 0.16, 0.50, 1.0), 235.0);
        captionBtn.Reparent(navRow);

        let actionsRow = new inkHorizontalPanel();
        actionsRow.SetChildMargin(new inkMargin(0.0, 0.0, 10.0, 0.0));
        actionsRow.Reparent(detailsCol);

        let uploadBtn = this.CreateButton("UPLOAD PHOTO", n"OnUploadPhoto", new HDRColor(0.62, 0.08, 0.36, 1.0), 235.0);
        uploadBtn.Reparent(actionsRow);

        let feedToggleBtn = this.CreateTabButton("FEED: SFW", n"OnToggleUploadFeed", 195.0);
        this.m_uploadFeedBtnBg = feedToggleBtn.GetWidget(n"Bg") as inkRectangle;
        this.m_uploadFeedBtnLabel = feedToggleBtn.GetWidget(n"Label") as inkText;
        feedToggleBtn.Reparent(actionsRow);

        let viewGalleryBtn = this.CreateButton("GALLERY", n"OnTabGallery", new HDRColor(0.16, 0.30, 0.48, 1.0), 165.0);
        viewGalleryBtn.Reparent(actionsRow);

        let uploadBrightBtn = this.CreateButton("BRIGHT: 100%", n"OnCycleBrightness", new HDRColor(0.38, 0.28, 0.08, 1.0), 205.0);
        this.m_uploadBrightnessLabel = uploadBrightBtn.GetWidget(n"Label") as inkText;
        uploadBrightBtn.Reparent(actionsRow);

        // Promo Boosters Section (reinvest eddies to beat rising rivals)
        let promoHeader = this.CreateText("PROMO BOOSTERS  (INVEST EDDIES TO CLIMB)", 28, new HDRColor(1.0, 0.88, 0.35, 1.0));
        promoHeader.SetMargin(new inkMargin(0.0, 12.0, 0.0, 0.0));
        promoHeader.Reparent(detailsCol);

        let promoStatus = this.CreateText("Active Boosters: None", 24, new HDRColor(0.84, 0.94, 1.0, 1.0));
        promoStatus.SetWrapping(true, 810.0);
        promoStatus.Reparent(detailsCol);
        this.m_promoStatusText = promoStatus;

        let promoRow = new inkHorizontalPanel();
        promoRow.SetChildMargin(new inkMargin(0.0, 0.0, 12.0, 0.0));
        promoRow.Reparent(detailsCol);

        let adBtn = this.CreateButton("AD (€$150)", n"OnBuyJigJigAd", new HDRColor(0.24, 0.16, 0.48, 1.0), 235.0);
        adBtn.Reparent(promoRow);

        let whaleBtn = this.CreateButton("WHALE (€$350)", n"OnBuyCorpoFeature", new HDRColor(0.46, 0.30, 0.06, 1.0), 260.0);
        whaleBtn.Reparent(promoRow);

        let viralBtn = this.CreateButton("VIRAL (€$750)", n"OnBuyViralPush", new HDRColor(0.08, 0.42, 0.32, 1.0), 260.0);
        viralBtn.Reparent(promoRow);

        let promoHint = this.CreateText("+50% Subs Next Upload   |   Guaranteed Whale Tip   |   Viral Sub Burst Next Upload", 24, new HDRColor(0.76, 0.80, 0.90, 1.0));
        promoHint.SetWrapping(true, 810.0);
        promoHint.Reparent(detailsCol);

        let statusText = this.CreateText("Pick an unused Photo Mode capture and click UPLOAD PHOTO. Uploaded shots move to your Gallery.", 30, new HDRColor(0.95, 0.95, 1.0, 1.0));
        statusText.SetWrapping(true, 1650.0);
        statusText.Reparent(page);
        this.m_statusText = statusText;
    }

    // ------------------------------------------------------------------------
    // PAGE 2: GALLERY (PUBLISHED PORTFOLIO OF UPLOADED PHOTOS & COMMENTS)
    // ------------------------------------------------------------------------

    private func EnsureShotListsCached(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        if !this.m_shotListsDirty {
            return;
        }
        ArrayClear(this.m_cachedUnused);
        ArrayClear(this.m_cachedPublished);
        if !IsDefined(this.m_gallery) || !IsDefined(sys) {
            return;
        }
        let all = this.m_gallery.GetShots();
        for shot in all {
            if IsDefined(shot) {
                if sys.HasUploadedShot(shot.pathHash) {
                    ArrayPush(this.m_cachedPublished, shot);
                } else {
                    ArrayPush(this.m_cachedUnused, shot);
                }
            }
        }
        this.m_shotListsDirty = false;
    }

    private func CollectUnusedShots(sys: ref<OnlyCyberSkanksSystem>) -> array<ref<PhotoModeShot>> {
        this.EnsureShotListsCached(sys);
        return this.m_cachedUnused;
    }

    protected cb func OnPrevUpload(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            let unused = this.CollectUnusedShots(sys);
            let count = ArraySize(unused);
            if count > 0 {
                this.m_uploadIndex = (this.m_uploadIndex - 1 + count) % count;
                this.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnNextUpload(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            let unused = this.CollectUnusedShots(sys);
            let count = ArraySize(unused);
            if count > 0 {
                this.m_uploadIndex = (this.m_uploadIndex + 1) % count;
                this.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnRefreshGallery(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_gallery) {
            if this.m_gallery.RequestScreenshots() {
                if IsDefined(this.m_statusText) {
                    this.m_statusText.SetText("Refreshing Pictures\\Cyberpunk 2077...");
                }
                if IsDefined(this.m_loginStatusText) {
                    this.m_loginStatusText.SetText("Refreshing Pictures\\Cyberpunk 2077...");
                }
                this.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnRerollCaption(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            let unused = this.CollectUnusedShots(sys);
            if this.m_uploadIndex >= 0 && this.m_uploadIndex < ArraySize(unused) {
                let shot = unused[this.m_uploadIndex];
                shot.isNSFW = this.m_uploadIsNSFW;
                shot.vibeIndex = (shot.vibeIndex + 1) % CommentPool.GetVibeCount();
                shot.caption = CommentPool.GetVibeCaptionForFeed(shot.vibeIndex, shot.isNSFW, this.m_uploadIndex + RandRange(1, 50));
                this.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnToggleUploadFeed(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.m_uploadIsNSFW = !this.m_uploadIsNSFW;
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            let unused = this.CollectUnusedShots(sys);
            if this.m_uploadIndex >= 0 && this.m_uploadIndex < ArraySize(unused) {
                let shot = unused[this.m_uploadIndex];
                shot.isNSFW = this.m_uploadIsNSFW;
                shot.caption = CommentPool.GetVibeCaptionForFeed(shot.vibeIndex, shot.isNSFW, shot.screenshotIndex + RandRange(1, 50));
            }
            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnUploadPhoto(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if !IsDefined(sys) {
                return true;
            }

            let unused = this.CollectUnusedShots(sys);
            if ArraySize(unused) == 0 {
                if IsDefined(this.m_statusText) {
                    this.m_statusText.SetTintColor(new HDRColor(0.95, 0.60, 0.25, 1.0));
                    this.m_statusText.SetText("No unused Photo Mode captures left! Take a new photo in Photo Mode (N) and hit Refresh.");
                }
                return true;
            }

            if this.m_uploadIndex >= ArraySize(unused) {
                this.m_uploadIndex = 0;
            }

            let shot = unused[this.m_uploadIndex];
            if NotEquals(shot.isNSFW, this.m_uploadIsNSFW) {
                shot.isNSFW = this.m_uploadIsNSFW;
                shot.caption = CommentPool.GetVibeCaptionForFeed(shot.vibeIndex, shot.isNSFW, shot.screenshotIndex);
            }
            let post = sys.UploadPhotoModeShot(shot);

            // Invalidate cached unused/published lists and force preview reload
            this.m_shotListsDirty = true;
            this.m_hasLoadedUploadPreview = false;
            this.m_lastUploadPreviewHash = 0u;
            this.m_hasLoadedPublishedPreview = false;
            this.m_lastPublishedPreviewHash = 0u;
            this.m_galleryFilter = 0;

            // Point Gallery directly at the newly published photo
            let publishedAfter = this.CollectPublishedShots(sys);
            let pIdx: Int32 = 0;
            while pIdx < ArraySize(publishedAfter) {
                if publishedAfter[pIdx].pathHash == shot.pathHash {
                    this.m_publishedIndex = pIdx;
                    break;
                }
                pIdx += 1;
            }

            if IsDefined(this.m_statusText) {
                let milestone = sys.GetLastMilestoneBanner();
                if StrLen(milestone) > 0 {
                    this.m_statusText.SetTintColor(new HDRColor(1.0, 0.88, 0.30, 1.0));
                    this.m_statusText.SetText(
                        s"\(milestone)  |  Uploaded '\(post.photoTitle)' for €$\(post.earnings) (Moved to Gallery)"
                    );
                } else {
                    this.m_statusText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                    this.m_statusText.SetText(
                        s"Uploaded '\(post.photoTitle)' for €$\(post.earnings) (+€$150 Original Bonus)! Moved to Gallery."
                    );
                }
            }

            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnBuyJigJigAd(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if IsDefined(sys) {
                let msg = "";
                let ok = sys.BuyJigJigAd(msg);
                if IsDefined(this.m_statusText) {
                    this.m_statusText.SetTintColor(ok ? new HDRColor(0.30, 0.98, 0.65, 1.0) : new HDRColor(0.95, 0.55, 0.25, 1.0));
                    this.m_statusText.SetText(msg);
                }
                this.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnBuyCorpoFeature(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if IsDefined(sys) {
                let msg = "";
                let ok = sys.BuyCorpoFeature(msg);
                if IsDefined(this.m_statusText) {
                    this.m_statusText.SetTintColor(ok ? new HDRColor(1.0, 0.88, 0.30, 1.0) : new HDRColor(0.95, 0.55, 0.25, 1.0));
                    this.m_statusText.SetText(msg);
                }
                this.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnBuyViralPush(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if IsDefined(sys) {
                let msg = "";
                let ok = sys.BuyViralPush(msg);
                if IsDefined(this.m_statusText) {
                    this.m_statusText.SetTintColor(ok ? new HDRColor(0.30, 0.98, 0.65, 1.0) : new HDRColor(0.95, 0.55, 0.25, 1.0));
                    this.m_statusText.SetText(msg);
                }
                this.RefreshUI();
            }
        }
        return true;
    }

    private func RefreshUploadPage(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        if IsDefined(this.m_uploadCollabText) {
            let collab: RivalCollabInfo;
            if sys.GetActiveCollab(collab) {
                let reqVibe = CommentPool.GetVibeName(collab.requiredVibeIndex);
                this.m_uploadCollabText.SetVisible(true);
                this.m_uploadCollabText.SetText(
                    s"RIVAL COLLAB DM from @\(collab.handle): \"\(collab.dmPrompt)\"  ->  Set Vibe to [\(reqVibe)] & upload for +€$\(collab.bonusEddies) & +\(collab.bonusSubs) subs!"
                );
            } else {
                this.m_uploadCollabText.SetVisible(false);
            }
        }

        if IsDefined(this.m_uploadWhaleReqText) {
            let whaleReq: WhaleSpicyRequest;
            if sys.GetActiveWhaleSpicyRequest(whaleReq) {
                let wVibe = CommentPool.GetVibeName(whaleReq.requiredVibeIndex);
                let wCash = OCSSettings.ScaleEddies(this.m_game, whaleReq.bonusEddies);
                this.m_uploadWhaleReqText.SetVisible(true);
                this.m_uploadWhaleReqText.SetText(
                    s"WHALE SPICY DM from @\(whaleReq.whaleHandle): \"\(whaleReq.dmPrompt)\"  ->  Set [FEED: NSFW] + Vibe [\(wVibe)] for +€$\(wCash)!"
                );
            } else {
                this.m_uploadWhaleReqText.SetVisible(false);
            }
        }

        if IsDefined(this.m_uploadFeedBtnBg) {
            this.m_uploadFeedBtnBg.SetTintColor(
                this.m_uploadIsNSFW
                    ? new HDRColor(0.72, 0.10, 0.42, 1.0)
                    : new HDRColor(0.10, 0.44, 0.56, 1.0)
            );
        }
        if IsDefined(this.m_uploadFeedBtnLabel) {
            this.m_uploadFeedBtnLabel.SetText(this.m_uploadIsNSFW ? "FEED: NSFW" : "FEED: SFW");
        }

        if IsDefined(this.m_promoStatusText) {
            let subActive = sys.HasPromoSubBoost();
            let whaleActive = sys.HasPromoWhaleBoost();
            let viralActive = sys.HasPromoViralBoost();
            let activeParts = "";
            if subActive {
                activeParts += "[JIG-JIG AD +50% SUBS]";
            }
            if whaleActive {
                if StrLen(activeParts) > 0 { activeParts += "  +  "; }
                activeParts += "[CORPO WHALE GUARANTEED]";
            }
            if viralActive {
                if StrLen(activeParts) > 0 { activeParts += "  +  "; }
                activeParts += "[VIRAL PUSH SUB BURST]";
            }
            if StrLen(activeParts) > 0 {
                let tint = (subActive || viralActive) ? new HDRColor(0.30, 0.98, 0.65, 1.0) : new HDRColor(1.0, 0.88, 0.30, 1.0);
                this.m_promoStatusText.SetTintColor(tint);
                this.m_promoStatusText.SetText(s"Active for Next Upload: \(activeParts)");
            } else {
                this.m_promoStatusText.SetTintColor(new HDRColor(0.76, 0.80, 0.90, 1.0));
                this.m_promoStatusText.SetText("Active for Next Upload: None — buy a booster below to power up your next drop!");
            }
        }

        let isLoading = IsDefined(this.m_gallery) && this.m_gallery.IsLoading();
        let totalCount = IsDefined(this.m_gallery) ? this.m_gallery.GetShotCount() : 0;

        if isLoading && totalCount == 0 {
            if IsDefined(this.m_uploadPreviewImage) {
                this.m_uploadPreviewImage.SetVisible(false);
            }
            if IsDefined(this.m_uploadPreviewPlaceholder) {
                this.m_uploadPreviewPlaceholder.SetVisible(true);
                this.m_uploadPreviewPlaceholder.SetText("Scanning Pictures\\Cyberpunk 2077...");
            }
            if IsDefined(this.m_uploadTitleText) {
                this.m_uploadTitleText.SetText("Loading Photo Mode Gallery...");
            }
            if IsDefined(this.m_uploadBadgeText) {
                this.m_uploadBadgeText.SetText("");
            }
            if IsDefined(this.m_uploadCaptionText) {
                this.m_uploadCaptionText.SetText("");
            }
            return;
        }

        let unused = this.CollectUnusedShots(sys);
        let unusedCount = ArraySize(unused);

        if unusedCount == 0 {
            if IsDefined(this.m_uploadPreviewImage) {
                this.m_uploadPreviewImage.SetVisible(false);
            }
            if IsDefined(this.m_uploadPreviewPlaceholder) {
                this.m_uploadPreviewPlaceholder.SetVisible(true);
                this.m_uploadPreviewPlaceholder.SetText(
                    totalCount > 0 ? "All captures already uploaded!" : "No Photo Mode shots found"
                );
            }
            if IsDefined(this.m_uploadTitleText) {
                this.m_uploadTitleText.SetText(
                    totalCount > 0 ? "All Captures Published to Gallery" : "No Captures in Pictures\\Cyberpunk 2077"
                );
            }
            if IsDefined(this.m_uploadBadgeText) {
                this.m_uploadBadgeText.SetTintColor(new HDRColor(0.95, 0.65, 0.25, 1.0));
                this.m_uploadBadgeText.SetText("Open Photo Mode (N), snap a fresh photo, then click Refresh.");
            }
            if IsDefined(this.m_uploadCaptionText) {
                this.m_uploadCaptionText.SetText("Check the GALLERY tab to view your published photos and comments.");
            }
            return;
        }

        if this.m_uploadIndex < 0 || this.m_uploadIndex >= unusedCount {
            this.m_uploadIndex = 0;
        }

        let shot = unused[this.m_uploadIndex];
        if !IsDefined(shot) {
            return;
        }
        // Automatically sync the focused photo's feed mode & swap its vibe caption to match SFW/NSFW
        if NotEquals(shot.isNSFW, this.m_uploadIsNSFW) {
            shot.isNSFW = this.m_uploadIsNSFW;
            shot.caption = CommentPool.GetVibeCaptionForFeed(shot.vibeIndex, shot.isNSFW, shot.screenshotIndex);
        }

        if IsDefined(this.m_uploadPreviewPlaceholder) {
            this.m_uploadPreviewPlaceholder.SetVisible(false);
        }
        if IsDefined(this.m_uploadPreviewImage) {
            this.m_uploadPreviewImage.SetVisible(true);
            if !this.m_hasLoadedUploadPreview || this.m_lastUploadPreviewHash != shot.pathHash {
                this.m_gallery.LoadPreview(this.m_uploadPreviewImage, shot);
                this.m_lastUploadPreviewHash = shot.pathHash;
                this.m_hasLoadedUploadPreview = true;
            }
            this.ApplyBrightnessToImage(this.m_uploadPreviewImage, this.m_uploadBrightnessLabel, shot.brightnessLevel);
        }

        if IsDefined(this.m_uploadTitleText) {
            this.m_uploadTitleText.SetText(
                s"Ready to Upload [\(this.m_uploadIndex + 1)/\(unusedCount)]: \(shot.displayTitle)"
            );
        }

        if IsDefined(this.m_uploadBadgeText) {
            if this.m_uploadIsNSFW {
                this.m_uploadBadgeText.SetTintColor(new HDRColor(1.0, 0.34, 0.72, 1.0));
                this.m_uploadBadgeText.SetText("[NSFW VIP VAULT]  +45% Cash & Whale Tips  |  -35% Subs");
            } else {
                this.m_uploadBadgeText.SetTintColor(new HDRColor(0.35, 0.94, 1.0, 1.0));
                this.m_uploadBadgeText.SetText("[SFW PUBLIC FEED]  +40% Subs (Viral Growth)  |  -35% Cash");
            }
        }

        if IsDefined(this.m_uploadCaptionText) {
            this.m_uploadCaptionText.SetText(s"Vibe [\(CommentPool.GetVibeName(shot.vibeIndex))]: \"\(shot.caption)\"");
        }
    }

    private func BuildWhaleRequestsPage(parent: ref<inkVerticalPanel>) -> Void {
        let page = new inkVerticalPanel();
        page.SetName(n"WhaleRequestPage");
        page.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 18.0));
        page.SetVisible(false);
        page.Reparent(parent);
        this.m_whaleRequestPage = page;

        let header = this.CreateText("WHALE SPICY REQUESTS", 38, new HDRColor(1.0, 0.85, 0.28, 1.0));
        header.Reparent(page);

        let intro = this.CreateText(
            "View active whale requests and keep a record of the ones you fulfill. Complete an active request with an original NSFW upload using its requested vibe.",
            27,
            new HDRColor(0.88, 0.91, 0.98, 1.0)
        );
        intro.SetWrapping(true, 1820.0);
        intro.Reparent(page);

        let activeHeader = this.CreateText("ACTIVE REQUEST", 32, new HDRColor(1.0, 0.35, 0.72, 1.0));
        activeHeader.SetMargin(new inkMargin(0.0, 10.0, 0.0, 0.0));
        activeHeader.Reparent(page);

        let activeText = this.CreateText("", 28, new HDRColor(1.0, 0.90, 0.48, 1.0));
        activeText.SetWrapping(true, 1820.0);
        activeText.Reparent(page);
        this.m_whaleRequestActiveText = activeText;

        let uploadBtn = this.CreateButton(
            "GO TO UPLOAD",
            n"OnWhaleRequestGoToUpload",
            new HDRColor(0.54, 0.10, 0.36, 1.0),
            250.0
        );
        uploadBtn.SetVisible(false);
        uploadBtn.Reparent(page);
        this.m_whaleRequestUploadBtn = uploadBtn;

        let historyHeader = this.CreateText("", 32, new HDRColor(0.40, 0.95, 1.0, 1.0));
        historyHeader.SetMargin(new inkMargin(0.0, 20.0, 0.0, 0.0));
        historyHeader.Reparent(page);
        this.m_whaleRequestHistoryHeader = historyHeader;

        let historyContainer = new inkVerticalPanel();
        historyContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 10.0));
        historyContainer.Reparent(page);
        this.m_whaleRequestHistoryContainer = historyContainer;
    }

    private func RefreshWhaleRequestsPage(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        let activeReq: WhaleSpicyRequest;
        let hasActiveRequest = sys.GetActiveWhaleSpicyRequest(activeReq);
        if IsDefined(this.m_whaleRequestActiveText) {
            if hasActiveRequest {
                let vibe = CommentPool.GetVibeName(activeReq.requiredVibeIndex);
                let reward = OCSSettings.ScaleEddies(this.m_game, activeReq.bonusEddies);
                this.m_whaleRequestActiveText.SetText(
                    s"@\(activeReq.whaleHandle) — \"\(activeReq.dmPrompt)\"  REQUIREMENT: FEED NSFW + [\(vibe)]  |  BONUS: +€$\(reward)"
                );
            } else {
                this.m_whaleRequestActiveText.SetText(
                    "No active whale request. Keep publishing original photos to attract a new request."
                );
            }
        }
        if IsDefined(this.m_whaleRequestUploadBtn) {
            this.m_whaleRequestUploadBtn.SetVisible(hasActiveRequest);
        }

        let historyCount = sys.GetWhaleSpicyRequestHistoryCount();
        if IsDefined(this.m_whaleRequestHistoryHeader) {
            this.m_whaleRequestHistoryHeader.SetText(
                s"COMPLETED REQUESTS — \(historyCount) RECORDED / \(sys.GetCompletedWhaleRequestsCount()) LIFETIME"
            );
        }
        if IsDefined(this.m_whaleRequestHistoryContainer) {
            this.m_whaleRequestHistoryContainer.RemoveAllChildren();
            let index: Int32 = historyCount - 1;
            while index >= 0 {
                let completedReq: WhaleSpicyRequest;
                let payout: Int32 = 0;
                let postId: Int32 = 0;
                if sys.GetCompletedWhaleSpicyRequest(index, completedReq, payout, postId) {
                    let vibe = CommentPool.GetVibeName(completedReq.requiredVibeIndex);
                    let entry = this.CreateText(
                        s"POST #\(postId)  |  @\(completedReq.whaleHandle)  |  \(vibe)  |  PAID +€$\(payout)",
                        27,
                        new HDRColor(0.88, 0.91, 0.98, 1.0)
                    );
                    entry.SetWrapping(true, 1820.0);
                    entry.Reparent(this.m_whaleRequestHistoryContainer);
                }
                index -= 1;
            }

            if historyCount == 0 {
                let emptyText = this.CreateText(
                    "No detailed request history yet. New completed requests will be saved here.",
                    26,
                    new HDRColor(0.72, 0.76, 0.86, 1.0)
                );
                emptyText.Reparent(this.m_whaleRequestHistoryContainer);
            }
        }
    }


    // ========================================================================
    // SECTION: GalleryTab.reds
    // ========================================================================


    private func BuildGalleryPage(parent: ref<inkVerticalPanel>) -> Void {
        let page = new inkVerticalPanel();
        page.SetName(n"GalleryPage");
        page.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 10.0));
        page.SetVisible(false);
        page.Reparent(parent);
        this.m_galleryPage = page;

        // Cinema Split Layout (Creator Sidebar hides on GALLERY; nav controls live in the right drawer so the photo gets full height)
        let galleryRow = new inkHorizontalPanel();
        galleryRow.SetChildMargin(new inkMargin(0.0, 0.0, 28.0, 0.0));
        galleryRow.Reparent(page);

        // LEFT: Massive Full-Height 16:9 Photo Frame (1760x990)
        let previewOuter = new inkCanvas();
        previewOuter.SetName(n"PublishedPreviewFrame");
        previewOuter.SetSize(new Vector2(1760.0, 990.0));
        previewOuter.SetInteractive(true);
        previewOuter.RegisterToCallback(n"OnAxis", this, n"OnGalleryScroll");
        previewOuter.Reparent(galleryRow);

        let previewBorder = new inkRectangle();
        previewBorder.SetAnchor(inkEAnchor.Fill);
        previewBorder.SetTintColor(new HDRColor(0.35, 0.90, 1.0, 1.0));
        previewBorder.Reparent(previewOuter);

        let previewInner = new inkCanvas();
        previewInner.SetAnchor(inkEAnchor.Fill);
        previewInner.SetMargin(new inkMargin(5.0, 5.0, 5.0, 5.0));
        previewInner.Reparent(previewOuter);

        let previewBg = new inkRectangle();
        previewBg.SetAnchor(inkEAnchor.Fill);
        previewBg.SetTintColor(new HDRColor(0.04, 0.02, 0.08, 1.0));
        previewBg.Reparent(previewInner);

        let previewImg = new inkImage();
        previewImg.SetName(n"PublishedPreviewImage");
        previewImg.SetAnchor(inkEAnchor.Fill);
        previewImg.SetFitToContent(false);
        previewImg.SetVisible(false);
        previewImg.Reparent(previewInner);
        this.m_publishedPreviewImage = previewImg;

        let placeholder = this.CreateText("No published photos yet.", 40, new HDRColor(0.85, 0.85, 0.92, 1.0));
        placeholder.SetAnchor(inkEAnchor.Centered);
        placeholder.SetAnchorPoint(new Vector2(0.5, 0.5));
        placeholder.Reparent(previewInner);
        this.m_publishedPreviewPlaceholder = placeholder;

        // RIGHT: Framed Controls, Info & Fan Comments Drawer (840x990)
        let drawerOuter = new inkCanvas();
        drawerOuter.SetName(n"GalleryCommentsDrawer");
        drawerOuter.SetSize(new Vector2(840.0, 990.0));
        drawerOuter.SetInteractive(true);
        drawerOuter.RegisterToCallback(n"OnAxis", this, n"OnGalleryScroll");
        drawerOuter.Reparent(galleryRow);

        let drawerBorder = new inkRectangle();
        drawerBorder.SetAnchor(inkEAnchor.Fill);
        drawerBorder.SetTintColor(new HDRColor(0.35, 0.85, 0.96, 0.85));
        drawerBorder.Reparent(drawerOuter);

        let drawerInner = new inkCanvas();
        drawerInner.SetAnchor(inkEAnchor.Fill);
        drawerInner.SetMargin(new inkMargin(4.0, 4.0, 4.0, 4.0));
        drawerInner.Reparent(drawerOuter);

        let drawerBg = new inkRectangle();
        drawerBg.SetAnchor(inkEAnchor.Fill);
        drawerBg.SetTintColor(new HDRColor(0.06, 0.04, 0.12, 1.0));
        drawerBg.Reparent(drawerInner);

        let infoCol = new inkVerticalPanel();
        infoCol.SetAnchor(inkEAnchor.Fill);
        infoCol.SetMargin(new inkMargin(26.0, 22.0, 26.0, 22.0));
        infoCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 14.0));
        infoCol.Reparent(drawerInner);

        // Feed Area Filter Row: ALL | SFW | NSFW
        let filterRow = new inkHorizontalPanel();
        filterRow.SetChildMargin(new inkMargin(0.0, 0.0, 12.0, 0.0));
        filterRow.Reparent(infoCol);

        let fAllBtn = this.CreateTabButton("ALL", n"OnGalleryFilterAll", 252.0);
        fAllBtn.SetSize(new Vector2(252.0, 50.0));
        this.m_galFilterAllBg = fAllBtn.GetWidget(n"Bg") as inkRectangle;
        this.m_galFilterAllLabel = fAllBtn.GetWidget(n"Label") as inkText;
        fAllBtn.Reparent(filterRow);

        let fSfwBtn = this.CreateTabButton("SFW", n"OnGalleryFilterSFW", 252.0);
        fSfwBtn.SetSize(new Vector2(252.0, 50.0));
        this.m_galFilterSfwBg = fSfwBtn.GetWidget(n"Bg") as inkRectangle;
        this.m_galFilterSfwLabel = fSfwBtn.GetWidget(n"Label") as inkText;
        fSfwBtn.Reparent(filterRow);

        let fNsfwBtn = this.CreateTabButton("NSFW", n"OnGalleryFilterNSFW", 252.0);
        fNsfwBtn.SetSize(new Vector2(252.0, 50.0));
        this.m_galFilterNsfwBg = fNsfwBtn.GetWidget(n"Bg") as inkRectangle;
        this.m_galFilterNsfwLabel = fNsfwBtn.GetWidget(n"Label") as inkText;
        fNsfwBtn.Reparent(filterRow);

        // Navigation & Action controls at the top of the right drawer
        let navRow = new inkHorizontalPanel();
        navRow.SetChildMargin(new inkMargin(0.0, 0.0, 14.0, 0.0));
        navRow.Reparent(infoCol);

        let prevPubBtn = this.CreateButton("< PREV", n"OnPrevPublished", new HDRColor(0.22, 0.22, 0.36, 1.0), 380.0);
        prevPubBtn.Reparent(navRow);

        let nextPubBtn = this.CreateButton("NEXT >", n"OnNextPublished", new HDRColor(0.22, 0.22, 0.36, 1.0), 380.0);
        nextPubBtn.Reparent(navRow);

        let utilRow = new inkHorizontalPanel();
        utilRow.SetChildMargin(new inkMargin(0.0, 0.0, 10.0, 0.0));
        utilRow.Reparent(infoCol);

        let setAvatarBtn = this.CreateButton("AVATAR", n"OnSetPublishedAvatar", new HDRColor(0.36, 0.14, 0.54, 1.0), 182.0);
        setAvatarBtn.Reparent(utilRow);

        let brightBtn = this.CreateButton("BRIGHT: 100%", n"OnCycleBrightness", new HDRColor(0.38, 0.28, 0.08, 1.0), 210.0);
        this.m_galleryBrightnessLabel = brightBtn.GetWidget(n"Label") as inkText;
        brightBtn.Reparent(utilRow);

        let replyBtn = this.CreateButton("REPLY FANS", n"OnReplyToFans", new HDRColor(0.62, 0.08, 0.36, 1.0), 192.0);
        this.m_galleryReplyLabel = replyBtn.GetWidget(n"Label") as inkText;
        replyBtn.Reparent(utilRow);

        let removeBtn = this.CreateButton("REMOVE", n"OnRemovePublishedPhoto", new HDRColor(0.50, 0.12, 0.16, 1.0), 166.0);
        removeBtn.Reparent(utilRow);

        let counterText = this.CreateText("Photo 0 / 0  (Scroll wheel or < / >)", 26, new HDRColor(0.84, 0.92, 1.0, 1.0));
        counterText.SetWrapping(true, 780.0);
        counterText.Reparent(infoCol);
        this.m_publishedCounterText = counterText;

        let pubTitle = this.CreateText("Published Photo", 36, new HDRColor(1.0, 0.88, 0.35, 1.0));
        pubTitle.SetWrapping(true, 780.0);
        pubTitle.Reparent(infoCol);
        this.m_publishedTitleText = pubTitle;

        let pubMeta = this.CreateText("", 28, new HDRColor(0.30, 0.98, 0.65, 1.0));
        pubMeta.SetWrapping(true, 780.0);
        pubMeta.Reparent(infoCol);
        this.m_publishedMetaText = pubMeta;

        let pubCaption = this.CreateText("", 26, new HDRColor(1.0, 1.0, 1.0, 1.0));
        pubCaption.SetWrapping(true, 780.0);
        pubCaption.Reparent(infoCol);
        this.m_publishedCaptionText = pubCaption;

        let commentsHeader = this.CreateText("FAN COMMENTS", 30, new HDRColor(0.40, 0.95, 1.0, 1.0));
        commentsHeader.SetMargin(new inkMargin(0.0, 12.0, 0.0, 0.0));
        commentsHeader.Reparent(infoCol);

        let commentsContainer = new inkVerticalPanel();
        commentsContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 12.0));
        commentsContainer.Reparent(infoCol);
        this.m_publishedCommentsContainer = commentsContainer;

        let galleryHighlights = this.CreateText("", 24, new HDRColor(1.0, 0.88, 0.35, 1.0));
        galleryHighlights.SetMargin(new inkMargin(0.0, 16.0, 0.0, 0.0));
        galleryHighlights.SetWrapping(true, 780.0);
        galleryHighlights.Reparent(infoCol);
        this.m_galleryHighlightsText = galleryHighlights;

        let galleryStatus = this.CreateText("", 24, new HDRColor(0.90, 0.94, 1.0, 1.0));
        galleryStatus.SetWrapping(true, 780.0);
        galleryStatus.Reparent(infoCol);
        this.m_galleryStatusText = galleryStatus;
    }

    private func CollectPublishedShots(sys: ref<OnlyCyberSkanksSystem>) -> array<ref<PhotoModeShot>> {
        this.EnsureShotListsCached(sys);
        if this.m_galleryFilter == 0 || !IsDefined(sys) {
            return this.m_cachedPublished;
        }
        let filtered: array<ref<PhotoModeShot>>;
        let wantNSFW = this.m_galleryFilter == 2;
        for shot in this.m_cachedPublished {
            if IsDefined(shot) && Equals(sys.IsPhotoNSFW(shot.pathHash), wantNSFW) {
                ArrayPush(filtered, shot);
            }
        }
        return filtered;
    }

    protected cb func OnGalleryFilterAll(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.m_galleryFilter = 0;
            this.m_publishedIndex = 0;
            this.m_hasLoadedPublishedPreview = false;
            this.m_lastPublishedPreviewHash = 0u;
            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnGalleryFilterSFW(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.m_galleryFilter = 1;
            this.m_publishedIndex = 0;
            this.m_hasLoadedPublishedPreview = false;
            this.m_lastPublishedPreviewHash = 0u;
            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnGalleryFilterNSFW(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.m_galleryFilter = 2;
            this.m_publishedIndex = 0;
            this.m_hasLoadedPublishedPreview = false;
            this.m_lastPublishedPreviewHash = 0u;
            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnGalleryScroll(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"mouse_wheel") {
            let axis = evt.GetAxisData();
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            let published = this.CollectPublishedShots(sys);
            let count = ArraySize(published);
            if count > 1 {
                if axis > 0.0 {
                    this.m_publishedIndex = (this.m_publishedIndex - 1 + count) % count;
                    this.RefreshUI();
                } else if axis < 0.0 {
                    this.m_publishedIndex = (this.m_publishedIndex + 1) % count;
                    this.RefreshUI();
                }
            }
        }
        return true;
    }

    protected cb func OnPrevPublished(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            let published = this.CollectPublishedShots(sys);
            let count = ArraySize(published);
            if count > 0 {
                this.m_publishedIndex = (this.m_publishedIndex - 1 + count) % count;
                this.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnNextPublished(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            let published = this.CollectPublishedShots(sys);
            let count = ArraySize(published);
            if count > 0 {
                this.m_publishedIndex = (this.m_publishedIndex + 1) % count;
                this.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnCycleBrightness(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if !IsDefined(sys) {
                return true;
            }
            if this.m_activeTab == 0 {
                let unused = this.CollectUnusedShots(sys);
                if this.m_uploadIndex >= 0 && this.m_uploadIndex < ArraySize(unused) {
                    let shot = unused[this.m_uploadIndex];
                    shot.brightnessLevel = (shot.brightnessLevel + 1) % 4;
                    this.ApplyBrightnessToImage(this.m_uploadPreviewImage, this.m_uploadBrightnessLabel, shot.brightnessLevel);
                }
            } else if this.m_activeTab == 1 {
                let published = this.CollectPublishedShots(sys);
                if this.m_publishedIndex >= 0 && this.m_publishedIndex < ArraySize(published) {
                    let shot = published[this.m_publishedIndex];
                    let nextLevel = (sys.GetPhotoBrightnessLevel(shot.pathHash) + 1) % 4;
                    sys.SetPhotoBrightnessLevel(shot.pathHash, nextLevel);
                    this.ApplyBrightnessToImage(this.m_publishedPreviewImage, this.m_galleryBrightnessLabel, nextLevel);
                }
            }
        }
        return true;
    }

    private func ApplyBrightnessToImage(img: wref<inkImage>, labelWidget: wref<inkText>, level: Int32) -> Void {
        let gain: Float = 1.0;
        let label = "BRIGHT: 100%";
        switch level {
            case 1:
                gain = 1.35;
                label = "BRIGHT: 135%";
                break;
            case 2:
                gain = 1.75;
                label = "BRIGHT: 175%";
                break;
            case 3:
                gain = 2.20;
                label = "BRIGHT: 220%";
                break;
            default:
                gain = 1.0;
                label = "BRIGHT: 100%";
                break;
        }
        let tint = new HDRColor(gain, gain, gain, 1.0);
        if IsDefined(img) {
            img.SetTintColor(tint);
        }
        if IsDefined(labelWidget) {
            labelWidget.SetText(label);
        }
    }

    protected cb func OnSetPublishedAvatar(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            let published = this.CollectPublishedShots(sys);
            if IsDefined(sys) && this.m_publishedIndex >= 0 && this.m_publishedIndex < ArraySize(published) {
                let shot = published[this.m_publishedIndex];
                sys.SetProfilePhotoHash(shot.pathHash);
                if IsDefined(this.m_galleryStatusText) {
                    this.m_galleryStatusText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                    this.m_galleryStatusText.SetText(s"Updated Account Holder Avatar to '\(shot.displayTitle)'!");
                }
                this.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnReplyToFans(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            let published = this.CollectPublishedShots(sys);
            if IsDefined(sys) && this.m_publishedIndex >= 0 && this.m_publishedIndex < ArraySize(published) {
                let shot = published[this.m_publishedIndex];
                let replies = CommentPool.GetCreatorReplies();
                let pickedReply = replies[RandRange(0, ArraySize(replies))];
                let gainedSubs: Int32 = 0;
                let gainedEddies: Int32 = 0;
                let earnedBonus = sys.PostCreatorReply(shot.pathHash, pickedReply, gainedSubs, gainedEddies);

                if IsDefined(this.m_galleryStatusText) {
                    if earnedBonus {
                        this.m_galleryStatusText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                        this.m_galleryStatusText.SetText(
                            s"Replied to fans! Engagement bonus: +€$\(gainedEddies) tips & +\(gainedSubs) subs!"
                        );
                    } else {
                        this.m_galleryStatusText.SetTintColor(new HDRColor(0.95, 0.65, 0.25, 1.0));
                        this.m_galleryStatusText.SetText("You've already replied to fans on this photo (1 reply max per photo).");
                    }
                }
                this.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnRemovePublishedPhoto(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if !IsDefined(sys) {
                return true;
            }
            let published = this.CollectPublishedShots(sys);
            if this.m_publishedIndex >= 0 && this.m_publishedIndex < ArraySize(published) {
                let shot = published[this.m_publishedIndex];
                if IsDefined(shot) && sys.RemovePublishedPhoto(shot.pathHash) {
                    this.m_shotListsDirty = true;
                    this.m_hasLoadedPublishedPreview = false;
                    this.m_lastPublishedPreviewHash = 0u;
                    this.m_hasLoadedUploadPreview = false;
                    this.m_lastUploadPreviewHash = 0u;
                    if this.m_publishedIndex > 0 {
                        this.m_publishedIndex -= 1;
                    }
                    if IsDefined(this.m_galleryStatusText) {
                        this.m_galleryStatusText.SetTintColor(new HDRColor(1.0, 0.72, 0.30, 1.0));
                        this.m_galleryStatusText.SetText(s"Removed '\(shot.displayTitle)' from Gallery — returned to the UPLOAD tab!");
                    }
                    this.RefreshUI();
                }
            }
        }
        return true;
    }

    private func RefreshGalleryPage(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        let sfwCount = sys.GetSFWUploadCount();
        let nsfwCount = sys.GetNSFWUploadCount();
        let allCount = sfwCount + nsfwCount;
        let idleTint = new HDRColor(0.18, 0.18, 0.28, 1.0);
        if IsDefined(this.m_galFilterAllBg) {
            this.m_galFilterAllBg.SetTintColor(this.m_galleryFilter == 0 ? new HDRColor(0.36, 0.26, 0.56, 1.0) : idleTint);
        }
        if IsDefined(this.m_galFilterAllLabel) {
            this.m_galFilterAllLabel.SetText(s"ALL (\(allCount))");
        }
        if IsDefined(this.m_galFilterSfwBg) {
            this.m_galFilterSfwBg.SetTintColor(this.m_galleryFilter == 1 ? new HDRColor(0.10, 0.44, 0.56, 1.0) : idleTint);
        }
        if IsDefined(this.m_galFilterSfwLabel) {
            this.m_galFilterSfwLabel.SetText(s"SFW (\(sfwCount))");
        }
        if IsDefined(this.m_galFilterNsfwBg) {
            this.m_galFilterNsfwBg.SetTintColor(this.m_galleryFilter == 2 ? new HDRColor(0.72, 0.10, 0.42, 1.0) : idleTint);
        }
        if IsDefined(this.m_galFilterNsfwLabel) {
            this.m_galFilterNsfwLabel.SetText(s"NSFW (\(nsfwCount))");
        }

        let published = this.CollectPublishedShots(sys);
        let count = ArraySize(published);

        if IsDefined(this.m_galleryHighlightsText) {
            this.m_galleryHighlightsText.SetText(
                s"PORTFOLIO: \(sys.GetOriginalUploadCount()) Photos  |  Best Post: €$\(sys.GetBestPostEarnings())  |  Most Likes: \(sys.GetBestPostLikes())"
            );
        }

        if IsDefined(this.m_publishedCommentsContainer) {
            this.m_publishedCommentsContainer.RemoveAllChildren();
        }

        if count == 0 {
            if IsDefined(this.m_publishedPreviewImage) {
                this.m_publishedPreviewImage.SetVisible(false);
            }
            if IsDefined(this.m_publishedPreviewPlaceholder) {
                this.m_publishedPreviewPlaceholder.SetVisible(true);
                this.m_publishedPreviewPlaceholder.SetText("No published photos yet");
            }
            if IsDefined(this.m_publishedCounterText) {
                this.m_publishedCounterText.SetText("Photo 0 / 0");
            }
            if IsDefined(this.m_publishedTitleText) {
                this.m_publishedTitleText.SetText("Your Gallery is Empty");
            }
            if IsDefined(this.m_publishedMetaText) {
                this.m_publishedMetaText.SetTintColor(new HDRColor(0.95, 0.65, 0.25, 1.0));
                this.m_publishedMetaText.SetText("Go to the UPLOAD tab to publish your first Photo Mode capture!");
            }
            if IsDefined(this.m_publishedCaptionText) {
                this.m_publishedCaptionText.SetText("");
            }
            return;
        }

        if this.m_publishedIndex < 0 || this.m_publishedIndex >= count {
            this.m_publishedIndex = 0;
        }

        let shot = published[this.m_publishedIndex];
        if !IsDefined(shot) {
            return;
        }

        if IsDefined(this.m_publishedPreviewPlaceholder) {
            this.m_publishedPreviewPlaceholder.SetVisible(false);
        }
        if IsDefined(this.m_publishedPreviewImage) {
            this.m_publishedPreviewImage.SetVisible(true);
            if !this.m_hasLoadedPublishedPreview || this.m_lastPublishedPreviewHash != shot.pathHash {
                this.m_gallery.LoadPreview(this.m_publishedPreviewImage, shot);
                this.m_lastPublishedPreviewHash = shot.pathHash;
                this.m_hasLoadedPublishedPreview = true;
            }
            this.ApplyBrightnessToImage(
                this.m_publishedPreviewImage,
                this.m_galleryBrightnessLabel,
                sys.GetPhotoBrightnessLevel(shot.pathHash)
            );
        }

        if IsDefined(this.m_publishedCounterText) {
            this.m_publishedCounterText.SetText(s"Photo \(this.m_publishedIndex + 1) / \(count)   (Scroll wheel or < / >)");
        }

        if IsDefined(this.m_publishedTitleText) {
            let avTag = (shot.pathHash == sys.GetProfilePhotoHash() && shot.pathHash != 0u) ? "  [AVATAR]" : "";
            this.m_publishedTitleText.SetText(s"\(shot.displayTitle)\(avTag)");
        }

        if IsDefined(this.m_galleryReplyLabel) {
            this.m_galleryReplyLabel.SetText(sys.HasRepliedToPhoto(shot.pathHash) ? "REPLIED" : "REPLY FANS");
        }

        let post: UploadedPost;
        let hasSessionPost = sys.FindPostByPhotoHash(shot.pathHash, post);
        let isPostNSFW = sys.IsPhotoNSFW(shot.pathHash);
        let feedTag = isPostNSFW ? "[NSFW VAULT]" : "[SFW FEED]";
        if hasSessionPost {
            if IsDefined(this.m_publishedMetaText) {
                this.m_publishedMetaText.SetTintColor(isPostNSFW ? new HDRColor(1.0, 0.34, 0.72, 1.0) : new HDRColor(0.30, 0.98, 0.65, 1.0));
                this.m_publishedMetaText.SetText(s"\(feedTag)  Post #\(post.id)  |  Likes: \(post.likes)  |  Earned €$\(post.earnings)");
            }
            if IsDefined(this.m_publishedCaptionText) {
                this.m_publishedCaptionText.SetText(s"\"\(post.caption)\"");
            }
            if IsDefined(this.m_publishedCommentsContainer) {
                if ArraySize(post.comments) == 0 {
                    let archivedNote = this.CreateText(
                        "Archived from an earlier session — post likes, earnings, and caption are permanently saved.",
                        25,
                        new HDRColor(0.75, 0.80, 0.88, 1.0)
                    );
                    archivedNote.SetWrapping(true, 780.0);
                    archivedNote.Reparent(this.m_publishedCommentsContainer);
                } else {
                    for comment in post.comments {
                        let tipLabel = comment.tipAmount > 0 ? s" [Tipped €$\(comment.tipAmount)]" : "";
                        let line = this.CreateText(
                            s"> @\(comment.author): \(comment.body)\(tipLabel)",
                            25,
                            new HDRColor(0.86, 0.94, 1.0, 1.0)
                        );
                        line.SetWrapping(true, 780.0);
                        line.Reparent(this.m_publishedCommentsContainer);
                    }
                }
            }
        } else {
            if IsDefined(this.m_publishedMetaText) {
                this.m_publishedMetaText.SetTintColor(new HDRColor(0.40, 0.95, 1.0, 1.0));
                this.m_publishedMetaText.SetText("[PUBLISHED ON ONLY CYBERSKANKS — VERIFIED ORIGINAL]");
            }
            if IsDefined(this.m_publishedCaptionText) {
                this.m_publishedCaptionText.SetText("Uploaded in an earlier session. Permanently archived in your creator portfolio.");
            }
            if IsDefined(this.m_publishedCommentsContainer) {
                let note = this.CreateText("Upload new shots on the UPLOAD tab to see live fan comments here.", 25, new HDRColor(0.75, 0.80, 0.88, 1.0));
                note.SetWrapping(true, 780.0);
                note.Reparent(this.m_publishedCommentsContainer);
            }
        }
    }

    // ========================================================================
    // SECTION: ContactTab.reds
    // ========================================================================


    private func BuildContactPage(parent: ref<inkVerticalPanel>) -> Void {
        let page = new inkVerticalPanel();
        page.SetName(n"ContactPage");
        page.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 16.0));
        page.SetVisible(false);
        page.Reparent(parent);
        this.m_contactPage = page;

        let condText = this.CreateText("", 30, new HDRColor(0.40, 0.95, 1.0, 1.0));
        condText.Reparent(page);
        this.m_contactConditionsText = condText;

        // Active booked meetup banner + Cancel button
        let bookedRow = new inkHorizontalPanel();
        bookedRow.SetChildMargin(new inkMargin(0.0, 0.0, 24.0, 0.0));
        bookedRow.Reparent(page);

        let bookedText = this.CreateText("", 30, new HDRColor(1.0, 0.88, 0.30, 1.0));
        bookedText.SetVisible(false);
        bookedText.Reparent(bookedRow);
        this.m_contactBookedText = bookedText;

        let repinBtn = this.CreateButton("RE-PIN GPS", n"OnRepinMeetupGPS", new HDRColor(0.12, 0.36, 0.56, 1.0), 220.0);
        repinBtn.SetVisible(false);
        repinBtn.Reparent(bookedRow);
        this.m_contactRepinBtn = repinBtn;

        let cancelBtn = this.CreateButton("CANCEL MEETUP", n"OnCancelMeetup", new HDRColor(0.48, 0.12, 0.14, 1.0), 270.0);
        cancelBtn.SetVisible(false);
        cancelBtn.Reparent(bookedRow);
        this.m_contactCancelBtn = cancelBtn;

        // Two-column Contact layout: Selected DM (Left) + Inbox List (Right)
        let colsRow = new inkHorizontalPanel();
        colsRow.SetChildMargin(new inkMargin(0.0, 0.0, 64.0, 0.0));
        colsRow.Reparent(page);

        let leftCol = new inkVerticalPanel();
        leftCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 16.0));
        leftCol.Reparent(colsRow);

        let dmHeader = this.CreateText("CONTACT ME  —  PRIVATE FAN REQUEST", 38, new HDRColor(1.0, 0.30, 0.68, 1.0));
        dmHeader.Reparent(leftCol);

        let fromText = this.CreateText("", 36, new HDRColor(1.0, 0.88, 0.35, 1.0));
        fromText.Reparent(leftCol);
        this.m_contactFromText = fromText;

        let msgText = this.CreateText("", 32, new HDRColor(1.0, 1.0, 1.0, 1.0));
        msgText.Reparent(leftCol);
        this.m_contactMsgText = msgText;

        let reqText = this.CreateText("", 30, new HDRColor(0.30, 0.98, 0.65, 1.0));
        reqText.Reparent(leftCol);
        this.m_contactReqText = reqText;

        let rewardText = this.CreateText("", 32, new HDRColor(0.40, 0.95, 1.0, 1.0));
        rewardText.Reparent(leftCol);
        this.m_contactRewardText = rewardText;

        let btnRow = new inkHorizontalPanel();
        btnRow.SetChildMargin(new inkMargin(0.0, 0.0, 16.0, 0.0));
        btnRow.Reparent(leftCol);

        let prevDmBtn = this.CreateButton("< Prev DM", n"OnPrevContact", new HDRColor(0.22, 0.22, 0.34, 1.0), 210.0);
        prevDmBtn.Reparent(btnRow);

        let nextDmBtn = this.CreateButton("Next DM >", n"OnNextContact", new HDRColor(0.22, 0.22, 0.34, 1.0), 210.0);
        nextDmBtn.Reparent(btnRow);

        let declineDmBtn = this.CreateButton("DECLINE DM", n"OnDeclineContact", new HDRColor(0.42, 0.14, 0.18, 1.0), 230.0);
        declineDmBtn.Reparent(btnRow);

        let acceptBtn = this.CreateButton("ACCEPT MEETUP", n"OnAcceptMeetup", new HDRColor(0.06, 0.46, 0.30, 1.0), 320.0);
        acceptBtn.Reparent(leftCol);

        let contactStatus = this.CreateText(
            "Accept a fan's DM to pin a meetup spot in your area — travel there wearing your Joytoy outfit to start the meet!",
            30,
            new HDRColor(0.92, 0.94, 1.0, 1.0)
        );
        contactStatus.Reparent(page);
        this.m_contactStatusText = contactStatus;

        // Right Column: Inbox List
        let rightCol = new inkVerticalPanel();
        rightCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 14.0));
        rightCol.Reparent(colsRow);

        let inboxHeader = this.CreateText("INCOMING MEETUP REQUESTS", 38, new HDRColor(1.0, 0.88, 0.35, 1.0));
        inboxHeader.Reparent(rightCol);

        let inboxContainer = new inkVerticalPanel();
        inboxContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 12.0));
        inboxContainer.Reparent(rightCol);
        this.m_contactInboxContainer = inboxContainer;

        let loyalHeader = this.CreateText("LOYAL NEGOTIABLE AFFECTION CLIENTS", 34, new HDRColor(0.30, 0.98, 0.65, 1.0));
        loyalHeader.SetMargin(new inkMargin(0.0, 18.0, 0.0, 0.0));
        loyalHeader.Reparent(rightCol);

        let loyalContainer = new inkVerticalPanel();
        loyalContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 8.0));
        loyalContainer.Reparent(rightCol);
        this.m_contactLoyalContainer = loyalContainer;
    }

    // ------------------------------------------------------------------------
    // PAGE 4: RANKS (LEADERBOARD + ALL 6 TIERS ROADMAP + NA RANK SYNERGY)
    // ------------------------------------------------------------------------

    protected cb func OnPrevContact(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if IsDefined(sys) {
                let offers = sys.GetUnlockedOffers();
                let count = ArraySize(offers);
                if count > 0 {
                    this.m_contactIndex = (this.m_contactIndex - 1 + count) % count;
                    this.RefreshUI();
                }
            }
        }
        return true;
    }

    protected cb func OnNextContact(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if IsDefined(sys) {
                let offers = sys.GetUnlockedOffers();
                let count = ArraySize(offers);
                if count > 0 {
                    this.m_contactIndex = (this.m_contactIndex + 1) % count;
                    this.RefreshUI();
                }
            }
        }
        return true;
    }

    protected cb func OnDeclineContact(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if IsDefined(sys) {
                let offers = sys.GetUnlockedOffers();
                if this.m_contactIndex >= 0 && this.m_contactIndex < ArraySize(offers) {
                    let declined = offers[this.m_contactIndex];
                    sys.RemoveUnlockedOffer(declined.id);
                    this.m_contactIndex = 0;
                    if IsDefined(this.m_contactStatusText) {
                        this.m_contactStatusText.SetTintColor(new HDRColor(0.90, 0.92, 0.98, 1.0));
                        this.m_contactStatusText.SetText(s"Declined meetup request from \(declined.npcName).");
                    }
                    this.RefreshUI();
                }
            }
        }
        return true;
    }

    protected cb func OnAcceptMeetup(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if !IsDefined(sys) {
                return true;
            }

            let offers = sys.GetUnlockedOffers();
            if ArraySize(offers) == 0 {
                if IsDefined(this.m_contactStatusText) {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.95, 0.60, 0.25, 1.0));
                    this.m_contactStatusText.SetText("No fan meetup DMs yet! Upload photos to grow your subscribers.");
                }
                return true;
            }

            if !NABridge.IsInstalled() {
                if IsDefined(this.m_contactStatusText) {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.95, 0.45, 0.35, 1.0));
                    this.m_contactStatusText.SetText("Negotiable Affection mod is required to start in-person meetups.");
                }
                return true;
            }

            if this.m_contactIndex < 0 || this.m_contactIndex >= ArraySize(offers) {
                this.m_contactIndex = 0;
            }
            let offer = offers[this.m_contactIndex];
            let rank = sys.GetCurrentRank();
            let bedCred = NABridge.GetBedCredLevel(this.m_game);

            if rank.tier < offer.minRankTier {
                if IsDefined(this.m_contactStatusText) {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.95, 0.55, 0.25, 1.0));
                    this.m_contactStatusText.SetText(s"Locked: \(offer.npcName) requires Only CyberSkanks Rank \(offer.minRankTier)+ (you are Rank \(rank.tier)).");
                }
                return true;
            }

            if bedCred < offer.minBedCred {
                if IsDefined(this.m_contactStatusText) {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.95, 0.55, 0.25, 1.0));
                    this.m_contactStatusText.SetText(s"Locked: \(offer.npcName) requires BedCred Lv.\(offer.minBedCred)+ (you are Lv.\(bedCred)).");
                }
                return true;
            }

            if NABridge.IsLockedOut(this.m_game) {
                if IsDefined(this.m_contactStatusText) {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.95, 0.40, 0.35, 1.0));
                    this.m_contactStatusText.SetText("You are currently on Negotiable Affection lockout. Wait for lockout to clear first.");
                }
                return true;
            }

            if NABridge.IsMeetActive(this.m_game) {
                if IsDefined(this.m_contactStatusText) {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.95, 0.55, 0.25, 1.0));
                    this.m_contactStatusText.SetText("A Negotiable Affection shift is already active. Finish it before booking another.");
                }
                return true;
            }

            let pcInfo = "";
            if !NABridge.CanBookFromCurrentPC(this.m_game, pcInfo) {
                if IsDefined(this.m_contactStatusText) {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.95, 0.45, 0.35, 1.0));
                    this.m_contactStatusText.SetText(pcInfo);
                }
                return true;
            }

            let failReason = "";
            let booked = NABridge.BookMeetup(this.m_game, offer, failReason);

            if IsDefined(this.m_contactStatusText) {
                if booked {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                    this.m_contactStatusText.SetText(
                        s"WAYPOINT & JOURNAL SET: \(NABridge.GetBookedMeetupSummary(this.m_game))"
                    );
                } else {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.95, 0.45, 0.35, 1.0));
                    let errMsg = StrLen(failReason) > 0 ? failReason : "Could not book meetup right now — try again in a moment.";
                    this.m_contactStatusText.SetText(errMsg);
                }
            }

            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnRepinMeetupGPS(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            if NABridge.RepinMeetupGPS(this.m_game) {
                if IsDefined(this.m_contactStatusText) {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                    this.m_contactStatusText.SetText("GPS navigation route & map pin restored for your booked meetup!");
                }
            }
            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnCancelMeetup(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            NABridge.CancelMeetup(this.m_game);
            if IsDefined(this.m_contactStatusText) {
                this.m_contactStatusText.SetTintColor(new HDRColor(0.90, 0.92, 0.98, 1.0));
                this.m_contactStatusText.SetText("Booked meetup cancelled. Pick another fan request whenever you're ready.");
            }
            this.RefreshUI();
        }
        return true;
    }

    private func RefreshContactPage(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        let naInstalled = NABridge.IsInstalled();
        let outfitReady = naInstalled && NABridge.CheckOutfitReady(this.m_game);
        let lockedOut = naInstalled && NABridge.IsLockedOut(this.m_game);
        let meetActive = naInstalled && NABridge.IsMeetActive(this.m_game);
        let rank = sys.GetCurrentRank();
        let bedCred = NABridge.GetBedCredLevel(this.m_game);

        if IsDefined(this.m_contactConditionsText) {
            let naTag = naInstalled ? "[OK]" : "[NOT INSTALLED]";
            let outfitTag = outfitReady ? "[OK]" : "[EQUIP JOYTOY OUTFIT]";
            let lockTag = lockedOut ? "[LOCKED OUT]" : "[CLEAR]";
            let shiftTag = meetActive ? "[SHIFT ACTIVE]" : "[READY]";
            let slsTag = StreetBridge.IsInstalled() ? "  |  Streets: [SLS]" : "";
            let pcInfo = "";
            let pcOk = naInstalled && NABridge.CanBookFromCurrentPC(this.m_game, pcInfo);
            let aptTag = naInstalled ? (pcOk ? s"  |  Apartment: [\(pcInfo)]" : "  |  Apartment: [UNSUPPORTED]") : "";
            this.m_contactConditionsText.SetText(
                s"Meetup Conditions — NA: \(naTag)  |  Outfit: \(outfitTag)  |  Lockout: \(lockTag)  |  Status: \(shiftTag)\(slsTag)\(aptTag)"
            );
        }

        let hasBooked = NABridge.HasBookedMeetup(this.m_game);
        if IsDefined(this.m_contactBookedText) {
            this.m_contactBookedText.SetVisible(hasBooked);
            if hasBooked {
                this.m_contactBookedText.SetText(s"BOOKED: \(NABridge.GetBookedMeetupSummary(this.m_game))");
            }
        }
        if IsDefined(this.m_contactRepinBtn) {
            this.m_contactRepinBtn.SetVisible(hasBooked);
        }
        if IsDefined(this.m_contactCancelBtn) {
            this.m_contactCancelBtn.SetVisible(hasBooked);
        }

        // Loyal NA Clients panel — gated behind Tier 3+ DollChip (otherwise directs V to Juli)
        if IsDefined(this.m_contactLoyalContainer) {
            this.m_contactLoyalContainer.RemoveAllChildren();
            if naInstalled {
                if NABridge.HasDollChipTier3Plus(this.m_game) {
                    let loyalLines = NABridge.GetTopLoyalClientLines(this.m_game, 5);
                    if ArraySize(loyalLines) == 0 {
                        let none = this.CreateText("No Negotiable Affection client history yet — complete shifts to build loyal fans!", 26, new HDRColor(0.75, 0.78, 0.88, 1.0));
                        none.Reparent(this.m_contactLoyalContainer);
                    } else {
                        for l in loyalLines {
                            let row = this.CreateText(s"> \(l)", 26, new HDRColor(0.86, 0.96, 0.92, 1.0));
                            row.Reparent(this.m_contactLoyalContainer);
                        }
                    }
                } else {
                    let locked = this.CreateText("Tier 3+ DollChip required to sync loyal patrons here.", 26, new HDRColor(1.0, 0.78, 0.30, 1.0));
                    locked.Reparent(this.m_contactLoyalContainer);
                    let juliTip = this.CreateText("Contact Juli on your Holo-phone (T -> Messages -> Juli) for your patron report!", 24, new HDRColor(0.75, 0.82, 0.94, 1.0));
                    juliTip.SetWrapping(true, 740.0);
                    juliTip.Reparent(this.m_contactLoyalContainer);
                }
            } else {
                let naOff = this.CreateText("Install Negotiable Affection to unlock in-person VIP meetups.", 26, new HDRColor(0.75, 0.78, 0.88, 1.0));
                naOff.Reparent(this.m_contactLoyalContainer);
            }
        }

        let offers = sys.GetUnlockedOffers();
        let count = ArraySize(offers);
        if count == 0 {
            if IsDefined(this.m_contactFromText) {
                this.m_contactFromText.SetText("Inbox Empty — No Fan Requests Yet");
            }
            if IsDefined(this.m_contactMsgText) {
                this.m_contactMsgText.SetText(
                    s"Upload photos to grow your subscribers! Fans will start DMing you as your sub count climbs (next DM around \(sys.GetNextContactSubGoal()) subs)."
                );
            }
            if IsDefined(this.m_contactReqText) {
                this.m_contactReqText.SetText("");
            }
            if IsDefined(this.m_contactRewardText) {
                this.m_contactRewardText.SetText("");
            }
            if IsDefined(this.m_contactInboxContainer) {
                this.m_contactInboxContainer.RemoveAllChildren();
                let emptyRow = this.CreateText("Waiting for fans to reach out...", 30, new HDRColor(0.75, 0.78, 0.88, 1.0));
                emptyRow.Reparent(this.m_contactInboxContainer);
            }
            return;
        }
        if this.m_contactIndex < 0 || this.m_contactIndex >= count {
            this.m_contactIndex = 0;
        }

        let offer = offers[this.m_contactIndex];
        let resSubd: Int32 = offer.subd;
        let resClientID: Int32 = offer.clientID;
        let resNpcName: String = offer.npcName;
        NABridge.ResolveAreaClientForOffer(this.m_game, offer, 0, resSubd, resClientID, resNpcName);
        let loyalty = NABridge.GetClientLoyaltyNote(this.m_game, resSubd, resClientID);
        let repeatCount = sys.GetOfferMeetupCount(offer.id);
        let repeatPct = sys.GetRepeatVipBonusPct(offer.id);
        let repeatBadge = repeatCount > 0 ? s"  [REPEAT VIP x\(repeatCount) +\(repeatPct)%]" : "";
        let qualified = naInstalled && rank.tier >= offer.minRankTier && bedCred >= offer.minBedCred;

        if IsDefined(this.m_contactFromText) {
            this.m_contactFromText.SetText(
                s"FROM: \(resNpcName) [\(offer.clientTier)]  \(loyalty)\(repeatBadge)"
            );
        }
        if IsDefined(this.m_contactMsgText) {
            this.m_contactMsgText.SetText(s"\"\(offer.message)\"");
        }
        if IsDefined(this.m_contactReqText) {
            let qTag = qualified ? "[QUALIFIED]" : "[LOCKED]";
            this.m_contactReqText.SetTintColor(qualified ? new HDRColor(0.30, 0.98, 0.65, 1.0) : new HDRColor(0.95, 0.55, 0.25, 1.0));
            this.m_contactReqText.SetText(
                s"Requires: Rank \(offer.minRankTier)+ & BedCred Lv.\(offer.minBedCred)+  —  \(qTag)"
            );
        }
        if IsDefined(this.m_contactRewardText) {
            this.m_contactRewardText.SetText(
                s"VIP Meetup Bonus: +€$\(offer.vipBonusEddies)  |  +\(offer.bonusSubs) Bonus Subs (on good shift)"
            );
        }

        if IsDefined(this.m_contactInboxContainer) {
            this.m_contactInboxContainer.RemoveAllChildren();
            let i: Int32 = 0;
            while i < count {
                let item = offers[i];
                let itemSubd: Int32 = item.subd;
                let itemClientID: Int32 = item.clientID;
                let itemNpcName: String = item.npcName;
                NABridge.ResolveAreaClientForOffer(this.m_game, item, 0, itemSubd, itemClientID, itemNpcName);
                let isSel = (i == this.m_contactIndex);
                let itemQual = naInstalled && rank.tier >= item.minRankTier && bedCred >= item.minBedCred;
                let prefix = isSel ? ">> " : "   ";
                let itemRep = sys.GetOfferMeetupCount(item.id);
                let repTag = itemRep > 0 ? s" [VIP x\(itemRep)]" : "";
                let tag = itemQual ? "[READY]" : s"[R\(item.minRankTier)/BC\(item.minBedCred)]";
                let col = isSel
                    ? new HDRColor(1.0, 0.88, 0.30, 1.0)
                    : (itemQual ? new HDRColor(0.90, 0.96, 1.0, 1.0) : new HDRColor(0.68, 0.70, 0.78, 1.0));

                let row = this.CreateText(
                    s"\(prefix)\(itemNpcName) [\(item.clientTier)]\(repTag) — +€$\(item.vipBonusEddies) \(tag)",
                    30,
                    col
                );
                row.Reparent(this.m_contactInboxContainer);
                i += 1;
            }
        }
    }


    // ========================================================================
    // SECTION: RanksIncomeTabs.reds
    // ========================================================================


    private func BuildRanksPage(parent: ref<inkVerticalPanel>) -> Void {
        let page = new inkVerticalPanel();
        page.SetName(n"RanksPage");
        page.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 14.0));
        page.SetVisible(false);
        page.Reparent(parent);
        this.m_ranksPage = page;

        let rankProgressText = this.CreateText("", 30, new HDRColor(1.0, 0.88, 0.35, 1.0));
        rankProgressText.SetWrapping(true, 1840.0);
        rankProgressText.Reparent(page);
        this.m_rankProgressText = rankProgressText;

        let ranksBarOuter = new inkCanvas();
        ranksBarOuter.SetSize(new Vector2(1840.0, 18.0));
        ranksBarOuter.Reparent(page);

        let ranksBarTrack = new inkRectangle();
        ranksBarTrack.SetAnchor(inkEAnchor.Fill);
        ranksBarTrack.SetTintColor(new HDRColor(0.18, 0.16, 0.28, 1.0));
        ranksBarTrack.Reparent(ranksBarOuter);

        let ranksBarFill = new inkRectangle();
        ranksBarFill.SetAnchor(inkEAnchor.TopLeft);
        ranksBarFill.SetSize(new Vector2(0.0, 18.0));
        ranksBarFill.SetTintColor(new HDRColor(0.95, 0.22, 0.62, 1.0));
        ranksBarFill.Reparent(ranksBarOuter);
        this.m_ranksBarFill = ranksBarFill;

        // Main 2-Column Glass Cards: Leaderboard (Left) + Paginated Roadmap (Right)
        let colsRow = new inkHorizontalPanel();
        colsRow.SetChildMargin(new inkMargin(0.0, 0.0, 24.0, 0.0));
        colsRow.Reparent(page);

        // LEFT CARD: Night City Leaderboard (730x620)
        let lbOuter = new inkCanvas();
        lbOuter.SetSize(new Vector2(730.0, 620.0));
        lbOuter.Reparent(colsRow);

        let lbBorder = new inkRectangle();
        lbBorder.SetAnchor(inkEAnchor.Fill);
        lbBorder.SetTintColor(new HDRColor(0.95, 0.78, 0.25, 0.70));
        lbBorder.Reparent(lbOuter);

        let lbInner = new inkCanvas();
        lbInner.SetAnchor(inkEAnchor.Fill);
        lbInner.SetMargin(new inkMargin(3.0, 3.0, 3.0, 3.0));
        lbInner.Reparent(lbOuter);

        let lbBg = new inkRectangle();
        lbBg.SetAnchor(inkEAnchor.Fill);
        lbBg.SetTintColor(new HDRColor(0.06, 0.04, 0.12, 0.96));
        lbBg.Reparent(lbInner);

        let leftCol = new inkVerticalPanel();
        leftCol.SetAnchor(inkEAnchor.Fill);
        leftCol.SetMargin(new inkMargin(20.0, 16.0, 20.0, 16.0));
        leftCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 10.0));
        leftCol.Reparent(lbInner);

        let lbHeader = this.CreateText("NIGHT CITY LEADERBOARD", 34, new HDRColor(1.0, 0.88, 0.35, 1.0));
        lbHeader.Reparent(leftCol);

        let lbContainer = new inkVerticalPanel();
        lbContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 8.0));
        lbContainer.Reparent(leftCol);
        this.m_leaderboardContainer = lbContainer;

        // RIGHT CARD: Creator Ranks & Perks Roadmap (1086x620)
        let rmOuter = new inkCanvas();
        rmOuter.SetSize(new Vector2(1086.0, 620.0));
        rmOuter.Reparent(colsRow);

        let rmBorder = new inkRectangle();
        rmBorder.SetAnchor(inkEAnchor.Fill);
        rmBorder.SetTintColor(new HDRColor(0.35, 0.85, 0.96, 0.80));
        rmBorder.Reparent(rmOuter);

        let rmInner = new inkCanvas();
        rmInner.SetAnchor(inkEAnchor.Fill);
        rmInner.SetMargin(new inkMargin(3.0, 3.0, 3.0, 3.0));
        rmInner.Reparent(rmOuter);

        let rmBg = new inkRectangle();
        rmBg.SetAnchor(inkEAnchor.Fill);
        rmBg.SetTintColor(new HDRColor(0.06, 0.04, 0.12, 0.96));
        rmBg.Reparent(rmInner);

        let rightCol = new inkVerticalPanel();
        rightCol.SetAnchor(inkEAnchor.Fill);
        rightCol.SetMargin(new inkMargin(22.0, 14.0, 22.0, 14.0));
        rightCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 12.0));
        rightCol.Reparent(rmInner);

        // Roadmap Header + Page Toggle Buttons (TIERS 1-5 / TIERS 6-10)
        let rmHeaderRow = new inkHorizontalPanel();
        rmHeaderRow.SetChildMargin(new inkMargin(0.0, 0.0, 16.0, 0.0));
        rmHeaderRow.Reparent(rightCol);

        let roadmapHeader = this.CreateText("CREATOR RANKS & PERKS ROADMAP", 34, new HDRColor(0.40, 0.95, 1.0, 1.0));
        roadmapHeader.SetMargin(new inkMargin(0.0, 8.0, 24.0, 0.0));
        roadmapHeader.Reparent(rmHeaderRow);

        let p1Btn = this.CreateTabButton("TIERS 1-5", n"OnRoadmapPage1", 175.0);
        p1Btn.SetSize(new Vector2(175.0, 50.0));
        this.m_roadmapPage1Bg = p1Btn.GetWidget(n"Bg") as inkRectangle;
        p1Btn.Reparent(rmHeaderRow);

        let p2Btn = this.CreateTabButton("TIERS 6-10", n"OnRoadmapPage2", 185.0);
        p2Btn.SetSize(new Vector2(185.0, 50.0));
        this.m_roadmapPage2Bg = p2Btn.GetWidget(n"Bg") as inkRectangle;
        p2Btn.Reparent(rmHeaderRow);

        let roadmapContainer = new inkVerticalPanel();
        roadmapContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 10.0));
        roadmapContainer.Reparent(rightCol);
        this.m_rankRoadmapContainer = roadmapContainer;

        // BOTTOM FULL-WIDTH CARD: Negotiable Affection Rank Synergy (1840x126)
        let naOuter = new inkCanvas();
        naOuter.SetSize(new Vector2(1840.0, 126.0));
        naOuter.Reparent(page);

        let naBorder = new inkRectangle();
        naBorder.SetAnchor(inkEAnchor.Fill);
        naBorder.SetTintColor(new HDRColor(0.26, 0.88, 0.58, 0.75));
        naBorder.Reparent(naOuter);

        let naInner = new inkCanvas();
        naInner.SetAnchor(inkEAnchor.Fill);
        naInner.SetMargin(new inkMargin(3.0, 3.0, 3.0, 3.0));
        naInner.Reparent(naOuter);

        let naBg = new inkRectangle();
        naBg.SetAnchor(inkEAnchor.Fill);
        naBg.SetTintColor(new HDRColor(0.06, 0.04, 0.12, 0.96));
        naBg.Reparent(naInner);

        let naCol = new inkVerticalPanel();
        naCol.SetAnchor(inkEAnchor.Fill);
        naCol.SetMargin(new inkMargin(20.0, 12.0, 20.0, 12.0));
        naCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 6.0));
        naCol.Reparent(naInner);

        let naHeader = this.CreateText("NEGOTIABLE AFFECTION RANK SYNERGY", 28, new HDRColor(0.30, 0.98, 0.65, 1.0));
        naHeader.Reparent(naCol);
        this.m_ranksNAHeader = naHeader;

        let naText = this.CreateText("", 25, new HDRColor(0.96, 1.0, 0.98, 1.0));
        naText.Reparent(naCol);
        this.m_ranksNAText = naText;

        let naSubText = this.CreateText("", 24, new HDRColor(0.84, 0.94, 1.0, 1.0));
        naSubText.Reparent(naCol);
        this.m_ranksNASubText = naSubText;
    }

    // ------------------------------------------------------------------------
    // PAGE 4: INCOME (OCS EARNINGS + NEGOTIABLE AFFECTION CAREER & BONUSES)
    // ------------------------------------------------------------------------

    private func BuildIncomePage(parent: ref<inkVerticalPanel>) -> Void {
        let page = new inkVerticalPanel();
        page.SetName(n"IncomePage");
        page.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 22.0));
        page.SetVisible(false);
        page.Reparent(parent);
        this.m_incomePage = page;

        let payoutRow = new inkHorizontalPanel();
        payoutRow.SetChildMargin(new inkMargin(0.0, 0.0, 36.0, 0.0));
        payoutRow.Reparent(page);

        let pendingText = this.CreateText("PENDING PAYOUT: €$0", 44, new HDRColor(0.30, 0.98, 0.65, 1.0));
        pendingText.Reparent(payoutRow);
        this.m_incomePendingText = pendingText;

        let claimBtn = this.CreateButton("CLAIM EDDIES", n"OnClaimEddies", new HDRColor(0.06, 0.46, 0.30, 1.0), 340.0);
        claimBtn.Reparent(payoutRow);

        let incomeStatus = this.CreateText("Cash out your Only CyberSkanks earnings anytime.", 30, new HDRColor(0.90, 0.92, 0.98, 1.0));
        incomeStatus.Reparent(page);
        this.m_incomeStatusText = incomeStatus;

        let colsRow = new inkHorizontalPanel();
        colsRow.SetChildMargin(new inkMargin(0.0, 0.0, 80.0, 0.0));
        colsRow.Reparent(page);

        let ocsCol = new inkVerticalPanel();
        ocsCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 14.0));
        ocsCol.Reparent(colsRow);

        let ocsHeader = this.CreateText("ONLY CYBERSKANKS INCOME", 40, new HDRColor(1.0, 0.30, 0.68, 1.0));
        ocsHeader.Reparent(ocsCol);

        let ocsContainer = new inkVerticalPanel();
        ocsContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 12.0));
        ocsContainer.Reparent(ocsCol);
        this.m_incomeOCSContainer = ocsContainer;

        let naCol = new inkVerticalPanel();
        naCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 14.0));
        naCol.Reparent(colsRow);

        let naHeader = this.CreateText("NEGOTIABLE AFFECTION INCOME", 40, new HDRColor(0.30, 0.98, 0.65, 1.0));
        naHeader.Reparent(naCol);

        let naContainer = new inkVerticalPanel();
        naContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 12.0));
        naContainer.Reparent(naCol);
        this.m_incomeNAContainer = naContainer;

        // Visual Progress Bars for Next Rank & Next BedCred Level
        let incRankLabel = this.CreateText("", 28, new HDRColor(1.0, 0.88, 0.35, 1.0));
        incRankLabel.SetMargin(new inkMargin(0.0, 14.0, 0.0, 0.0));
        incRankLabel.Reparent(page);
        this.m_incomeRankBarLabel = incRankLabel;

        let incRankOuter = new inkCanvas();
        incRankOuter.SetSize(new Vector2(1240.0, 22.0));
        incRankOuter.Reparent(page);

        let incRankTrack = new inkRectangle();
        incRankTrack.SetAnchor(inkEAnchor.Fill);
        incRankTrack.SetTintColor(new HDRColor(0.18, 0.16, 0.28, 1.0));
        incRankTrack.Reparent(incRankOuter);

        let incRankFill = new inkRectangle();
        incRankFill.SetAnchor(inkEAnchor.TopLeft);
        incRankFill.SetSize(new Vector2(0.0, 22.0));
        incRankFill.SetTintColor(new HDRColor(0.95, 0.22, 0.62, 1.0));
        incRankFill.Reparent(incRankOuter);
        this.m_incomeRankBarFill = incRankFill;

        let incBCLabel = this.CreateText("", 26, new HDRColor(0.30, 0.98, 0.65, 1.0));
        incBCLabel.SetMargin(new inkMargin(0.0, 8.0, 0.0, 0.0));
        incBCLabel.SetVisible(false);
        incBCLabel.Reparent(page);
        this.m_incomeBCBarLabel = incBCLabel;

        let incBCOuter = new inkCanvas();
        incBCOuter.SetSize(new Vector2(1240.0, 22.0));
        incBCOuter.SetVisible(false);
        incBCOuter.Reparent(page);
        this.m_incomeBCBarOuter = incBCOuter;

        let incBCTrack = new inkRectangle();
        incBCTrack.SetAnchor(inkEAnchor.Fill);
        incBCTrack.SetTintColor(new HDRColor(0.18, 0.16, 0.28, 1.0));
        incBCTrack.Reparent(incBCOuter);

        let incBCFill = new inkRectangle();
        incBCFill.SetAnchor(inkEAnchor.TopLeft);
        incBCFill.SetSize(new Vector2(0.0, 22.0));
        incBCFill.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
        incBCFill.Reparent(incBCOuter);
        this.m_incomeBCBarFill = incBCFill;
    }

    // ========================================================================
    // WIDGET FACTORIES & PHOTO FILTER HELPERS
    // ========================================================================

    protected cb func OnClaimEddies(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if IsDefined(sys) {
                let claimed = sys.ClaimPendingEddies();
                let msg = claimed > 0
                    ? s"Transferred €$\(claimed) to your account!"
                    : "No pending eddies to claim yet. Upload a photo first!";
                let col = claimed > 0
                    ? new HDRColor(0.30, 0.98, 0.65, 1.0)
                    : new HDRColor(0.90, 0.92, 0.98, 1.0);

                if IsDefined(this.m_statusText) {
                    this.m_statusText.SetTintColor(col);
                    this.m_statusText.SetText(msg);
                }
                if IsDefined(this.m_incomeStatusText) {
                    this.m_incomeStatusText.SetTintColor(col);
                    this.m_incomeStatusText.SetText(msg);
                }
                this.RefreshUI();
            }
        }
        return true;
    }

    // ========================================================================
    // UI REFRESH
    // ========================================================================

    private func RefreshRanksPage(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        let rank = sys.GetCurrentRank();
        let pos = sys.GetLeaderboardPosition();

        if IsDefined(this.m_rankProgressText) {
            let streak = sys.GetUploadStreak();
            let streakLabel = streak > 0 ? s"   |   Original Streak: \(streak)x (+\(sys.GetStreakBonusPct())%)" : "";
            if sys.HasNextRank() {
                let nextRank = sys.GetNextRank();
                this.m_rankProgressText.SetTintColor(new HDRColor(1.0, 0.88, 0.35, 1.0));
                this.m_rankProgressText.SetText(
                    s"Active Perks: \(rank.perkSummary)\(streakLabel)   |   Next: \(nextRank.title) (\(sys.GetSubscribers())/\(nextRank.minSubscribers) subs, \(sys.GetOriginalUploadCount())/\(nextRank.minOriginals) originals, +€$\(nextRank.milestoneReward))"
                );
                if IsDefined(this.m_ranksBarFill) {
                    let ratio = ClampF(Cast<Float>(sys.GetSubscribers()) / Cast<Float>(Max(1, nextRank.minSubscribers)), 0.0, 1.0);
                    this.m_ranksBarFill.SetSize(new Vector2(1840.0 * ratio, 18.0));
                }
            } else {
                this.m_rankProgressText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                this.m_rankProgressText.SetText(
                    s"MAX RANK — \(rank.perkSummary)\(streakLabel)   |   Night City's #1 Creator!"
                );
                if IsDefined(this.m_ranksBarFill) {
                    this.m_ranksBarFill.SetSize(new Vector2(1840.0, 18.0));
                }
            }
        }

        if IsDefined(this.m_leaderboardContainer) {
            this.m_leaderboardContainer.RemoveAllChildren();
            let entries = sys.GetLeaderboard();
            for entry in entries {
                let color = entry.isPlayer
                    ? new HDRColor(1.0, 0.28, 0.70, 1.0)
                    : new HDRColor(0.92, 0.94, 0.98, 1.0);
                if entry.isPlayer && entry.position == 1 {
                    color = new HDRColor(1.0, 0.88, 0.25, 1.0);
                }

                let prefix = entry.isPlayer ? ">> " : "   ";
                let deltaNote = (!entry.isPlayer && entry.recentDelta > 0) ? s" (+\(entry.recentDelta))" : "";
                let row = this.CreateText(
                    s"\(prefix)#\(entry.position)  \(entry.handle)  —  \(entry.subscribers) subs\(deltaNote)  \(entry.rankBadge)",
                    25,
                    color
                );
                row.Reparent(this.m_leaderboardContainer);
            }
        }

        let naInstalled = NABridge.IsInstalled();
        if IsDefined(this.m_ranksNAHeader) {
            this.m_ranksNAHeader.SetVisible(true);
        }
        if IsDefined(this.m_ranksNAText) {
            if naInstalled {
                if NABridge.HasDollChipTier3Plus(this.m_game) {
                    let bedCredLv = NABridge.GetBedCredLevel(this.m_game);
                    let demandBonus = NABridge.GetClientDemandBonusPct(rank.tier);
                    let satBonus = NABridge.GetSatisfactionBonus(rank.tier);
                    this.m_ranksNAText.SetText(
                        s"BedCred Lv.\(bedCredLv)  |  Client Demand: +\(demandBonus)%  |  Satisfaction: +\(satBonus)"
                    );
                } else {
                    this.m_ranksNAText.SetText(
                        "NA BedCred Sync Locked (Install Tier 3+ DollChip) — Text Juli on your Holo-phone for your BedCred standing!"
                    );
                }
            } else {
                this.m_ranksNAText.SetText("Negotiable Affection mod not detected (optional synergy inactive).");
            }
        }
        if IsDefined(this.m_ranksNASubText) {
            if naInstalled {
                let womSubs = sys.GetWordOfMouthSubs();
                if sys.HasNextRank() {
                    let nextRank = sys.GetNextRank();
                    let nextPay = NABridge.GetPayoutBonusPct(nextRank.tier, pos);
                    let nextDemand = NABridge.GetClientDemandBonusPct(nextRank.tier);
                    let nextBC = NABridge.GetRankUpBedCredReward(nextRank.tier);
                    this.m_ranksNASubText.SetText(
                        s"Word-of-Mouth Shift Subs: +\(womSubs)  |  Next Rank NA Boost: +\(nextPay)% Pay, +\(nextDemand)% Demand, +\(nextBC) BedCred"
                    );
                } else {
                    this.m_ranksNASubText.SetText(
                        s"Word-of-Mouth Shift Subs: +\(womSubs)  |  #1 Celebrity Status Active across Night City!"
                    );
                }
            } else {
                this.m_ranksNASubText.SetText("Install Negotiable Affection to unlock Shift Pay, Client Demand & BedCred bonuses.");
            }
        }

        // Update Roadmap page toggle highlights
        let inactivePageTint = new HDRColor(0.18, 0.18, 0.28, 1.0);
        let activePageTint = new HDRColor(0.12, 0.44, 0.58, 1.0);
        if IsDefined(this.m_roadmapPage1Bg) {
            this.m_roadmapPage1Bg.SetTintColor(this.m_roadmapPage == 0 ? activePageTint : inactivePageTint);
        }
        if IsDefined(this.m_roadmapPage2Bg) {
            this.m_roadmapPage2Bg.SetTintColor(this.m_roadmapPage == 1 ? activePageTint : inactivePageTint);
        }

        if IsDefined(this.m_rankRoadmapContainer) {
            this.m_rankRoadmapContainer.RemoveAllChildren();
            let allRanks = CreatorProgression.GetAllRanks();
            let startIdx = (this.m_roadmapPage == 1) ? 5 : 0;
            let endIdx = Min(startIdx + 5, ArraySize(allRanks));
            let idx = startIdx;
            while idx < endIdx {
                let r = allRanks[idx];
                let stateTag = "[LOCKED]";
                let titleCol = new HDRColor(0.76, 0.78, 0.86, 1.0);
                let subCol = new HDRColor(0.62, 0.66, 0.76, 1.0);
                let borderCol = new HDRColor(0.28, 0.30, 0.44, 0.70);
                let fillCol = new HDRColor(0.05, 0.04, 0.10, 1.0);

                if r.tier == rank.tier {
                    stateTag = "[CURRENT]";
                    titleCol = new HDRColor(1.0, 0.88, 0.30, 1.0);
                    subCol = new HDRColor(0.98, 0.94, 0.78, 1.0);
                    borderCol = new HDRColor(1.0, 0.84, 0.25, 0.95);
                    fillCol = new HDRColor(0.14, 0.10, 0.04, 1.0);
                } else if r.tier < rank.tier {
                    stateTag = "[UNLOCKED]";
                    titleCol = new HDRColor(0.30, 0.98, 0.65, 1.0);
                    subCol = new HDRColor(0.76, 0.96, 0.88, 1.0);
                    borderCol = new HDRColor(0.22, 0.78, 0.52, 0.70);
                    fillCol = new HDRColor(0.04, 0.10, 0.08, 1.0);
                }

                // 2-line Rank Card (1036 x 92)
                let cardOuter = new inkCanvas();
                cardOuter.SetSize(new Vector2(1036.0, 92.0));
                cardOuter.Reparent(this.m_rankRoadmapContainer);

                let cardBorder = new inkRectangle();
                cardBorder.SetAnchor(inkEAnchor.Fill);
                cardBorder.SetTintColor(borderCol);
                cardBorder.Reparent(cardOuter);

                let cardInner = new inkCanvas();
                cardInner.SetAnchor(inkEAnchor.Fill);
                cardInner.SetMargin(new inkMargin(2.0, 2.0, 2.0, 2.0));
                cardInner.Reparent(cardOuter);

                let cardBg = new inkRectangle();
                cardBg.SetAnchor(inkEAnchor.Fill);
                cardBg.SetTintColor(fillCol);
                cardBg.Reparent(cardInner);

                let cardCol = new inkVerticalPanel();
                cardCol.SetAnchor(inkEAnchor.Fill);
                cardCol.SetMargin(new inkMargin(16.0, 10.0, 16.0, 8.0));
                cardCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 4.0));
                cardCol.Reparent(cardInner);

                let milestoneStr = r.milestoneReward > 0 ? s"   |   Milestone: +€$\(r.milestoneReward)" : "";
                let line1 = this.CreateText(
                    s"\(stateTag)  R\(r.tier): \(r.title)   —   \(r.payoutMultiplierPct)% Payout\(milestoneStr)",
                    26,
                    titleCol
                );
                line1.Reparent(cardCol);

                let reqStr = r.tier == 1
                    ? "Req: Starting Rank"
                    : s"Req: \(r.minSubscribers) Subs, \(r.minOriginals) Originals";
                let detailStr = "";
                if naInstalled && r.tier >= 2 {
                    let naPay = NABridge.GetPayoutBonusPct(r.tier, 2);
                    let naDemand = NABridge.GetClientDemandBonusPct(r.tier);
                    let naBC = NABridge.GetRankUpBedCredReward(r.tier);
                    detailStr = s"NA: +\(naPay)% Pay, +\(naDemand)% Demand, +\(naBC) BC";
                } else {
                    detailStr = r.perkSummary;
                }

                let line2 = this.CreateText(
                    s"\(reqStr)   |   \(detailStr)",
                    22,
                    subCol
                );
                line2.Reparent(cardCol);

                idx += 1;
            }
        }
    }

    private func RefreshIncomePage(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        let rank = sys.GetCurrentRank();
        let pos = sys.GetLeaderboardPosition();
        let pending = sys.GetPendingEddies();
        let ocsLifetime = sys.GetTotalEarned();
        let totalUploads = sys.GetTotalUploadCount();
        let originals = sys.GetOriginalUploadCount();
        let avgPerUpload = totalUploads > 0 ? ((ocsLifetime + pending) / totalUploads) : 0;

        if IsDefined(this.m_incomePendingText) {
            this.m_incomePendingText.SetText(s"PENDING PAYOUT: €$\(pending)");
        }

        if IsDefined(this.m_incomeOCSContainer) {
            this.m_incomeOCSContainer.RemoveAllChildren();

            this.AddIncomeLine(this.m_incomeOCSContainer, s"Lifetime Cashed Out:   €$\(ocsLifetime)", new HDRColor(1.0, 1.0, 1.0, 1.0));
            this.AddIncomeLine(this.m_incomeOCSContainer, s"Unclaimed Pending:     €$\(pending)", new HDRColor(0.30, 0.98, 0.65, 1.0));
            this.AddIncomeLine(this.m_incomeOCSContainer, s"Total Uploads:         \(totalUploads)  (\(originals) Original Captures)", new HDRColor(0.90, 0.94, 1.0, 1.0));
            this.AddIncomeLine(this.m_incomeOCSContainer, s"Avg Earned / Upload:   €$\(avgPerUpload)", new HDRColor(0.90, 0.94, 1.0, 1.0));
            this.AddIncomeLine(this.m_incomeOCSContainer, s"Rank Payout Scale:     \(rank.payoutMultiplierPct)%  (\(rank.badge) \(rank.title))", new HDRColor(1.0, 0.88, 0.35, 1.0));
            this.AddIncomeLine(this.m_incomeOCSContainer, s"Original Streak:       \(sys.GetUploadStreak())x  (+\(sys.GetStreakBonusPct())% Bonus)", new HDRColor(1.0, 0.88, 0.35, 1.0));
            this.AddIncomeLine(this.m_incomeOCSContainer, s"Tip Chance Bonus:      +\(rank.tipChanceBonus)% from Rank", new HDRColor(0.40, 0.95, 1.0, 1.0));
            this.AddIncomeLine(this.m_incomeOCSContainer, s"Rival Collabs Done:    \(sys.GetCompletedCollabsCount()) / 5", new HDRColor(1.0, 0.35, 0.78, 1.0));
            this.AddIncomeLine(this.m_incomeOCSContainer, s"SFW / NSFW Drops:      \(sys.GetSFWUploadCount()) SFW / \(sys.GetNSFWUploadCount()) NSFW  (\(sys.GetCompletedWhaleRequestsCount()) Whale Requests)", new HDRColor(1.0, 0.88, 0.35, 1.0));
        }

        if IsDefined(this.m_incomeNAContainer) {
            this.m_incomeNAContainer.RemoveAllChildren();

            if NABridge.IsInstalled() {
                if NABridge.HasDollChipTier3Plus(this.m_game) {
                    let naEarnings = NABridge.GetTotalNAEarnings(this.m_game);
                    let combined = Cast<Int64>(ocsLifetime + pending) + naEarnings;
                    let shifts = NABridge.GetTotalShifts(this.m_game);
                    let goodShifts = NABridge.GetGoodShifts(this.m_game);
                    let successPct = shifts > 0 ? ((goodShifts * 100) / shifts) : 0;
                    let bcLv = NABridge.GetBedCredLevel(this.m_game);
                    let bcProg = NABridge.GetBedCredProgress(this.m_game);
                    let bcThresh = NABridge.GetBedCredThreshold(this.m_game);
                    let naFameBonus = sys.GetNAFameBonusEarned();
                    let womSubs = sys.GetWordOfMouthSubs();
                    let hygienePct = NABridge.GetHygienePct(this.m_game);

                    this.AddIncomeLine(this.m_incomeNAContainer, s"Combined Hustle Total: €$\(combined)", new HDRColor(1.0, 0.88, 0.35, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, s"NA Shift Earnings:     €$\(naEarnings)", new HDRColor(1.0, 1.0, 1.0, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, s"OCS Fame Bonus Paid:   €$\(naFameBonus)", new HDRColor(0.30, 0.98, 0.65, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, s"Shifts Worked:         \(shifts)  (\(goodShifts) Good — \(successPct)%)", new HDRColor(0.90, 0.94, 1.0, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, s"BedCred Standing:      Lv.\(bcLv)  (\(bcProg)/\(bcThresh) BC)", new HDRColor(0.40, 0.95, 1.0, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, s"Word-of-Mouth Subs:    +\(womSubs) subs from NA shifts", new HDRColor(1.0, 0.35, 0.72, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, s"VIP Meetups Done:      \(sys.GetCompletedMeetupsCount()) completed", new HDRColor(1.0, 0.88, 0.35, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, s"Hygiene Status:        \(hygienePct)%", new HDRColor(0.40, 0.95, 1.0, 1.0));

                    if IsDefined(this.m_incomeBCBarLabel) {
                        this.m_incomeBCBarLabel.SetVisible(true);
                        let bcPct = Cast<Int32>(ClampF(Cast<Float>(bcProg) / Cast<Float>(Max(1, bcThresh)), 0.0, 1.0) * 100.0);
                        this.m_incomeBCBarLabel.SetText(s"Negotiable Affection BedCred Progress — Lv.\(bcLv) (\(bcProg)/\(bcThresh) BC, \(bcPct)%)");
                    }
                    if IsDefined(this.m_incomeBCBarOuter) {
                        this.m_incomeBCBarOuter.SetVisible(true);
                    }
                    if IsDefined(this.m_incomeBCBarFill) {
                        let bcRatio = ClampF(Cast<Float>(bcProg) / Cast<Float>(Max(1, bcThresh)), 0.0, 1.0);
                        this.m_incomeBCBarFill.SetSize(new Vector2(1240.0 * bcRatio, 22.0));
                    }
                } else {
                    this.AddIncomeLine(this.m_incomeNAContainer, "NA Career & BedCred Sync:  [LOCKED — Tier 3+ DollChip Required]", new HDRColor(1.0, 0.78, 0.30, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, "Install a Tier 3+ (Rare or higher) DollChip cyberware to sync your", new HDRColor(0.90, 0.94, 1.0, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, "Negotiable Affection BedCred, shifts, and career stats right here.", new HDRColor(0.90, 0.94, 1.0, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, "Until then, contact Juli on your Holo-phone (T -> Messages -> Juli)", new HDRColor(0.40, 0.95, 1.0, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, "for your BedCred level, body count, reviews, earnings & top patrons!", new HDRColor(0.40, 0.95, 1.0, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, s"VIP Meetups Done:      \(sys.GetCompletedMeetupsCount()) completed", new HDRColor(1.0, 0.88, 0.35, 1.0));

                    if IsDefined(this.m_incomeBCBarLabel) {
                        this.m_incomeBCBarLabel.SetVisible(false);
                    }
                    if IsDefined(this.m_incomeBCBarOuter) {
                        this.m_incomeBCBarOuter.SetVisible(false);
                    }
                }
            } else {
                this.AddIncomeLine(this.m_incomeNAContainer, "Negotiable Affection mod is not installed.", new HDRColor(0.80, 0.82, 0.90, 1.0));
                this.AddIncomeLine(this.m_incomeNAContainer, "Install Negotiable Affection to track combined shift income,", new HDRColor(0.75, 0.78, 0.88, 1.0));
                this.AddIncomeLine(this.m_incomeNAContainer, "BedCred progress, and Only CyberSkanks fame payouts here!", new HDRColor(0.75, 0.78, 0.88, 1.0));
                if IsDefined(this.m_incomeBCBarLabel) {
                    this.m_incomeBCBarLabel.SetVisible(false);
                }
                if IsDefined(this.m_incomeBCBarOuter) {
                    this.m_incomeBCBarOuter.SetVisible(false);
                }
            }
        }

        // Next Creator Rank progress bar on Income page
        if sys.HasNextRank() {
            let nextRank = sys.GetNextRank();
            let subs = sys.GetSubscribers();
            let ratio = ClampF(Cast<Float>(subs) / Cast<Float>(Max(1, nextRank.minSubscribers)), 0.0, 1.0);
            let pct = Cast<Int32>(ratio * 100.0);
            if IsDefined(this.m_incomeRankBarLabel) {
                this.m_incomeRankBarLabel.SetText(
                    s"Creator Rank Progress — Next: \(nextRank.title) (\(subs)/\(nextRank.minSubscribers) subs, \(pct)%, Reward: +€$\(nextRank.milestoneReward))"
                );
            }
            if IsDefined(this.m_incomeRankBarFill) {
                this.m_incomeRankBarFill.SetSize(new Vector2(1240.0 * ratio, 22.0));
            }
        } else {
            if IsDefined(this.m_incomeRankBarLabel) {
                this.m_incomeRankBarLabel.SetText(s"Creator Rank Progress — MAX RANK \(rank.badge) \(rank.title) (100%)");
            }
            if IsDefined(this.m_incomeRankBarFill) {
                this.m_incomeRankBarFill.SetSize(new Vector2(1240.0, 22.0));
            }
        }
    }

    private func AddIncomeLine(container: wref<inkVerticalPanel>, text: String, color: HDRColor) -> Void {
        let row = this.CreateText(text, 32, color);
        row.Reparent(container);
    }

}
