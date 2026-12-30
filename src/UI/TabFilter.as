namespace EditorRouteUI
{
	// ---------------------------------------------------------------
	// Filter Tab
	// ---------------------------------------------------------------
	namespace TabFilter
	{
		void Draw()
		{
			if (UI::BeginTabItem("Filter", UI::TabItemFlags::NoReorder))
			{
				const vec2 contentRegion = UI::GetContentRegionAvail();
				const int32 tableFlags = UI::TableFlags::RowBg
					| UI::TableFlags::SizingStretchProp
					| UI::TableFlags::BordersInnerV
					| UI::TableFlags::BordersH;

				if (UI::BeginTable("FilterTable", 2, tableFlags, contentRegion))
				{
					UI::TableSetupColumn("Filter", UI::TableColumnFlags::WidthStretch, 0.4f);
					UI::TableSetupColumn("Limit", UI::TableColumnFlags::WidthStretch, 0.6f);
					UI::TableHeadersRow();

					UI::TableNextRow();
					UI::TableNextColumn();
					RouteFilter::bMinTimeFilterEnabled = UI::Checkbox(
						"Minimum time (s)",
						RouteFilter::bMinTimeFilterEnabled
					);
					UI::TableNextColumn();
					RouteFilter::minTimeDuration = Math::Max(
						UI::InputFloat("##MinTimeFilter", RouteFilter::minTimeDuration),
						0.0f
					);

					UI::TableNextRow();
					UI::TableNextColumn();
					RouteFilter::bMaxTimeFilterEnabled = UI::Checkbox(
						"Maximum time (s)",
						RouteFilter::bMaxTimeFilterEnabled
					);
					UI::TableNextColumn();
					RouteFilter::maxTimeDuration = Math::Max(
						UI::InputFloat("##MaxTimeFilter", RouteFilter::maxTimeDuration),
						0.0f
					);

					UI::TableNextRow();
					UI::TableNextColumn();
					RouteFilter::bMaxTimeFromFastestFilterEnabled = UI::Checkbox(
						"Seconds from fastest (s)",
						RouteFilter::bMaxTimeFromFastestFilterEnabled
					);
					UI::TableNextColumn();
					RouteFilter::maxTimeFromFastest = Math::Max(
						UI::InputFloat("##MaxTimeFromFastestFilter", RouteFilter::maxTimeFromFastest),
						0.0f
					);

					UI::TableNextRow();
					UI::TableNextColumn();
					RouteFilter::bMaxPercentFromFastestFilterEnabled = UI::Checkbox(
						"Percent from fastest (%)",
						RouteFilter::bMaxPercentFromFastestFilterEnabled
					);
					UI::TableNextColumn();
					RouteFilter::maxPercentFromFastest = Math::Max(
						UI::InputFloat("##MaxPercentFromFastestFilter", RouteFilter::maxPercentFromFastest),
						0.0f
					);

					UI::TableNextRow();
					UI::TableNextColumn();
					RouteFilter::bMaxRespawnFilterEnabled = UI::Checkbox(
						"Maximum respawns",
						RouteFilter::bMaxRespawnFilterEnabled
					);
					UI::TableNextColumn();
					RouteFilter::maxRespawnCount = uint32(Math::Max(
						UI::InputInt("##MaxRespawnFilter", int32(RouteFilter::maxRespawnCount)),
						0
					));

					UI::TableNextRow();
					UI::TableNextColumn();
					RouteFilter::bTopNFastestFilterEnabled = UI::Checkbox(
						"Top N fastest",
						RouteFilter::bTopNFastestFilterEnabled
					);
					UI::TableNextColumn();
					const int32 maxTopN = Math::Max(1, int32(RouteContainer::Routes.Length));
					RouteFilter::topNFastest = uint32(Math::Clamp(
						UI::InputInt("##TopNFastestFilter", int32(RouteFilter::topNFastest)),
						1,
						maxTopN
					));

					UI::EndTable();
				}

				UI::EndTabItem();
			}
		}
	}
}
