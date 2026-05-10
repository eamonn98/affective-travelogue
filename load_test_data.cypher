// ==========================================
// AFFECTIVE TRAVELOGUE TEST DATA - NEO4J
// ==========================================
// This script inserts realistic test data into the Neo4j database.
// It creates Routes and associated Waypoints, mimicking realistic human journeys.
// 
// Entities Created:
// 1. Route nodes
// 2. Waypoint nodes
// 3. [:HAS_WAYPOINT] relationships

// ------------------------------------------
// Route 1: Morning Coffee Walk (Completed)
// ------------------------------------------
CREATE (r1:Route {
    id: "route-001-coffee-walk",
    name: "Morning Coffee Run in the City",
    start_lat: 53.3498,
    start_lon: -6.2603,
    end_lat: 53.3508,
    end_lon: -6.2593,
    distance_km: 1.2,
    created_at: datetime("2025-01-10T08:30:00Z"),
    status: "completed"
})

// Waypoints for Route 1
CREATE (w1_1:Waypoint {
    id: "wp-001-a",
    latitude: 53.3498,
    longitude: -6.2603,
    text_note: "Just stepped out of the apartment. Crisp morning air, surprisingly quiet for a Tuesday.",
    stored_at: datetime("2025-01-10T08:31:00Z")
})
CREATE (r1)-[:HAS_WAYPOINT]->(w1_1)

CREATE (w1_2:Waypoint {
    id: "wp-001-b",
    latitude: 53.3502,
    longitude: -6.2599,
    text_note: "Passed by the old bookstore, they always have such interesting displays. Mentally noted to come back this weekend.",
    stored_at: datetime("2025-01-10T08:38:00Z")
})
CREATE (r1)-[:HAS_WAYPOINT]->(w1_2)

CREATE (w1_3:Waypoint {
    id: "wp-001-c",
    latitude: 53.3508,
    longitude: -6.2593,
    text_note: "Finally arrived at the cafe. The smell of roasted beans is intoxicating! Ordered my usual flat white.",
    stored_at: datetime("2025-01-10T08:45:00Z")
})
CREATE (r1)-[:HAS_WAYPOINT]->(w1_3)


// ------------------------------------------
// Route 2: Afternoon Park Stroll (Active)
// ------------------------------------------
// Notice no End coordinates or final distance.
CREATE (r2:Route {
    id: "route-002-park-stroll",
    name: "Wandering through Stephen's Green",
    start_lat: 53.3382,
    start_lon: -6.2591,
    created_at: datetime("2025-01-12T14:15:00Z"),
    status: "active"
})

// Waypoints for Route 2
CREATE (w2_1:Waypoint {
    id: "wp-002-a",
    latitude: 53.3382,
    longitude: -6.2591,
    text_note: "Entering through the Fusiliers' Arch. The park is bursting with autumn colors today. So many people out enjoying the sun.",
    stored_at: datetime("2025-01-12T14:18:00Z")
})
CREATE (r2)-[:HAS_WAYPOINT]->(w2_1)

CREATE (w2_2:Waypoint {
    id: "wp-002-b",
    latitude: 53.3375,
    longitude: -6.2588,
    text_note: "Stopped to watch the ducks by the pond. There's a busker playing a beautiful acoustic cover of an old Beatles song nearby.",
    stored_at: datetime("2025-01-12T14:26:00Z")
})
CREATE (r2)-[:HAS_WAYPOINT]->(w2_2)


// ------------------------------------------
// Route 3: Coastal Hike (Completed)
// ------------------------------------------
CREATE (r3:Route {
    id: "route-003-coastal-hike",
    name: "Howth Cliff Walk Adventure",
    start_lat: 53.3854,
    start_lon: -6.0664,
    end_lat: 53.3762,
    end_lon: -6.0598,
    distance_km: 8.5,
    created_at: datetime("2025-01-15T10:00:00Z"),
    status: "completed"
})

// Waypoints for Route 3
CREATE (w3_1:Waypoint {
    id: "wp-003-a",
    latitude: 53.3854,
    longitude: -6.0664,
    text_note: "Starting the hike from the Dart station. The wind is fierce but the salty smell of the sea is invigorating. The climb begins!",
    stored_at: datetime("2025-01-15T10:05:00Z")
})
CREATE (r3)-[:HAS_WAYPOINT]->(w3_1)

CREATE (w3_2:Waypoint {
    id: "wp-003-b",
    latitude: 53.3821,
    longitude: -6.0583,
    text_note: "Incredible view of the Baily Lighthouse from up here. The water is a deep, churning navy blue crashing against the rocks far below.",
    stored_at: datetime("2025-01-15T11:15:00Z")
})
CREATE (r3)-[:HAS_WAYPOINT]->(w3_2)

CREATE (w3_3:Waypoint {
    id: "wp-003-c",
    latitude: 53.3762,
    longitude: -6.0598,
    text_note: "Finished the main loop. My legs are burning but my head feels so clear. Time to find some fresh seafood for lunch!",
    stored_at: datetime("2025-01-15T13:40:00Z")
})
CREATE (r3)-[:HAS_WAYPOINT]->(w3_3)

// ------------------------------------------
// Route 4: Short Errand (Completed, No Waypoints)
// ------------------------------------------
CREATE (r4:Route {
    id: "route-004-short-errand",
    name: "Quick trip to the pharmacy",
    start_lat: 53.3441,
    start_lon: -6.2675,
    end_lat: 53.3448,
    end_lon: -6.2682,
    distance_km: 0.4,
    created_at: datetime("2025-01-20T17:00:00Z"),
    status: "completed"
})
