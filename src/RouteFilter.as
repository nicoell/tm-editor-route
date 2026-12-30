namespace RouteFilter
{
    // Minimum time filter
    bool bMinTimeFilterEnabled = true;
    float minTimeDuration = 0;
    // Maximum time filter
    bool bMaxTimeFilterEnabled = false;
    float maxTimeDuration = 0;
    // Maximum seconds from fastest run filter
    bool bMaxTimeFromFastestFilterEnabled = false;
    float maxTimeFromFastest = 0;
    // Percent from fastest run filter
    bool bMaxPercentFromFastestFilterEnabled = false;
    float maxPercentFromFastest = 0;
    // Maximum respawn count
    bool bMaxRespawnFilterEnabled = false;
    uint32 maxRespawnCount = 0;
    // Top n fastest runs filter
    bool bTopNFastestFilterEnabled = false;
    uint32 topNFastest = 1;

    bool ShouldBeFilteredOut(Route::FRoute@ route, float fastestRouteDuration , array<uint32> topNIndices)
    {
        // Return false if the route survives the filter criteria.
        if (bMinTimeFilterEnabled && route.GetDuration() < minTimeDuration*1000) { return true; }
        if (bMaxTimeFilterEnabled && route.GetDuration() > maxTimeDuration*1000) { return true; }
        if (bMaxTimeFromFastestFilterEnabled && route.GetDuration() > fastestRouteDuration + maxTimeFromFastest*1000) { return true; }
        if (bMaxPercentFromFastestFilterEnabled && route.GetDuration() > fastestRouteDuration * (1 + maxPercentFromFastest/100)) { return true; }
        if (bMaxRespawnFilterEnabled && route.GetRespawnCount() > maxRespawnCount) { return true; }
        if (bTopNFastestFilterEnabled && topNIndices.Find(route.ID) < 0) { return true; }
        return false;
    }

    array<uint32> FindTopNFastestRouteIndices(uint32 n)
    {
        // This is a partial selection approach. A .sort() with comparing the duration would maybe be simpler but probably also slower.
        // Get an array of ascending indices of the routes
        array<uint32> routeIndices;
        for (uint32 i = 0; i < RouteContainer::Routes.Length; i++) {routeIndices.InsertLast(i);}

        // Return all indices if n is greater than the number of routes
        if (n > routeIndices.Length) { return routeIndices; }

        // Find the top n fastest route indices by selecting the fastest route from the remaining routes and removing it from the list of remaining routes
        array<uint32> topNIndices;
        topNIndices.Resize(n);

        for (uint32 i = 0; i < n; i++)
        {
            uint32 fastestPosition = 0;

            for (uint32 ii = 1; ii < routeIndices.Length; ii++)
            {
                if (RouteContainer::Routes[routeIndices[ii]].GetDuration()
                    < RouteContainer::Routes[routeIndices[fastestPosition]].GetDuration())
                {
                    fastestPosition = ii;
                }
            }

            topNIndices[i] = routeIndices[fastestPosition];
            routeIndices.RemoveAt(fastestPosition);
        }
        return topNIndices;
    }

    void HideFilteredRoutes()
    {
        if (!RouteContainer::HasRoutes()) { return; }
        array<uint32> topNIndices;
        if (bTopNFastestFilterEnabled)
        {
            topNIndices = FindTopNFastestRouteIndices(topNFastest);
        }
        else
        {
            topNIndices = FindTopNFastestRouteIndices(1);
        }
        float fastestRouteDuration = RouteContainer::Routes[topNIndices[0]].GetDuration();
        for (uint32 i = 0; i < RouteContainer::Routes.Length; i++)
        {
            RouteContainer::Table::VisibleRoutes[i] = !ShouldBeFilteredOut(RouteContainer::Routes[i], fastestRouteDuration, topNIndices);
        }
    }

    void DeleteFilteredRoutes()
    {
        if (!RouteContainer::HasRoutes()) { return; }
        array<uint32> topNIndices;
        if (bTopNFastestFilterEnabled)
        {
            topNIndices = FindTopNFastestRouteIndices(topNFastest);
        }
        else
        {
            topNIndices = FindTopNFastestRouteIndices(1);
        }
        float fastestRouteDuration = RouteContainer::Routes[topNIndices[0]].GetDuration();
        for (int32 i = int32(RouteContainer::Routes.Length) - 1; i >= 0; i--)
		{
			if (RouteFilter::ShouldBeFilteredOut(RouteContainer::Routes[i], fastestRouteDuration, topNIndices))
			{
				RouteContainer::DeleteRoute(i);
			}
		}
    }

}