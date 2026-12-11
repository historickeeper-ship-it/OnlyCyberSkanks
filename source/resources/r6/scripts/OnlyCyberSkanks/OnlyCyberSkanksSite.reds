module OnlyCyberSkanks

import BrowserExtension.DataStructures.*
import BrowserExtension.Classes.*
import BrowserExtension.System.*
import OnlyCyberSkanks.Data.*
import OnlyCyberSkanks.UI.*

public class OnlyCyberSkanksSiteListener extends BrowserEventsListener {
    private let m_game: GameInstance;
    private let m_requestsHandler: wref<inkISystemRequestsHandler>;
    private let m_gallery: ref<PhotoGalleryBridge>;
    private let m_pageController: ref<OnlyCyberSkanksPageController>;

    public func Init(logic: ref<BrowserGameController>) -> Void {
        super.Init(logic);
        this.m_game = this.m_deviceObject.GetGame();
        this.m_requestsHandler = logic.GetSystemRequestsHandler();

        this.m_siteData.address = "NETdir://onlycyberskanks.net";
        this.m_siteData.shortName = "Only CyberSkanks";
        this.m_siteData.iconAtlasPath = r"onlycyberskanks\\gui\\icons\\ocs_site_icon.inkatlas";
        this.m_siteData.iconTexturePart = n"ocs_logo";

        // Seed from session cache only on PC init (no eager disk scan on unrelated computers;
        // disk scan runs lazily when the player actually opens Only CyberSkanks).
        this.m_gallery = new PhotoGalleryBridge();
        this.m_gallery.Initialize(this.m_game, this.m_requestsHandler, null, n"", false);
    }

    public func Uninit() -> Void {
        if IsDefined(this.m_pageController) {
            this.m_pageController.Shutdown();
            this.m_pageController = null;
        }
        if IsDefined(this.m_gallery) {
            this.m_gallery.Shutdown();
            this.m_gallery = null;
        }
        this.m_requestsHandler = null;
        super.Uninit();
    }

    public func GetWebPage(address: String) -> ref<inkCompoundWidget> {
        if IsDefined(this.m_pageController) {
            this.m_pageController.Shutdown();
            this.m_pageController = null;
        }

        let root = new inkCanvas();
        root.SetName(n"OnlyCyberSkanksRoot");
        root.SetAnchor(inkEAnchor.Fill);

        this.m_pageController = new OnlyCyberSkanksPageController();
        root.AttachController(this.m_pageController);
        this.m_pageController.Initialize(this.m_game, this.m_requestsHandler, this.m_gallery, root);

        return root;
    }
}

@addField(BrowserGameController)
private let m_onlyCyberSkanksListener: ref<OnlyCyberSkanksSiteListener>;

// Allow Only CyberSkanks only on real static in-world desktop computers.
// Blocks handheld / portable / pocket / virtual PC mods (which attach to PlayerPuppet,
// null, vehicles, or dynamically spawned computer entities).
@addMethod(BrowserGameController)
private func OCS_IsRealWorldComputer() -> Bool {
    let owner = this.GetOwnerEntity() as GameObject;
    if !IsDefined(owner) {
        return false;
    }

    let computer = owner as Computer;
    if !IsDefined(computer) {
        return false;
    }

    if EntityID.IsDynamic(computer.GetEntityID()) {
        return false;
    }

    let game = computer.GetGame();
    let player = GetPlayer(game);
    if IsDefined(player) && VehicleComponent.IsMountedToVehicle(game, player.GetEntityID()) {
        return false;
    }

    return true;
}

@wrapMethod(BrowserGameController)
protected cb func OnInitialize() -> Bool {
    let ret: Bool = wrappedMethod();

    if this.OCS_IsRealWorldComputer() {
        this.m_onlyCyberSkanksListener = new OnlyCyberSkanksSiteListener();
        this.m_onlyCyberSkanksListener.Init(this);
    }
    return ret;
}

@wrapMethod(BrowserGameController)
protected cb func OnUninitialize() -> Bool {
    if IsDefined(this.m_onlyCyberSkanksListener) {
        this.m_onlyCyberSkanksListener.Uninit();
        this.m_onlyCyberSkanksListener = null;
    }

    return wrappedMethod();
}
