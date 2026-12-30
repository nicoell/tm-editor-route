// TODO: These could actually be done with a proper callback system using fundefs

namespace GameState
{
	bool bHasActiveRun = false;
	uint32 RespawnCounterBaseline = 0;

	void OnEditorEnter()
	{
		RUtils::DebugTrace("OnEditorEnter");
	}
	void OnEditorLeave()
	{
		RUtils::DebugTrace("OnEditorLeave");
		CleanupAll();
	}
	void OnPlayInEditorEnter()
	{
		RUtils::DebugTrace("OnPlayInEditorEnter");
		
		if (Setting_Recorder_ClearTrailsOnPlay)
		{
			CleanupRuntime();
		}
		else
		{
			CleanupRuntimeKeepRoutes();
		}
	}
	void OnPlayInEditorLeave()
	{
		RUtils::DebugTrace("OnPlayInEditorLeave");
		InitRuntime();
		if (Setting_Filter_FilterTrailsAfterPlay)
		{
			RouteFilter::HideFilteredRoutes();
		}
		if (Setting_Filter_DeleteFilteredTrailsAfterPlay)
		{
			RouteFilter::DeleteFilteredRoutes();
		}
		bHasActiveRun = false;
	}

	void OnStartRun()
	{
		RUtils::DebugTrace("OnStartRun");
		GameState::ResetRespawnCounter();
		RespawnCounterBaseline = GameState::State::NumRespawns;
		RouteContainer::AdvanceRoute();
		bHasActiveRun = true;
	}

	void OnRetireRun()
	{
		if (!bHasActiveRun) { return; }
		bHasActiveRun = false;
		RUtils::DebugTrace("OnRetireRun");
		GameState::ResetRespawnCounter();
		if (RouteContainer::HasRoutes())
		{
			auto route = RouteContainer::GetCurrentRoute();
			const uint32 currentRespawns = GameState::State::NumRespawns;
			route.RespawnCount = currentRespawns >= RespawnCounterBaseline
				? currentRespawns - RespawnCounterBaseline
				: 0;
		}
	}

	void OnFinishRun()
	{
		RUtils::DebugTrace("OnFinishRun");
	}

	void OnRespawnRun()
	{
		RUtils::DebugTrace("OnRespawnRun");
		RouteRecorder::State::bRequestDiscontinuousEntry = true;
	}

	// ---------------------------------------------------------------
	// Bundled Helpers
	// ---------------------------------------------------------------

	void InitRuntime()
	{
		RouteContainer::FinalizeRoutes();
		RouteContainer::CacheStats();
		RouteTime::Init();
		RouteRenderer::bDebug = true;
		RUtils::DebugTrace("InitRuntime");
		EditorRouteUI::SelectRoute(0, RouteSpectrum::ESpectrumType::Default);
		EditorRouteUI::TabGeneral::Ctx::bForceReselect = true;
		
	}

	void CleanupRuntime()
	{
		RouteContainer::Reset();
		RouteTime::Reset();
		RouteSpectrum::ResetRuntime();
		RouteRenderer::Reset();
	}

	void CleanupRuntimeKeepRoutes()
	{
		RouteContainer::Table::Reset();
		RouteTime::Reset();
		RouteSpectrum::ResetRuntime();
		RouteRenderer::Reset();
	}

	void CleanupAll()
	{
		RouteContainer::Reset();
		RouteTime::Reset();
		RouteSpectrum::ResetAll();
		RouteRenderer::Reset();
	}
}