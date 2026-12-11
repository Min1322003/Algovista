-- Two introductory lessons are added ahead of the existing 29 activities.
CREATE TEMP TABLE dijkstra_course_version ON COMMIT DROP AS
SELECT (
    SELECT COUNT(*) = 9
    FROM lessons
    WHERE (id, title) IN (
        ('dijkstra-intro', 'The City Route Mission'),
        ('dijkstra-walkthrough', 'Dijkstra in Motion'),
        ('dijkstra', 'The Shortcut Challenge'),
        ('dijkstra-03', 'Pick the Next Stop'),
        ('dijkstra-02', 'Dots, Roads, and Costs'),
        ('dijkstra-04', 'Add the Whole Trip'),
        ('dijkstra-05', 'Find a Better Route'),
        ('dijkstra-06', 'Route Rules Recall'),
        ('dijkstra-07', 'Plan the Delivery')
    )
) AS is_current;

CREATE TEMP TABLE existing_dijkstra_progress ON COMMIT DROP AS
SELECT user_id, lesson_id, current_position, status, started_at, updated_at
FROM user_progress
WHERE lesson_id LIKE 'dijkstra%';

CREATE TEMP TABLE merged_dijkstra_progress ON COMMIT DROP AS
SELECT user_id,
       LEAST(SUM(current_position), 29)::INT AS current_position,
       MIN(started_at) AS started_at,
       MAX(updated_at) AS updated_at
FROM user_progress
WHERE lesson_id LIKE 'dijkstra%'
GROUP BY user_id;

DELETE FROM user_progress WHERE lesson_id LIKE 'dijkstra%';
DELETE FROM activities WHERE lesson_id LIKE 'dijkstra%';
DELETE FROM lessons WHERE id LIKE 'dijkstra%';

INSERT INTO lessons (id, title, description, position, published, learning_stage) VALUES
('dijkstra-intro', 'The City Route Mission', 'Plan a real trip before we give the map a computer-science name.', 1, TRUE, 'CONNECT'),
('dijkstra-walkthrough', 'Dijkstra in Motion', 'Follow the algorithm one move at a time. Go back, replay, and watch the route totals change.', 2, TRUE, 'EXPLORE'),
('dijkstra', 'The Shortcut Challenge', 'Help a bike courier find the quickest way across town. No algorithm words needed yet.', 3, TRUE, 'EXPLORE'),
('dijkstra-03', 'Pick the Next Stop', 'Follow a delivery bot as it checks the closest stop it has not visited.', 4, TRUE, 'EXPLORE'),
('dijkstra-02', 'Dots, Roads, and Costs', 'Turn a familiar map into a graph, one place and connection at a time.', 5, TRUE, 'UNDERSTAND'),
('dijkstra-04', 'Add the Whole Trip', 'Keep a running total instead of judging a road by one number.', 6, TRUE, 'UNDERSTAND'),
('dijkstra-05', 'Find a Better Route', 'See how a newly discovered shortcut can improve a route you already know.', 7, TRUE, 'UNDERSTAND'),
('dijkstra-06', 'Route Rules Recall', 'Quick-fire questions to make the important choices stick.', 8, TRUE, 'REMEMBER'),
('dijkstra-07', 'Plan the Delivery', 'Put the pieces together and finish a delivery route on your own.', 9, TRUE, 'APPLY');

INSERT INTO activities
(lesson_id, position, type, title, instruction, content, answer,
 praise_message, clue_message, explanation)
VALUES
('dijkstra-intro', 0, 'EXPLANATION', 'A pizza run before the rain',
 'You are helping a friend get a pizza across campus before the rain starts. Look at the travel times and pick a route that gets there first.',
 '{"graph":{"directed":false,"nodes":[{"id":"dorm","name":"Dorm","x":90,"y":210},{"id":"quad","name":"Quad","x":290,"y":80},{"id":"bridge","name":"Bridge","x":290,"y":340},{"id":"cafe","name":"Cafe","x":500,"y":80},{"id":"lab","name":"Lab","x":500,"y":340}],"edges":[{"id":"dq","source":"dorm","target":"quad","weight":3},{"id":"db","source":"dorm","target":"bridge","weight":2},{"id":"bq","source":"bridge","target":"quad","weight":2},{"id":"qc","source":"quad","target":"cafe","weight":3},{"id":"bc","source":"bridge","target":"cafe","weight":8},{"id":"cl","source":"cafe","target":"lab","weight":1},{"id":"ql","source":"quad","target":"lab","weight":7}]},"conceptTitle":"You already plan routes every day","concept":"When you choose a walk, bus, or bike ride, you compare the whole trip. A map can help us make that choice with numbers.","steps":[{"title":"Choose where you start","text":"This trip begins at the Dorm."},{"title":"Notice every travel time","text":"Each number is the minutes for one direct walk."},{"title":"Think about the whole trip","text":"A quick first leg does not guarantee a quick arrival."}]}',
 NULL, '', '', 'The best route is the one with the lowest total travel time, not necessarily the fewest turns.'),
('dijkstra-intro', 1, 'MULTIPLE_CHOICE', 'Which trip gets the pizza there first?',
 'Dorm-Quad-Cafe-Lab takes 7 minutes. Dorm-Bridge-Cafe-Lab takes 11. Dorm-Bridge-Quad-Cafe-Lab takes 8. Pick the fastest trip.',
 '{"options":[{"id":"quad","text":"Dorm, Quad, Cafe, Lab: 7 minutes"},{"id":"bridge","text":"Dorm, Bridge, Cafe, Lab: 11 minutes"},{"id":"long","text":"Dorm, Bridge, Quad, Cafe, Lab: 8 minutes"}]}',
 ARRAY['quad'],
 'Nice choice. The Quad route is the quickest at 7 minutes.',
 'Add the minutes for each complete trip, then compare the totals.',
 'Seven minutes is less than 8 or 11, so Dorm-Quad-Cafe-Lab wins.'),
('dijkstra-intro', 2, 'NODE_SELECTION', 'Tap the first stop on the quickest trip',
 'After leaving the Dorm, which stop does the 7-minute route visit next?',
 '{"graph":{"directed":false,"nodes":[{"id":"dorm","name":"Dorm","x":90,"y":210},{"id":"quad","name":"Quad","x":290,"y":80},{"id":"bridge","name":"Bridge","x":290,"y":340},{"id":"cafe","name":"Cafe","x":500,"y":80},{"id":"lab","name":"Lab","x":500,"y":340}],"edges":[{"id":"dq","source":"dorm","target":"quad","weight":3},{"id":"db","source":"dorm","target":"bridge","weight":2},{"id":"bq","source":"bridge","target":"quad","weight":2},{"id":"qc","source":"quad","target":"cafe","weight":3},{"id":"bc","source":"bridge","target":"cafe","weight":8},{"id":"cl","source":"cafe","target":"lab","weight":1},{"id":"ql","source":"quad","target":"lab","weight":7}]}}',
 ARRAY['quad'],
 'Quad is next on the quickest trip.',
 'Follow the route that adds up to 7 minutes.',
 'Dorm-Quad-Cafe-Lab is the fastest route, so Quad is the first stop after Dorm.'),
('dijkstra-intro', 3, 'MULTIPLE_CHOICE', 'Fewer turns or less time?',
 'One route has two turns and takes 12 minutes. Another has three turns and takes 8. Which one is quicker?',
 '{"options":[{"id":"two-turns","text":"The two-turn route"},{"id":"three-turns","text":"The three-turn route"},{"id":"same","text":"They are equally quick"}]}',
 ARRAY['three-turns'],
 'Right. Eight minutes beats twelve, even with one extra turn.',
 'Compare the time, not the number of turns.',
 'A route is quickest by its total travel time. The number of turns alone does not decide it.'),

('dijkstra-walkthrough', 0, 'EXPLORE', 'Watch the route totals grow',
 'Use Next to follow Dijkstra from Dorm to Lab. Use Previous to revisit any choice and Reset to replay the route.',
 ' {"conceptTitle":"Dijkstra, one choice at a time","concept":"Start with Dorm at 0. Each step visits the closest unvisited place and updates the best known travel times to its neighbors.","graph":{"directed":false,"nodes":[{"id":"dorm","name":"Dorm","x":90,"y":210},{"id":"quad","name":"Quad","x":290,"y":80},{"id":"bridge","name":"Bridge","x":290,"y":340},{"id":"cafe","name":"Cafe","x":500,"y":80},{"id":"lab","name":"Lab","x":500,"y":340}],"edges":[{"id":"dq","source":"dorm","target":"quad","weight":3},{"id":"db","source":"dorm","target":"bridge","weight":2},{"id":"bq","source":"bridge","target":"quad","weight":2},{"id":"qc","source":"quad","target":"cafe","weight":3},{"id":"bc","source":"bridge","target":"cafe","weight":8},{"id":"cl","source":"cafe","target":"lab","weight":1},{"id":"ql","source":"quad","target":"lab","weight":7}]},"exploreSteps":[{"title":"Start at Dorm","explanation":"Dorm is 0 minutes away. Every other place is still unknown.","currentNode":"dorm","visitedNodes":[],"distances":{"dorm":"0","quad":"∞","bridge":"∞","cafe":"∞","lab":"∞"},"consideredEdges":[],"selectedEdges":[]},{"title":"Compare the first roads","explanation":"Quad is 3 minutes away and Bridge is 2. Visit Bridge first because 2 is smaller.","currentNode":"dorm","visitedNodes":["dorm"],"distances":{"dorm":"0","quad":"3","bridge":"2","cafe":"∞","lab":"∞"},"consideredEdges":["dq","db"],"selectedEdges":["dq","db"]},{"title":"Update from Bridge","explanation":"Bridge gives Quad a 4-minute route and Cafe a 10-minute route. Quad already has a better 3-minute route, so keep 3.","currentNode":"bridge","visitedNodes":["dorm","bridge"],"distances":{"dorm":"0","quad":"3","bridge":"2","cafe":"10","lab":"∞"},"consideredEdges":["bq","bc"],"selectedEdges":["db"]},{"title":"Visit Quad","explanation":"Quad is now the closest unvisited place at 3 minutes. Its roads give Cafe a total of 6 and Lab a total of 10.","currentNode":"quad","visitedNodes":["dorm","bridge","quad"],"distances":{"dorm":"0","quad":"3","bridge":"2","cafe":"6","lab":"10"},"consideredEdges":["qc","ql"],"selectedEdges":["db","dq"]},{"title":"Settle Cafe","explanation":"Cafe is next at 6. Its road to Lab makes the total 7, improving the earlier estimate of 10.","currentNode":"cafe","visitedNodes":["dorm","bridge","quad","cafe"],"distances":{"dorm":"0","quad":"3","bridge":"2","cafe":"6","lab":"7"},"consideredEdges":["cl"],"selectedEdges":["dq","qc","cl"]},{"title":"Finish at Lab","explanation":"Lab is now the closest unvisited place at 7. The shortest route is Dorm → Quad → Cafe → Lab, taking 7 minutes.","currentNode":"lab","visitedNodes":["dorm","bridge","quad","cafe","lab"],"distances":{"dorm":"0","quad":"3","bridge":"2","cafe":"6","lab":"7"},"consideredEdges":[],"selectedEdges":["dq","qc","cl"]}]}',
 NULL, '', '', 'The algorithm keeps the shortest known total to each place and visits the closest unvisited place next.'),
('dijkstra-walkthrough', 1, 'MULTIPLE_CHOICE', 'Which place is visited first?',
 'From Dorm, Bridge is 2 minutes away and Quad is 3. Which unvisited place should Dijkstra visit first?',
 '{"options":[{"id":"bridge","text":"Bridge, at 2 minutes"},{"id":"quad","text":"Quad, at 3 minutes"},{"id":"lab","text":"Lab, because it is the destination"}]}',
 ARRAY['bridge'],
 'Exactly. Bridge has the smallest known total.',
 'Choose the unvisited place with the lowest current total.',
 'Dijkstra visits the closest unvisited place next, so Bridge comes before Quad.'),
('dijkstra-walkthrough', 2, 'MULTIPLE_CHOICE', 'Should Quad change to 4?',
 'From Bridge, Quad would be 2 + 2 = 4 minutes away. Quad already has a 3-minute route from Dorm. What should we keep?',
 '{"options":[{"id":"three","text":"Keep 3 minutes"},{"id":"four","text":"Replace it with 4 minutes"},{"id":"unknown","text":"Make it unknown again"}]}',
 ARRAY['three'],
 'Yes. Keep the smaller total: 3 minutes.',
 'A new route only helps if its total is lower.',
 'Dijkstra replaces a known total only when the new route is shorter.'),
('dijkstra-walkthrough', 3, 'MULTIPLE_CHOICE', 'What is the final trip time?',
 'The best trip is Dorm → Quad → Cafe → Lab. Its road times are 3, 3, and 1 minutes. Add them up.',
 '{"options":[{"id":"7","text":"7 minutes"},{"id":"8","text":"8 minutes"},{"id":"10","text":"10 minutes"}]}',
 ARRAY['7'],
 'Seven minutes! You followed the shortest route.',
 'Add the road weights: 3 + 3 + 1.',
 'The shortest route is Dorm → Quad → Cafe → Lab, with a total of 7 minutes.');

INSERT INTO activities
(lesson_id, position, type, title, instruction, content, answer,
 praise_message, clue_message, explanation)
VALUES
('dijkstra', 0, 'EXPLANATION', 'The courier has three ways to campus',
 'A courier is late for class. Look at the travel times and see which streets could get them there first.',
 '{"graph":{"directed":false,"nodes":[{"id":"home","name":"Home","x":90,"y":210},{"id":"bakery","name":"Bakery","x":300,"y":90},{"id":"park","name":"Park","x":300,"y":340},{"id":"campus","name":"Campus","x":540,"y":210}],"edges":[{"id":"home-bakery","source":"home","target":"bakery","weight":4},{"id":"home-park","source":"home","target":"park","weight":2},{"id":"park-bakery","source":"park","target":"bakery","weight":1},{"id":"bakery-campus","source":"bakery","target":"campus","weight":5},{"id":"park-campus","source":"park","target":"campus","weight":8}]},"conceptTitle":"A route is more than its first street","concept":"The best trip is the one with the smallest total travel time. A cheap first street can still lead to an expensive trip.","steps":[{"title":"Pick a start and a destination","text":"Every route starts at Home and ends at Campus."},{"title":"Add the travel times","text":"Count every street on a route, not just the first one."},{"title":"Compare complete trips","text":"The fewest turns do not always mean the least travel time."}]}',
 NULL, '', '', 'The route cost is the sum of its street times. Comparing complete trips is the idea behind a shortest-path problem.'),
('dijkstra', 1, 'MULTIPLE_CHOICE', 'Which trip gets there first?',
 'The courier can go Home-Bakery-Campus in 9 minutes, Home-Park-Campus in 10, or Home-Park-Bakery-Campus in 8. Which trip wins?',
 '{"options":[{"id":"bakery","text":"Home to Bakery to Campus: 9 minutes"},{"id":"park","text":"Home to Park to Campus: 10 minutes"},{"id":"detour","text":"Home to Park to Bakery to Campus: 8 minutes"}]}',
 ARRAY['detour'],
 'You found it: the extra stop saves a minute overall.',
 'Add every street on each complete trip before choosing.',
 'The three totals are 9, 10, and 8 minutes. The route through Park and Bakery is quickest.'),
('dijkstra', 2, 'EDGE_SELECTION', 'Tap the streets on the winning trip',
 'Select the three streets the courier takes from Home to Campus in 8 minutes.',
 '{"graph":{"directed":false,"nodes":[{"id":"home","name":"Home","x":90,"y":210},{"id":"bakery","name":"Bakery","x":300,"y":90},{"id":"park","name":"Park","x":300,"y":340},{"id":"campus","name":"Campus","x":540,"y":210}],"edges":[{"id":"home-bakery","source":"home","target":"bakery","weight":4},{"id":"home-park","source":"home","target":"park","weight":2},{"id":"park-bakery","source":"park","target":"bakery","weight":1},{"id":"bakery-campus","source":"bakery","target":"campus","weight":5},{"id":"park-campus","source":"park","target":"campus","weight":8}]},"maxSelections":3}',
 ARRAY['home-park','park-bakery','bakery-campus'],
 'Nice route! Those three streets add up to 2 + 1 + 5 = 8 minutes.',
 'Start at Home, pass through Park and Bakery, then finish at Campus.',
 'Home-Park-Bakery-Campus takes 2 + 1 + 5 = 8 minutes, less than the other complete routes.'),
('dijkstra', 3, 'MULTIPLE_CHOICE', 'Does fewer stops always mean faster?',
 'A direct shuttle takes 14 minutes. A route with two stops takes 9 minutes. Which is quicker?',
 '{"options":[{"id":"direct","text":"The direct shuttle, because it has no stops"},{"id":"two-stops","text":"The route with two stops, because 9 minutes is less"},{"id":"tie","text":"They are tied because both reach the same place"}]}',
 ARRAY['two-stops'],
 'Right. The clock matters here, not the number of stops.',
 'Compare the total minutes, not how many times the route turns.',
 'Shortest means lowest total cost. In this example the cost is time, so 9 minutes beats 14.'),

('dijkstra-02', 0, 'EXPLANATION', 'A map can become a graph',
 'Here is the same kind of map with places as dots and roads as lines. Tap around after the quick tour.',
 '{"graph":{"directed":false,"nodes":[{"id":"home","name":"Home","x":90,"y":210},{"id":"school","name":"School","x":285,"y":80},{"id":"shop","name":"Shop","x":285,"y":340},{"id":"bridge","name":"Bridge","x":500,"y":80},{"id":"field","name":"Field","x":500,"y":340}],"edges":[{"id":"hs","source":"home","target":"school","weight":3},{"id":"hh","source":"home","target":"shop","weight":5},{"id":"sh","source":"school","target":"shop","weight":2},{"id":"sb","source":"school","target":"bridge","weight":4},{"id":"hf","source":"shop","target":"field","weight":3},{"id":"bf","source":"bridge","target":"field","weight":1}]},"conceptTitle":"A graph is a useful kind of map","concept":"A dot is a place. A line is a way to travel between places. The number on a line is its travel cost.","steps":[{"title":"Dots are nodes","text":"Home, School, Shop, Bridge, and Field are nodes."},{"title":"Lines are edges","text":"Each edge tells you which two places have a direct connection."},{"title":"Numbers are weights","text":"A weight is the cost of using that connection, such as minutes or miles."}]}',
 NULL, '', '', 'In a graph, nodes represent things or places, edges represent connections, and weights represent the cost of each connection.'),
('dijkstra-02', 1, 'NODE_SELECTION', 'Find the school on the map',
 'Tap the node named School. You can tap other dots first to inspect their names.',
 '{"graph":{"directed":false,"nodes":[{"id":"home","name":"Home","x":90,"y":210},{"id":"school","name":"School","x":285,"y":80},{"id":"shop","name":"Shop","x":285,"y":340},{"id":"bridge","name":"Bridge","x":500,"y":80},{"id":"field","name":"Field","x":500,"y":340}],"edges":[{"id":"hs","source":"home","target":"school","weight":3},{"id":"hh","source":"home","target":"shop","weight":5},{"id":"sh","source":"school","target":"shop","weight":2},{"id":"sb","source":"school","target":"bridge","weight":4},{"id":"hf","source":"shop","target":"field","weight":3},{"id":"bf","source":"bridge","target":"field","weight":1}]}}',
 ARRAY['school'],
 'School is the node at the top near Home.',
 'Tap a dot, not one of the connecting lines.',
 'School is a place in this map, so it is represented by a node.'),
('dijkstra-02', 2, 'EDGE_SELECTION', 'Find the three-minute road',
 'Tap the edge with a travel time of 3 minutes.',
 '{"graph":{"directed":false,"nodes":[{"id":"home","name":"Home","x":90,"y":210},{"id":"school","name":"School","x":285,"y":80},{"id":"shop","name":"Shop","x":285,"y":340},{"id":"bridge","name":"Bridge","x":500,"y":80},{"id":"field","name":"Field","x":500,"y":340}],"edges":[{"id":"hs","source":"home","target":"school","weight":3},{"id":"hh","source":"home","target":"shop","weight":5},{"id":"sh","source":"school","target":"shop","weight":2},{"id":"sb","source":"school","target":"bridge","weight":4},{"id":"hf","source":"shop","target":"field","weight":3},{"id":"bf","source":"bridge","target":"field","weight":1}]}}',
 ARRAY['hs'],
 'You spotted it: Home-School has weight 3.',
 'The number sits on the edge itself, between its two nodes.',
 'The edge Home-School is labeled 3, so its travel cost is three minutes.'),
('dijkstra-02', 3, 'MULTIPLE_CHOICE', 'What does the 4 mean?',
 'The road from School to Bridge is labeled 4. In this map, what does that number tell us?',
 '{"options":[{"id":"minutes","text":"It takes 4 minutes to travel that road"},{"id":"places","text":"There are 4 places in the whole map"},{"id":"routes","text":"There are 4 different ways to reach Bridge"}]}',
 ARRAY['minutes'],
 'Exactly. That number is the cost of using this one road.',
 'Look at what the number is attached to: a road between two places.',
 'The edge weight is the travel cost for that direct connection, not a count of places or routes.'),

('dijkstra-03', 0, 'EXPLORE', 'Ride along with the delivery bot',
 'Press Next to follow the bot. Use Previous or Reset if you want to inspect a turn again.',
 '{"graph":{"directed":false,"nodes":[{"id":"depot","name":"Depot","x":90,"y":210},{"id":"cafe","name":"Cafe","x":280,"y":80},{"id":"park","name":"Park","x":280,"y":340},{"id":"museum","name":"Museum","x":500,"y":80},{"id":"market","name":"Market","x":500,"y":340}],"edges":[{"id":"dc","source":"depot","target":"cafe","weight":4},{"id":"dp","source":"depot","target":"park","weight":2},{"id":"pc","source":"park","target":"cafe","weight":1},{"id":"cm","source":"cafe","target":"museum","weight":5},{"id":"pm","source":"park","target":"museum","weight":8},{"id":"pk","source":"park","target":"market","weight":6},{"id":"mk","source":"museum","target":"market","weight":2}]},"exploreSteps":[{"title":"Start at the Depot","explanation":"The bot starts here. It knows the Depot costs 0 minutes to reach; every other stop is still unknown.","currentNode":"depot","visitedNodes":[],"distances":{"depot":"0","cafe":"∞","park":"∞","museum":"∞","market":"∞"},"consideredEdges":[],"selectedEdges":[]},{"title":"Check the first roads","explanation":"From the Depot, Cafe is 4 minutes away and Park is 2. Those are the best times found so far, not necessarily the final ones.","currentNode":"depot","visitedNodes":["depot"],"distances":{"depot":"0","cafe":"4","park":"2","museum":"∞","market":"∞"},"consideredEdges":["dc","dp"],"selectedEdges":["dc","dp"]},{"title":"Choose Park next","explanation":"Park has the smallest known time among the unvisited stops: 2. Going through Park gives Cafe a better time of 2 + 1 = 3.","currentNode":"park","visitedNodes":["depot","park"],"distances":{"depot":"0","cafe":"3","park":"2","museum":"10","market":"8"},"consideredEdges":["pc","pm","pk"],"selectedEdges":["dp","pc"]},{"title":"Finish the route checks","explanation":"Cafe is now closest at 3. From Cafe, the Museum is 8 minutes away by this route, improving the earlier estimate of 10.","currentNode":"cafe","visitedNodes":["depot","park","cafe"],"distances":{"depot":"0","cafe":"3","park":"2","museum":"8","market":"8"},"consideredEdges":["cm"],"selectedEdges":["dp","pc","cm"]},{"title":"The route map is ready","explanation":"The remaining stops have best-known times of 8. The bot keeps choosing the smallest unvisited time until every reachable stop is settled.","currentNode":"museum","visitedNodes":["depot","park","cafe","museum","market"],"distances":{"depot":"0","cafe":"3","park":"2","museum":"8","market":"8"},"consideredEdges":["mk"],"selectedEdges":["dp","pc","cm","mk"]}]}',
 NULL, 'Nice work following the route. The bot always picked the smallest unsettled travel time.', '', 'Dijkstra repeatedly settles the unvisited node with the smallest tentative distance, then checks whether its neighbors can be reached more cheaply.'),
('dijkstra-03', 1, 'NODE_SELECTION', 'Which stop should the bot visit now?',
 'The Depot is done. Cafe is 4 minutes away, Park is 2, and the other stops are unknown. Tap the next stop.',
 '{"graph":{"directed":false,"nodes":[{"id":"depot","name":"Depot","x":90,"y":210},{"id":"cafe","name":"Cafe","x":280,"y":80},{"id":"park","name":"Park","x":280,"y":340},{"id":"museum","name":"Museum","x":500,"y":80},{"id":"market","name":"Market","x":500,"y":340}],"edges":[{"id":"dc","source":"depot","target":"cafe","weight":4},{"id":"dp","source":"depot","target":"park","weight":2},{"id":"pc","source":"park","target":"cafe","weight":1},{"id":"cm","source":"cafe","target":"museum","weight":5},{"id":"pm","source":"park","target":"museum","weight":8},{"id":"pk","source":"park","target":"market","weight":6},{"id":"mk","source":"museum","target":"market","weight":2}]},"state":{"currentNode":"depot","visitedNodes":["depot"],"distances":{"depot":"0","cafe":"4","park":"2","museum":"∞","market":"∞"}}}',
 ARRAY['park'],
 'Park is next because 2 is the smallest time on an unvisited stop.',
 'Ignore the Depot because it is already done. Compare the remaining known numbers.',
 'Among the unvisited stops, Park has the smallest tentative distance: 2.'),
('dijkstra-03', 2, 'MULTIPLE_CHOICE', 'Why not choose Cafe yet?',
 'Cafe is 4 minutes from the Depot, while Park is 2. Why does the bot go to Park first?',
 '{"options":[{"id":"smallest","text":"Park has the smallest known total time"},{"id":"nearest-edge","text":"The road to Park has the fewest bends"},{"id":"alphabetical","text":"Park comes before Cafe alphabetically"}]}',
 ARRAY['smallest'],
 'That is the rule: choose the smallest total time found so far.',
 'Compare the route totals shown, not the road shape or stop name.',
 'The algorithm chooses the unvisited node with the lowest tentative distance from the start.'),
('dijkstra-03', 3, 'MULTIPLE_CHOICE', 'What happens to an unknown stop?',
 'Before the bot finds a route to Market, what value does it use for Market distance?',
 '{"options":[{"id":"infinity","text":"Infinity, meaning no route has been found yet"},{"id":"zero","text":"Zero, because the bot has not traveled there"},{"id":"one","text":"One, because every new stop is one step away"}]}',
 ARRAY['infinity'],
 'Right. Infinity means unknown so far, not impossible forever.',
 'The bot has not found a way there yet, so it cannot claim the trip costs zero.',
 'Unreached nodes begin at infinity. A discovered route replaces infinity with a real tentative cost.'),

('dijkstra-04', 0, 'EXPLANATION', 'Keep a running trip total',
 'A road costs 3 minutes, then the next costs 4. The trip so far is 7 minutes, not 4.',
 '{"graph":{"directed":false,"nodes":[{"id":"home","name":"Home","x":90,"y":210},{"id":"bridge","name":"Bridge","x":300,"y":90},{"id":"bakery","name":"Bakery","x":300,"y":340},{"id":"school","name":"School","x":540,"y":210}],"edges":[{"id":"hb","source":"home","target":"bridge","weight":3},{"id":"ha","source":"home","target":"bakery","weight":5},{"id":"ba","source":"bakery","target":"bridge","weight":1},{"id":"bs","source":"bridge","target":"school","weight":4},{"id":"as","source":"bakery","target":"school","weight":7}]},"conceptTitle":"Add the road to the distance so far","concept":"A path cost is cumulative: keep everything already traveled, then add the next edge.","steps":[{"title":"Start at Home","text":"The distance from Home to Home is 0."},{"title":"Reach Bridge","text":"Home to Bridge costs 3 minutes."},{"title":"Continue to School","text":"Bridge to School adds 4 more minutes, so the complete route costs 3 + 4 = 7."}]}',
 NULL, '', '', 'Tentative distances are totals from the original start, not just the weight of the last edge.'),
('dijkstra-04', 1, 'MULTIPLE_CHOICE', 'Add the final road',
 'You have traveled 6 minutes to the Park. The road from Park to the Pool takes 5. What is the trip time to the Pool?',
 '{"options":[{"id":"5","text":"5 minutes"},{"id":"11","text":"11 minutes"},{"id":"30","text":"30 minutes"}]}',
 ARRAY['11'],
 'Yes: 6 minutes already traveled, plus 5 more, makes 11.',
 'The 5 minutes is only the new road. Add it to the 6-minute trip so far.',
 'The cumulative distance is 6 + 5 = 11 minutes.'),
('dijkstra-04', 2, 'EDGE_SELECTION', 'Pick the cheaper complete trip',
 'From Home to School, compare Home-Bridge-School with Home-Bakery-School. Select the edges of the cheaper trip.',
 '{"graph":{"directed":false,"nodes":[{"id":"home","name":"Home","x":90,"y":210},{"id":"bridge","name":"Bridge","x":300,"y":90},{"id":"bakery","name":"Bakery","x":300,"y":340},{"id":"school","name":"School","x":540,"y":210}],"edges":[{"id":"hb","source":"home","target":"bridge","weight":3},{"id":"ha","source":"home","target":"bakery","weight":5},{"id":"ba","source":"bakery","target":"bridge","weight":1},{"id":"bs","source":"bridge","target":"school","weight":4},{"id":"as","source":"bakery","target":"school","weight":7}]},"maxSelections":2}',
 ARRAY['hb','bs'],
 'Home-Bridge-School costs 3 + 4 = 7 minutes.',
 'Add both edges in each route. Do not compare only the first road.',
 'Home-Bridge-School costs 7; Home-Bakery-School costs 12.'),
('dijkstra-04', 3, 'CODE_COMPLETION', 'Write the running-total line',
 'Complete the line that adds the next road to the distance already traveled.',
 '{"lines":[{"text":"candidate = "},{"blank":true},{"text":";"}],"tokens":[{"id":"distance","text":"distance[current]"},{"id":"plus","text":"+"},{"id":"weight","text":"weight(current, next)"},{"id":"minus","text":"-"},{"id":"next-distance","text":"distance[next]"},{"id":"times","text":"*"},{"id":"zero","text":"0"},{"id":"source-distance","text":"distance[source]"},{"id":"visited","text":"visited[next]"},{"id":"divide","text":"/"}]}',
 ARRAY['distance','plus','weight'],
 'That is it: keep the current total, then add the new road weight.',
 'The candidate route uses the distance to the current node plus the edge to its neighbor.',
 'The full route cost is distance[current] + weight(current, next). The other tokens do not represent extending this path.'),

('dijkstra-05', 0, 'EXPLANATION', 'A shortcut can change the plan',
 'The bot first thinks the Museum costs 9 minutes. Then it finds a route through the Park that costs only 6.',
 '{"graph":{"directed":false,"nodes":[{"id":"depot","name":"Depot","x":90,"y":210},{"id":"museum","name":"Museum","x":310,"y":90},{"id":"park","name":"Park","x":310,"y":340},{"id":"market","name":"Market","x":550,"y":210}],"edges":[{"id":"dm","source":"depot","target":"museum","weight":9},{"id":"dp","source":"depot","target":"park","weight":2},{"id":"pm","source":"park","target":"museum","weight":4},{"id":"mk","source":"museum","target":"market","weight":3},{"id":"pk","source":"park","target":"market","weight":8}]},"conceptTitle":"Keep the cheaper route","concept":"When a new path is cheaper than the best one recorded, replace the old estimate. This check is called relaxing an edge.","steps":[{"title":"Remember the current best","text":"The Museum is currently estimated at 9 minutes from the Depot."},{"title":"Try a route through Park","text":"Depot-Park-Museum costs 2 + 4 = 6 minutes."},{"title":"Keep the improvement","text":"Six is less than nine, so update the Museum estimate to 6."}]}',
 NULL, '', '', 'Edge relaxation compares a newly found candidate route with the best known distance and keeps the smaller one.'),
('dijkstra-05', 1, 'EXPLORE', 'Watch the shortcut replace the old guess',
 'Step through the distance update. The number under Museum changes when the cheaper route appears.',
 '{"graph":{"directed":false,"nodes":[{"id":"depot","name":"Depot","x":90,"y":210},{"id":"museum","name":"Museum","x":310,"y":90},{"id":"park","name":"Park","x":310,"y":340},{"id":"market","name":"Market","x":550,"y":210}],"edges":[{"id":"dm","source":"depot","target":"museum","weight":9},{"id":"dp","source":"depot","target":"park","weight":2},{"id":"pm","source":"park","target":"museum","weight":4},{"id":"mk","source":"museum","target":"market","weight":3},{"id":"pk","source":"park","target":"market","weight":8}]},"exploreSteps":[{"title":"First guess","explanation":"The direct Depot-Museum road gives Museum a tentative distance of 9.","currentNode":"depot","visitedNodes":["depot"],"distances":{"depot":"0","museum":"9","park":"2","market":"∞"},"consideredEdges":["dm","dp"],"selectedEdges":["dm","dp"]},{"title":"Take the Park stop","explanation":"Park is the closest unvisited stop at 2, so the bot checks roads leaving Park.","currentNode":"park","visitedNodes":["depot","park"],"distances":{"depot":"0","museum":"9","park":"2","market":"10"},"consideredEdges":["pm","pk"],"selectedEdges":["dp","dm"]},{"title":"Try Park to Museum","explanation":"The new candidate is 2 + 4 = 6. Six beats the old estimate of 9, so Museum gets updated.","currentNode":"park","visitedNodes":["depot","park"],"distances":{"depot":"0","museum":"6","park":"2","market":"10"},"consideredEdges":["pm"],"selectedEdges":["dp","pm"]},{"title":"Keep the better route","explanation":"The Museum is now 6 minutes away through Park. The direct road is still there, but it is no longer the best route.","currentNode":"museum","visitedNodes":["depot","park","museum"],"distances":{"depot":"0","museum":"6","park":"2","market":"9"},"consideredEdges":["mk"],"selectedEdges":["dp","pm","mk"]}]}',
 NULL, 'You caught the shortcut: the best-known time dropped from 9 to 6.', '', 'The route through Park improves the Museum distance from 9 to 6, so the estimate is replaced.'),
('dijkstra-05', 2, 'MULTIPLE_CHOICE', 'Keep six or switch to eight?',
 'The best known way to a stop is 6 minutes. A new route would take 8. What should the bot record?',
 '{"options":[{"id":"six","text":"Keep 6 minutes"},{"id":"eight","text":"Replace it with 8 minutes"},{"id":"both","text":"Add them and record 14 minutes"}]}',
 ARRAY['six'],
 'Correct. A longer route does not replace a shorter one.',
 'A new route is useful only when its total is smaller than the saved one.',
 'The current route at 6 is better than the candidate at 8, so the distance stays 6.'),
('dijkstra-05', 3, 'NODE_SELECTION', 'Which stop just got a better estimate?',
 'The bot is at Park. It already had a 9-minute route to Museum; going through Park costs 2 + 4. Tap the stop whose estimate improves.',
 '{"graph":{"directed":false,"nodes":[{"id":"depot","name":"Depot","x":90,"y":210},{"id":"museum","name":"Museum","x":310,"y":90},{"id":"park","name":"Park","x":310,"y":340},{"id":"market","name":"Market","x":550,"y":210}],"edges":[{"id":"dm","source":"depot","target":"museum","weight":9},{"id":"dp","source":"depot","target":"park","weight":2},{"id":"pm","source":"park","target":"museum","weight":4},{"id":"mk","source":"museum","target":"market","weight":3},{"id":"pk","source":"park","target":"market","weight":8}]}}',
 ARRAY['museum'],
 'Museum gets the update: its route improves from 9 to 6.',
 'Add 2 + 4, then compare that with the old estimate of 9.',
 'The candidate route through Park costs 6, so Museum is the node whose best-known distance changes.'),

('dijkstra-06', 0, 'MULTIPLE_CHOICE', 'Quick check: what gets compared?',
 'The bot is choosing its next stop. Which number should it compare?',
 '{"options":[{"id":"total","text":"Each unvisited stop shortest known total time from the start"},{"id":"road","text":"The cheapest single road touching each stop"},{"id":"count","text":"How many roads touch each stop"}]}',
 ARRAY['total'],
 'Exactly. Compare the full tentative distance from the start.',
 'A single road can look cheap while the route to reach it is long.',
 'Dijkstra chooses the unvisited node with the smallest known total distance from the source.'),
('dijkstra-06', 1, 'MULTIPLE_CHOICE', 'Quick check: can a longer guess win?',
 'The current best route costs 5. A new route costs 3. Which total should be saved?',
 '{"options":[{"id":"five","text":"5, because it was found first"},{"id":"three","text":"3, because it is cheaper"},{"id":"average","text":"4, the average of both"}]}',
 ARRAY['three'],
 'Yes. Keep the smaller total, even if it was found later.',
 'A later route can still improve the best-known distance.',
 'The algorithm updates a distance whenever the candidate is smaller. Three replaces five.'),
('dijkstra-06', 2, 'MULTIPLE_CHOICE', 'Quick check: what does infinity mean?',
 'A stop still shows infinity. What can we safely say?',
 '{"options":[{"id":"unknown","text":"No route to it has been found yet"},{"id":"impossible","text":"It can never be reached"},{"id":"zero","text":"It costs nothing to reach"}]}',
 ARRAY['unknown'],
 'Right. It means unknown so far, not impossible.',
 'The bot may discover a route later as it checks more roads.',
 'Infinity is the starting placeholder for a distance that has not been discovered yet.'),
('dijkstra-06', 3, 'EDGE_SELECTION', 'Tap the route the bot has settled',
 'The bot has settled Home-Park-Cafe. Select those two edges on the map.',
 '{"graph":{"directed":false,"nodes":[{"id":"home","name":"Home","x":90,"y":210},{"id":"cafe","name":"Cafe","x":300,"y":90},{"id":"park","name":"Park","x":300,"y":340},{"id":"library","name":"Library","x":540,"y":210}],"edges":[{"id":"hc","source":"home","target":"cafe","weight":5},{"id":"hp","source":"home","target":"park","weight":2},{"id":"pc","source":"park","target":"cafe","weight":1},{"id":"cl","source":"cafe","target":"library","weight":4},{"id":"pl","source":"park","target":"library","weight":9}]},"maxSelections":2}',
 ARRAY['hp','pc'],
 'Good eye: the settled route reaches Cafe through Park.',
 'Start at Home, then follow the two edges that end at Cafe.',
 'Home-Park-Cafe is the settled route shown here: 2 + 1 = 3 minutes.'),

('dijkstra-07', 0, 'EXPLANATION', 'One last delivery',
 'This six-stop map is your final run. Find the quickest way from the Depot to the Stadium.',
 '{"graph":{"directed":false,"nodes":[{"id":"depot","name":"Depot","x":80,"y":210},{"id":"cafe","name":"Cafe","x":250,"y":80},{"id":"park","name":"Park","x":250,"y":340},{"id":"bridge","name":"Bridge","x":430,"y":80},{"id":"market","name":"Market","x":430,"y":340},{"id":"stadium","name":"Stadium","x":620,"y":210}],"edges":[{"id":"dc","source":"depot","target":"cafe","weight":4},{"id":"dp","source":"depot","target":"park","weight":2},{"id":"pc","source":"park","target":"cafe","weight":1},{"id":"cb","source":"cafe","target":"bridge","weight":3},{"id":"bm","source":"bridge","target":"market","weight":4},{"id":"pm","source":"park","target":"market","weight":7},{"id":"bs","source":"bridge","target":"stadium","weight":6},{"id":"ms","source":"market","target":"stadium","weight":2}]},"conceptTitle":"Your turn to plan the delivery","concept":"Start with distance 0 at the Depot, infinity elsewhere, then repeatedly choose the closest unvisited stop and see whether its neighbors get a cheaper route.","steps":[{"title":"Start small","text":"First identify which stop has the smallest tentative distance."},{"title":"Add, then compare","text":"When you reach a neighbor, add the new edge weight to the distance so far."},{"title":"Keep the better route","text":"Update only when the new total is smaller."}]}',
 NULL, '', '', 'This final map combines the core routine: choose the smallest unvisited total, add edge weights, and keep improvements.'),
('dijkstra-07', 1, 'NODE_SELECTION', 'Choose the first stop after the Depot',
 'The Depot is settled. Cafe is 4 minutes away and Park is 2. Which stop should be next?',
 '{"graph":{"directed":false,"nodes":[{"id":"depot","name":"Depot","x":80,"y":210},{"id":"cafe","name":"Cafe","x":250,"y":80},{"id":"park","name":"Park","x":250,"y":340},{"id":"bridge","name":"Bridge","x":430,"y":80},{"id":"market","name":"Market","x":430,"y":340},{"id":"stadium","name":"Stadium","x":620,"y":210}],"edges":[{"id":"dc","source":"depot","target":"cafe","weight":4},{"id":"dp","source":"depot","target":"park","weight":2},{"id":"pc","source":"park","target":"cafe","weight":1},{"id":"cb","source":"cafe","target":"bridge","weight":3},{"id":"bm","source":"bridge","target":"market","weight":4},{"id":"pm","source":"park","target":"market","weight":7},{"id":"bs","source":"bridge","target":"stadium","weight":6},{"id":"ms","source":"market","target":"stadium","weight":2}]},"state":{"currentNode":"depot","visitedNodes":["depot"],"distances":{"depot":"0","cafe":"4","park":"2","bridge":"∞","market":"∞","stadium":"∞"}}}',
 ARRAY['park'],
 'Park is the next stop because 2 is smaller than 4.',
 'Compare only the unvisited stops with a known total.',
 'Park has the smallest tentative distance among the unvisited nodes.'),
('dijkstra-07', 2, 'EXPLORE', 'Trace the final route to Stadium',
 'Use Next and Previous to follow the changing distances, then finish the lesson.',
 '{"graph":{"directed":false,"nodes":[{"id":"depot","name":"Depot","x":80,"y":210},{"id":"cafe","name":"Cafe","x":250,"y":80},{"id":"park","name":"Park","x":250,"y":340},{"id":"bridge","name":"Bridge","x":430,"y":80},{"id":"market","name":"Market","x":430,"y":340},{"id":"stadium","name":"Stadium","x":620,"y":210}],"edges":[{"id":"dc","source":"depot","target":"cafe","weight":4},{"id":"dp","source":"depot","target":"park","weight":2},{"id":"pc","source":"park","target":"cafe","weight":1},{"id":"cb","source":"cafe","target":"bridge","weight":3},{"id":"bm","source":"bridge","target":"market","weight":4},{"id":"pm","source":"park","target":"market","weight":7},{"id":"bs","source":"bridge","target":"stadium","weight":6},{"id":"ms","source":"market","target":"stadium","weight":2}]},"exploreSteps":[{"title":"Depot: set the start","explanation":"Depot is 0. Every other stop starts at infinity.","currentNode":"depot","visitedNodes":[],"distances":{"depot":"0","cafe":"∞","park":"∞","bridge":"∞","market":"∞","stadium":"∞"},"consideredEdges":[],"selectedEdges":[]},{"title":"Check Depot roads","explanation":"Cafe gets 4 and Park gets 2. Park is now the closest unvisited stop.","currentNode":"depot","visitedNodes":["depot"],"distances":{"depot":"0","cafe":"4","park":"2","bridge":"∞","market":"∞","stadium":"∞"},"consideredEdges":["dc","dp"],"selectedEdges":["dc","dp"]},{"title":"Park improves Cafe","explanation":"Park is 2 away, and Park-Cafe is 1. Cafe improves from 4 to 3.","currentNode":"park","visitedNodes":["depot","park"],"distances":{"depot":"0","cafe":"3","park":"2","bridge":"∞","market":"9","stadium":"∞"},"consideredEdges":["pc","pm"],"selectedEdges":["dp","pc"]},{"title":"Cafe reaches Bridge","explanation":"Cafe is now 3 away. The route to Bridge is 3 + 3 = 6.","currentNode":"cafe","visitedNodes":["depot","park","cafe"],"distances":{"depot":"0","cafe":"3","park":"2","bridge":"6","market":"9","stadium":"∞"},"consideredEdges":["cb"],"selectedEdges":["dp","pc","cb"]},{"title":"Bridge improves Market","explanation":"Bridge is 6 away. Through Bridge, Market costs 6 + 4 = 10, which does not beat the 9-minute route through Park. Keep 9.","currentNode":"bridge","visitedNodes":["depot","park","cafe","bridge"],"distances":{"depot":"0","cafe":"3","park":"2","bridge":"6","market":"9","stadium":"12"},"consideredEdges":["bm","bs"],"selectedEdges":["dp","pc","cb","pm"]},{"title":"Finish at Stadium","explanation":"Market is 9 away and connects to Stadium in 2, so Stadium gets a total of 11. That beats the 12-minute route from Bridge.","currentNode":"market","visitedNodes":["depot","park","cafe","bridge","market"],"distances":{"depot":"0","cafe":"3","park":"2","bridge":"6","market":"9","stadium":"11"},"consideredEdges":["ms"],"selectedEdges":["dp","pc","cb","pm","ms"]},{"title":"Route complete","explanation":"The quickest route is Depot-Park-Cafe-Bridge-Stadium at 11 minutes.","currentNode":"stadium","visitedNodes":["depot","park","cafe","bridge","market","stadium"],"distances":{"depot":"0","cafe":"3","park":"2","bridge":"6","market":"9","stadium":"11"},"consideredEdges":[],"selectedEdges":["dp","pc","cb","bs","ms"]}]}',
 NULL, 'You finished the route. The fastest trip takes 11 minutes.', '', 'The shortest route to Stadium is Depot-Park-Cafe-Bridge-Stadium: 2 + 1 + 3 + 6 = 12? Check the displayed distances: Cafe 3, Bridge 6, Stadium via Bridge 12, and via Market 11. The route through Market is 2 + 7 + 2 = 11 minutes.'),
('dijkstra-07', 3, 'MULTIPLE_CHOICE', 'Which route reaches the Stadium first?',
 'Use the map from the last activity. What is the shortest travel time from Depot to Stadium?',
 '{"options":[{"id":"12","text":"12 minutes via Park, Cafe, and Bridge"},{"id":"11","text":"11 minutes via Park, Market, and Stadium"},{"id":"15","text":"15 minutes via Cafe and Bridge"}]}',
 ARRAY['11'],
 'Correct: the Park-Market route totals 2 + 7 + 2 = 11 minutes.',
 'Compare full route totals, including the first road from the Depot.',
 'Depot-Park-Market-Stadium costs 2 + 7 + 2 = 11, which is less than the other routes.'),
('dijkstra-07', 4, 'CODE_COMPLETION', 'Add the improvement check',
 'Complete the condition that keeps a newly discovered route only when it is cheaper.',
 '{"lines":[{"text":"if (candidate "},{"blank":true},{"text":" distance[next]) { updateDistance(); }"}],"tokens":[{"id":"less-than","text":"<"},{"id":"equal","text":"=="},{"id":"greater-than","text":">"},{"id":"less-equal","text":"<="},{"id":"not-equal","text":"!="},{"id":"greater-equal","text":">="},{"id":"assign","text":"="},{"id":"plus","text":"+"}]}',
 ARRAY['less-than'],
 'Yes. Update only when the candidate is strictly smaller.',
 'If the new route costs more, the current best must stay.',
 'The condition candidate < distance[next] keeps the smaller route. A greater or equal candidate does not improve the distance.'),
('dijkstra-07', 5, 'MULTIPLE_CHOICE', 'One important limit',
 'Can this version of Dijkstra safely use a road with a negative travel time?',
 '{"options":[{"id":"no","text":"No. Negative edge weights break its assumptions"},{"id":"yes","text":"Yes. Negative time makes the route even shorter"},{"id":"maybe","text":"Only if the road is drawn left to right"}]}',
 ARRAY['no'],
 'Correct. The usual Dijkstra algorithm assumes every edge weight is non-negative.',
 'Think about what happens if a route becomes cheaper after a stop was already finalized.',
 'Dijkstra relies on non-negative weights; a negative edge can invalidate the finalization rule.');

-- The final walkthrough already asks learners to choose the next stop.
DELETE FROM activities WHERE lesson_id = 'dijkstra-07' AND position = 1;
UPDATE activities SET position = position + 100 WHERE lesson_id = 'dijkstra-07';
WITH ranked_activities AS (
    SELECT id, ROW_NUMBER() OVER (ORDER BY position) - 1 AS new_position
    FROM activities
    WHERE lesson_id = 'dijkstra-07'
)
UPDATE activities a
SET position = r.new_position
FROM ranked_activities r
WHERE a.id = r.id;

UPDATE activities
SET praise_message = 'You found the fastest run: Depot-Park-Market-Stadium takes 11 minutes.',
    explanation = 'Depot-Park-Market-Stadium costs 2 + 7 + 2 = 11 minutes. The alternative through Cafe and Bridge takes 12.'
WHERE lesson_id = 'dijkstra-07' AND position = 1 AND type = 'EXPLORE';

UPDATE activities
SET content = jsonb_set(
    jsonb_set(
        jsonb_set(
            jsonb_set(
                jsonb_set(content, '{exploreSteps,5,title}', to_jsonb('Reach Stadium through Market'::TEXT)),
                '{exploreSteps,5,explanation}',
                to_jsonb('Market is 9 minutes away. Its road to Stadium adds 2, making this route 11 minutes.'::TEXT)
            ),
            '{exploreSteps,6,title}',
            to_jsonb('Fastest route found'::TEXT)
        ),
        '{exploreSteps,6,explanation}',
        to_jsonb('Depot-Park-Market-Stadium takes 2 + 7 + 2 = 11 minutes. The alternative through Cafe and Bridge takes 12.'::TEXT)
    ),
    '{exploreSteps,6,selectedEdges}',
    '["dp","pc","cb","pm","ms"]'::JSONB
)
WHERE lesson_id = 'dijkstra-07' AND position = 1 AND type = 'EXPLORE';

UPDATE activities
SET content = jsonb_set(
    jsonb_set(
        jsonb_set(content, '{exploreSteps,4,title}', to_jsonb('Settle the tied stops'::TEXT)),
        '{exploreSteps,4,explanation}',
        to_jsonb('Museum and Market both have best-known times of 8. Either can be settled first; the route map is complete once both are checked.'::TEXT)
    ),
    '{exploreSteps,4,currentNode}',
    to_jsonb('market'::TEXT)
)
WHERE lesson_id = 'dijkstra-03' AND position = 0 AND type = 'EXPLORE';

UPDATE activities
SET content = jsonb_set(content, '{exploreSteps,4,consideredEdges}', '[]'::JSONB)
WHERE lesson_id = 'dijkstra-03' AND position = 0 AND type = 'EXPLORE';

WITH lesson_counts AS (
    SELECT l.id, l.position, COUNT(a.id)::INT AS activity_count
    FROM lessons l
    JOIN activities a ON a.lesson_id = l.id
    WHERE l.id LIKE 'dijkstra%'
    GROUP BY l.id, l.position
),
lesson_bounds AS (
    SELECT id, position, activity_count,
           COALESCE(
               SUM(activity_count) OVER (
                   ORDER BY position ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
               ),
               0
           )::INT AS start_position
    FROM lesson_counts
),
progress_to_restore AS (
    SELECT p.user_id, b.id AS lesson_id,
           LEAST(p.current_position, b.activity_count) AS current_position,
           p.status, p.started_at, p.updated_at
    FROM existing_dijkstra_progress p
    JOIN lesson_bounds b ON b.id = p.lesson_id
    CROSS JOIN dijkstra_course_version s
    WHERE s.is_current

    UNION ALL

    SELECT p.user_id, b.id,
           LEAST(GREATEST(
               CASE WHEN p.current_position > 0 THEN p.current_position + 8 ELSE 0 END
                   - b.start_position,
               0
           ), b.activity_count),
           CASE
               WHEN CASE WHEN p.current_position > 0 THEN p.current_position + 8 ELSE 0 END
                    >= b.start_position + b.activity_count THEN 'COMPLETED'
               ELSE 'IN_PROGRESS'
           END,
           p.started_at,
           p.updated_at
    FROM merged_dijkstra_progress p
    CROSS JOIN lesson_bounds b
    CROSS JOIN dijkstra_course_version s
    WHERE NOT s.is_current
      AND (CASE WHEN p.current_position > 0 THEN p.current_position + 8 ELSE 0 END
               > b.start_position OR b.position = 1)
)
INSERT INTO user_progress (user_id, lesson_id, current_position, status, started_at, updated_at)
SELECT user_id, lesson_id, current_position, status, started_at, updated_at
FROM progress_to_restore;
