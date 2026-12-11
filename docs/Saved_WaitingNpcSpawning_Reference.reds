// ============================================================================
// ARCHIVED REFERENCE: Waiting NPC Spawning for Only CyberSkanks Meetups
// Saved from NegotiableAffectionBridge.reds (not compiled by Redscript).
// ============================================================================

// --- Fields on OnlyCyberSkanksNASyncSystem ---
// private let m_hasWaitingNpc: Bool;
// private let m_waitingNpcId: EntityID;
// private let m_waitingNpcProtected: Bool;

// --- Cleanup ---
// private func ClearWaitingNpc() -> Void {
//     let game = this.GetGameInstance();
//     if this.m_inputRegistered {
//         let player = GetPlayer(game);
//         if IsDefined(player) {
//             player.UnregisterInputListener(this);
//         }
//         this.m_inputRegistered = false;
//     }
//     if this.m_hasWaitingNpc {
//         if EntityID.IsDefined(this.m_waitingNpcId) {
//             GameInstance.GetGodModeSystem(game).RemoveGodMode(this.m_waitingNpcId, gameGodModeType.Invulnerable, n"OnlyCyberSkanksMeetup");
//             GameInstance.GetDynamicEntitySystem().DeleteEntity(this.m_waitingNpcId);
//         }
//         this.m_hasWaitingNpc = false;
//         this.m_waitingNpcProtected = false;
//     }
// }

// --- Spawning ---
// private func SpawnWaitingNpc(game: GameInstance) -> Void {
//     if this.m_hasWaitingNpc || this.m_bookedSubd <= 0 || this.m_bookedClientID <= 0 {
//         return;
//     }
//
//     let player = GetPlayer(game);
//     if IsDefined(player) {
//         let playerPos = player.GetWorldPosition();
//         let snapped = this.SnapToSafeGround(game, player, this.m_bookedPos, playerPos.Z);
//         if Vector4.Distance(snapped, this.m_bookedPos) > 0.5 {
//             this.m_bookedPos = snapped;
//             this.m_bookedPosX = snapped.X;
//             this.m_bookedPosY = snapped.Y;
//             this.m_bookedPosZ = snapped.Z;
//             this.RegisterMeetupPins(game);
//         }
//     }
//
//     let clientData = NAClients.GetData(this.m_bookedSubd, this.m_bookedClientID);
//     let spawnOrient = EulerAngles.ToQuat(new EulerAngles());
//     if IsDefined(player) {
//         let toPlayer = player.GetWorldPosition() - this.m_bookedPos;
//         toPlayer.Z = 0.0;
//         if Vector4.LengthSquared(toPlayer) > 0.01 {
//             spawnOrient = Quaternion.BuildFromDirectionVector(Vector4.Normalize(toPlayer));
//         }
//     }
//
//     let spec = new DynamicEntitySpec();
//     spec.recordID = TDBID.IsValid(clientData.recordID)
//         ? clientData.recordID
//         : (clientData.isMale ? t"Character.na_rich_ma" : t"Character.na_rich_wa");
//     spec.appearanceName = clientData.appearance;
//     spec.position = this.m_bookedPos;
//     spec.orientation = spawnOrient;
//     spec.persistState = true;
//     spec.persistSpawn = false;
//     spec.alwaysSpawned = true;
//     spec.spawnInView = true;
//     spec.tags = [n"OnlyCyberSkanksMeetup"];
//
//     let entityID = GameInstance.GetDynamicEntitySystem().CreateEntity(spec);
//     if EntityID.IsDefined(entityID) {
//         this.m_waitingNpcId = entityID;
//         this.m_hasWaitingNpc = true;
//         this.m_waitingNpcProtected = false;
//         this.RegisterInteractInput(game);
//         NALog.Info(s"OnlyCyberSkanks: Spawned waiting NPC \(this.m_bookedNpcName) at \(this.m_bookedSpotName) (\(this.m_bookedPos.X), \(this.m_bookedPos.Y), \(this.m_bookedPos.Z)).");
//     }
// }

// --- Invulnerability + Friendly Attitude (inside OnMeetupMonitorTick) ---
// if this.m_hasWaitingNpc && !this.m_waitingNpcProtected {
//     let npcEnt = GameInstance.FindEntityByID(game, this.m_waitingNpcId);
//     if IsDefined(npcEnt) {
//         GameInstance.GetGodModeSystem(game).AddGodMode(this.m_waitingNpcId, gameGodModeType.Invulnerable, n"OnlyCyberSkanksMeetup");
//         let npc = npcEnt as NPCPuppet;
//         if IsDefined(npc) {
//             let npcAtt = npc.GetAttitudeAgent();
//             let playerAtt = player.GetAttitudeAgent();
//             if IsDefined(npcAtt) {
//                 npcAtt.SetAttitudeGroup(n"player");
//                 if IsDefined(playerAtt) {
//                     npcAtt.SetAttitudeTowards(playerAtt, EAIAttitude.AIA_Friendly);
//                     playerAtt.SetAttitudeTowards(npcAtt, EAIAttitude.AIA_Friendly);
//                 }
//             }
//         }
//         this.m_waitingNpcProtected = true;
//     }
// }
