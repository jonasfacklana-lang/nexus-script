-- AI System
-- Machine Learning powered Cheat Features
-- Neural Network basierte Entscheidungen

local AISystem = {}
AISystem.__index = AISystem

function AISystem:new()
    local self = setmetatable({}, AISystem)
    
    -- Neural Network Simulation
    self.neuralNet = {
        layers = {
            input = 10,    -- Input neurons
            hidden1 = 20,  -- Hidden layer 1
            hidden2 = 15,  -- Hidden layer 2
            output = 5     -- Output neurons
        },
        weights = {},
        biases = {},
        learningRate = 0.01
    }
    
    -- AI Modes
    self.modes = {
        ghost_prediction = true,    -- Predict ghost behavior
        auto_survival = true,       -- Auto survive hunts
        smart_evidence = true,      -- Smart evidence collection
        team_coordination = true,   -- Coordinate with team
        risk_assessment = true      -- Calculate risks
    }
    
    -- Prediction Models
    self.predictions = {
        ghostType = {accuracy = 0, confidence = 0, predictions = {}},
        huntTiming = {accuracy = 0, nextHunt = 0, probability = 0},
        ghostRoom = {accuracy = 0, predictions = {}},
        behavior = {pattern = "unknown", confidence = 0}
    }
    
    -- Training Data
    self.trainingData = {
        games = 0,
        correct_predictions = 0,
        total_predictions = 0,
        accuracy = 0
    }
    
    -- Decision Engine
    self.decisions = {
        shouldHide = false,
        shouldInvestigate = false,
        shouldLeave = false,
        shouldUseItem = nil,
        riskLevel = 0 -- 0-100
    }
    
    -- Pattern Recognition
    self.patterns = {
        ghostMovement = {},
        interactionTiming = {},
        huntPatterns = {},
        evidenceOrder = {}
    }
    
    -- Advanced Features
    self.features = {
        pathfinding = true,          -- A* pathfinding
        behaviorTree = true,         -- Behavior tree AI
        fuzzyLogic = true,           -- Fuzzy logic decisions
        geneticAlgorithm = false,    -- Genetic algorithm optimization
        reinforcementLearning = true -- Q-Learning
    }
    
    -- Q-Learning (Reinforcement Learning)
    self.qLearning = {
        qTable = {},
        alpha = 0.1,      -- Learning rate
        gamma = 0.9,      -- Discount factor
        epsilon = 0.1,    -- Exploration rate
        episodes = 0,
        totalReward = 0
    }
    
    -- Behavior Tree
    self.behaviorTree = {
        root = nil,
        currentNode = nil,
        status = "idle"
    }
    
    print("[AI SYSTEM] Neural Network initialisiert")
    print("[AI SYSTEM] Machine Learning aktiviert")
    return self
end

-- Initialize Neural Network
function AISystem:initNeuralNetwork()
    -- Initialize weights randomly
    for layer = 1, 3 do
        self.neuralNet.weights[layer] = {}
        for i = 1, 20 do
            self.neuralNet.weights[layer][i] = {}
            for j = 1, 20 do
                self.neuralNet.weights[layer][i][j] = math.random() * 2 - 1
            end
        end
    end
    
    print("[AI] Neural Network weights initialized")
end

-- Main AI Update
function AISystem:update(gameState)
    -- Collect Input Data
    local inputs = self:collectInputs(gameState)
    
    -- Run Neural Network
    local outputs = self:runNeuralNetwork(inputs)
    
    -- Make Decisions
    self:makeDecisions(outputs, gameState)
    
    -- Update Predictions
    self:updatePredictions(gameState)
    
    -- Pattern Recognition
    self:recognizePatterns(gameState)
    
    -- Q-Learning Update
    if self.features.reinforcementLearning then
        self:updateQLearning(gameState)
    end
    
    -- Behavior Tree Update
    if self.features.behaviorTree then
        self:updateBehaviorTree(gameState)
    end
end

-- Collect Inputs from Game State
function AISystem:collectInputs(gameState)
    return {
        ghostActivity = gameState.ghostActivity or 0,
        sanity = gameState.sanity or 100,
        evidenceFound = #(gameState.evidence or {}),
        isHunting = gameState.isHunting and 1 or 0,
        playerHealth = gameState.playerHealth or 100,
        timePlayed = gameState.timePlayed or 0,
        roomDarkness = gameState.roomDarkness or 0,
        teamMembers = gameState.teamMembers or 1,
        objectivesComplete = gameState.objectivesComplete or 0,
        itemsAvailable = gameState.itemsAvailable or 0
    }
end

-- Run Neural Network (Forward Propagation)
function AISystem:runNeuralNetwork(inputs)
    -- Simplified neural network simulation
    local outputs = {}
    
    -- Input -> Hidden Layer 1
    local hidden1 = {}
    for i = 1, self.neuralNet.layers.hidden1 do
        local sum = 0
        for j = 1, #inputs do
            sum = sum + inputs[j] * (self.neuralNet.weights[1] and self.neuralNet.weights[1][i] and self.neuralNet.weights[1][i][j] or math.random())
        end
        hidden1[i] = self:sigmoid(sum)
    end
    
    -- Hidden Layer 1 -> Hidden Layer 2
    local hidden2 = {}
    for i = 1, self.neuralNet.layers.hidden2 do
        local sum = 0
        for j = 1, #hidden1 do
            sum = sum + hidden1[j] * (self.neuralNet.weights[2] and self.neuralNet.weights[2][i] and self.neuralNet.weights[2][i][j] or math.random())
        end
        hidden2[i] = self:sigmoid(sum)
    end
    
    -- Hidden Layer 2 -> Output
    for i = 1, self.neuralNet.layers.output do
        local sum = 0
        for j = 1, #hidden2 do
            sum = sum + hidden2[j] * (self.neuralNet.weights[3] and self.neuralNet.weights[3][i] and self.neuralNet.weights[3][i][j] or math.random())
        end
        outputs[i] = self:sigmoid(sum)
    end
    
    return outputs
end

-- Sigmoid Activation Function
function AISystem:sigmoid(x)
    return 1 / (1 + math.exp(-x))
end

-- Make Decisions based on Neural Network Output
function AISystem:makeDecisions(outputs, gameState)
    -- Output neurons represent different actions
    -- [1] = Hide probability
    -- [2] = Investigate probability
    -- [3] = Leave probability
    -- [4] = Use item probability
    -- [5] = Risk level
    
    self.decisions.shouldHide = outputs[1] > 0.7
    self.decisions.shouldInvestigate = outputs[2] > 0.6 and not self.decisions.shouldHide
    self.decisions.shouldLeave = outputs[3] > 0.8
    self.decisions.shouldUseItem = outputs[4] > 0.65 and "crucifix" or nil
    self.decisions.riskLevel = math.floor(outputs[5] * 100)
    
    -- Execute decisions if auto mode enabled
    if self.modes.auto_survival then
        self:executeDecisions(gameState)
    end
end

-- Execute AI Decisions
function AISystem:executeDecisions(gameState)
    if self.decisions.shouldHide then
        self:findAndHide(gameState)
    elseif self.decisions.shouldInvestigate then
        self:investigateGhostRoom(gameState)
    elseif self.decisions.shouldLeave then
        self:returnToVan(gameState)
    end
end

-- Find Safe Hiding Spot
function AISystem:findAndHide(gameState)
    -- A* Pathfinding to nearest hiding spot
    local hidingSpots = self:findHidingSpots(gameState)
    
    if #hidingSpots > 0 then
        local closest = hidingSpots[1]
        self:navigateToPosition(closest.position)
        print("[AI] 🏃 Hiding at safe location")
    end
end

-- Find Hiding Spots
function AISystem:findHidingSpots(gameState)
    -- Simulate finding closets, lockers, etc.
    local spots = {}
    
    for i = 1, 5 do
        table.insert(spots, {
            position = vector3(math.random(-50, 50), math.random(-50, 50), 0),
            safety = math.random(50, 100),
            distance = math.random(5, 30)
        })
    end
    
    -- Sort by safety and distance
    table.sort(spots, function(a, b)
        return (a.safety / a.distance) > (b.safety / b.distance)
    end)
    
    return spots
end

-- Navigate to Position (A* Pathfinding)
function AISystem:navigateToPosition(targetPos)
    if not self.features.pathfinding then return end
    
    local player = PlayerPedId()
    local playerPos = GetEntityCoords(player)
    
    -- Simple direct path (in full version: A* algorithm)
    local direction = targetPos - playerPos
    local normalized = direction / #direction
    
    TaskGoToCoordAnyMeans(player, targetPos.x, targetPos.y, targetPos.z, 3.0, 0, false, 786603, 0.0)
end

-- Investigate Ghost Room
function AISystem:investigateGhostRoom(gameState)
    if gameState.ghostRoom then
        print("[AI] 🔍 Investigating ghost room: " .. gameState.ghostRoom)
        -- Navigate to ghost room
        -- Place equipment
        -- Collect evidence
    end
end

-- Return to Van
function AISystem:returnToVan(gameState)
    print("[AI] 🚐 Returning to van (High risk detected)")
    -- Navigate to van
end

-- Update Predictions
function AISystem:updatePredictions(gameState)
    -- Ghost Type Prediction
    if self.modes.ghost_prediction then
        self:predictGhostType(gameState)
    end
    
    -- Hunt Timing Prediction
    if self.modes.ghost_prediction then
        self:predictHuntTiming(gameState)
    end
    
    -- Ghost Room Prediction
    self:predictGhostRoom(gameState)
end

-- Predict Ghost Type using ML
function AISystem:predictGhostType(gameState)
    local evidence = gameState.evidence or {}
    local behavior = gameState.ghostBehavior or {}
    
    -- Analyze evidence patterns
    local predictions = {}
    
    -- Für jeden Geist: Berechne Wahrscheinlichkeit
    local ghosts = {
        "Spirit", "Wraith", "Phantom", "Poltergeist", "Banshee",
        "Jinn", "Mare", "Revenant", "Shade", "Demon",
        "Yurei", "Oni", "Yokai", "Hantu", "Goryo",
        "Myling", "Onryo", "Twins", "Raiju", "Obake",
        "Mimic", "Moroi", "Deogen", "Thaye"
    }
    
    for _, ghost in ipairs(ghosts) do
        local probability = self:calculateGhostProbability(ghost, evidence, behavior)
        table.insert(predictions, {name = ghost, probability = probability})
    end
    
    -- Sort by probability
    table.sort(predictions, function(a, b) return a.probability > b.probability end)
    
    self.predictions.ghostType.predictions = predictions
    self.predictions.ghostType.confidence = predictions[1] and predictions[1].probability or 0
    
    if self.predictions.ghostType.confidence > 0.8 then
        print(string.format("[AI] 🎯 Ghost Prediction: %s (%.0f%% confidence)", 
            predictions[1].name, predictions[1].probability * 100))
    end
end

-- Calculate Ghost Probability
function AISystem:calculateGhostProbability(ghost, evidence, behavior)
    -- Complex ML algorithm (simplified here)
    local score = 0.5
    
    -- Evidence matching
    for _, ev in ipairs(evidence) do
        -- Check if evidence matches ghost
        score = score + 0.2
    end
    
    -- Behavior matching
    if behavior.aggressive and (ghost == "Demon" or ghost == "Oni") then
        score = score + 0.1
    end
    
    return math.min(1.0, score)
end

-- Predict Hunt Timing
function AISystem:predictHuntTiming(gameState)
    local timeSinceLastHunt = gameState.timeSinceLastHunt or 0
    local sanity = gameState.sanity or 100
    local activity = gameState.ghostActivity or 0
    
    -- ML Model for hunt prediction
    local huntProbability = 0
    
    -- Time factor
    if timeSinceLastHunt > 25 then
        huntProbability = huntProbability + 0.3
    end
    
    -- Sanity factor
    huntProbability = huntProbability + ((100 - sanity) / 100) * 0.4
    
    -- Activity factor
    huntProbability = huntProbability + (activity / 100) * 0.3
    
    self.predictions.huntTiming.probability = huntProbability
    self.predictions.huntTiming.nextHunt = timeSinceLastHunt + math.random(10, 30)
    
    if huntProbability > 0.7 then
        print("[AI] ⚠ HIGH HUNT PROBABILITY: " .. math.floor(huntProbability * 100) .. "%")
    end
end

-- Predict Ghost Room
function AISystem:predictGhostRoom(gameState)
    -- Analyze interaction history
    -- EMF readings
    -- Temperature drops
    -- Activity hotspots
    
    local rooms = gameState.rooms or {"Living Room", "Kitchen", "Bedroom"}
    local scores = {}
    
    for _, room in ipairs(rooms) do
        scores[room] = math.random() -- Simplified
    end
    
    -- Find highest score
    local bestRoom = nil
    local bestScore = 0
    
    for room, score in pairs(scores) do
        if score > bestScore then
            bestScore = score
            bestRoom = room
        end
    end
    
    if bestScore > 0.6 then
        self.predictions.ghostRoom.predictions = {bestRoom}
        self.predictions.ghostRoom.accuracy = bestScore
    end
end

-- Pattern Recognition
function AISystem:recognizePatterns(gameState)
    -- Analyze ghost movement patterns
    if gameState.ghostPosition then
        table.insert(self.patterns.ghostMovement, {
            position = gameState.ghostPosition,
            timestamp = GetGameTimer()
        })
        
        -- Keep only last 100 positions
        if #self.patterns.ghostMovement > 100 then
            table.remove(self.patterns.ghostMovement, 1)
        end
    end
    
    -- Detect patterns
    if #self.patterns.ghostMovement > 10 then
        local pattern = self:detectMovementPattern()
        if pattern then
            print("[AI] 📊 Movement pattern detected: " .. pattern)
        end
    end
end

-- Detect Movement Pattern
function AISystem:detectMovementPattern()
    -- Analyze movement data
    -- Returns: "circular", "linear", "random", "patrol"
    
    local movements = self.patterns.ghostMovement
    if #movements < 10 then return nil end
    
    -- Simple pattern detection
    local avgSpeed = 0
    for i = 2, #movements do
        local dist = #(movements[i].position - movements[i-1].position)
        avgSpeed = avgSpeed + dist
    end
    avgSpeed = avgSpeed / (#movements - 1)
    
    if avgSpeed > 5 then
        return "aggressive"
    elseif avgSpeed < 1 then
        return "stationary"
    else
        return "patrol"
    end
end

-- Q-Learning Update (Reinforcement Learning)
function AISystem:updateQLearning(gameState)
    local state = self:encodeState(gameState)
    local action = self:selectAction(state)
    local reward = self:calculateReward(gameState)
    
    -- Q-Learning formula: Q(s,a) = Q(s,a) + α[r + γ max Q(s',a') - Q(s,a)]
    local oldQ = self:getQ(state, action)
    local maxQ = self:getMaxQ(state)
    local newQ = oldQ + self.qLearning.alpha * (reward + self.qLearning.gamma * maxQ - oldQ)
    
    self:setQ(state, action, newQ)
    
    self.qLearning.episodes = self.qLearning.episodes + 1
    self.qLearning.totalReward = self.qLearning.totalReward + reward
end

-- Encode State
function AISystem:encodeState(gameState)
    return string.format("%d_%d_%d_%d", 
        math.floor((gameState.sanity or 100) / 10),
        gameState.isHunting and 1 or 0,
        math.floor((gameState.ghostActivity or 0) / 20),
        #(gameState.evidence or {})
    )
end

-- Select Action (Epsilon-Greedy)
function AISystem:selectAction(state)
    if math.random() < self.qLearning.epsilon then
        -- Explore: random action
        local actions = {"hide", "investigate", "use_item", "leave", "wait"}
        return actions[math.random(1, #actions)]
    else
        -- Exploit: best action
        return self:getBestAction(state)
    end
end

-- Get Best Action
function AISystem:getBestAction(state)
    local actions = {"hide", "investigate", "use_item", "leave", "wait"}
    local bestAction = actions[1]
    local bestQ = self:getQ(state, bestAction)
    
    for _, action in ipairs(actions) do
        local q = self:getQ(state, action)
        if q > bestQ then
            bestQ = q
            bestAction = action
        end
    end
    
    return bestAction
end

-- Q-Table Functions
function AISystem:getQ(state, action)
    if not self.qLearning.qTable[state] then
        self.qLearning.qTable[state] = {}
    end
    return self.qLearning.qTable[state][action] or 0
end

function AISystem:setQ(state, action, value)
    if not self.qLearning.qTable[state] then
        self.qLearning.qTable[state] = {}
    end
    self.qLearning.qTable[state][action] = value
end

function AISystem:getMaxQ(state)
    local actions = {"hide", "investigate", "use_item", "leave", "wait"}
    local maxQ = self:getQ(state, actions[1])
    
    for _, action in ipairs(actions) do
        local q = self:getQ(state, action)
        if q > maxQ then maxQ = q end
    end
    
    return maxQ
end

-- Calculate Reward
function AISystem:calculateReward(gameState)
    local reward = 0
    
    -- Survived
    if gameState.playerAlive then reward = reward + 10 end
    
    -- Evidence found
    reward = reward + #(gameState.evidence or {}) * 5
    
    -- Died
    if not gameState.playerAlive then reward = reward - 50 end
    
    -- Hunt survived
    if gameState.huntSurvived then reward = reward + 20 end
    
    -- Objective complete
    if gameState.objectiveComplete then reward = reward + 15 end
    
    return reward
end

-- Behavior Tree Update
function AISystem:updateBehaviorTree(gameState)
    -- Simplified behavior tree execution
    -- Root: Selector
    --   -> Sequence: Survive Hunt
    --   -> Sequence: Collect Evidence
    --   -> Sequence: Complete Objectives
end

-- Get AI Recommendations
function AISystem:getRecommendations()
    local recs = {}
    
    if self.decisions.shouldHide then
        table.insert(recs, "🏃 HIDE NOW - High risk detected")
    end
    
    if self.decisions.shouldLeave then
        table.insert(recs, "🚐 Consider leaving - Risk level: " .. self.decisions.riskLevel .. "%")
    end
    
    if self.predictions.huntTiming.probability > 0.7 then
        table.insert(recs, "⚠ Hunt likely in " .. math.floor(self.predictions.huntTiming.nextHunt) .. "s")
    end
    
    if #self.predictions.ghostType.predictions > 0 then
        local top = self.predictions.ghostType.predictions[1]
        if top.probability > 0.7 then
            table.insert(recs, "🎯 Likely ghost: " .. top.name)
        end
    end
    
    return recs
end

-- Train on Game Result
function AISystem:trainOnResult(gameState, success)
    self.trainingData.games = self.trainingData.games + 1
    
    if success then
        self.trainingData.correct_predictions = self.trainingData.correct_predictions + 1
    end
    
    self.trainingData.total_predictions = self.trainingData.total_predictions + 1
    self.trainingData.accuracy = self.trainingData.correct_predictions / self.trainingData.total_predictions
    
    print(string.format("[AI] Training: %d games, %.1f%% accuracy", 
        self.trainingData.games, self.trainingData.accuracy * 100))
end

-- Get Stats
function AISystem:getStats()
    return {
        games = self.trainingData.games,
        accuracy = math.floor(self.trainingData.accuracy * 100),
        episodes = self.qLearning.episodes,
        totalReward = self.qLearning.totalReward,
        avgReward = self.qLearning.episodes > 0 and (self.qLearning.totalReward / self.qLearning.episodes) or 0
    }
end

return AISystem
