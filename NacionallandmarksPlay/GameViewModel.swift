import Foundation

final class GameViewModel: ObservableObject {
    @Published var showCorrectPanel = false
    @Published var showWinScreen = false
    @Published var markedAnswerIds: Set<String> = []
    @Published var wrongAnswerId: String?
    @Published var successfulTaps = 0
    @Published var currentCorrectKey = "Eiffel Tower"
    @Published var lastCorrectLandmark: LandmarkInfo?
    @Published private(set) var elapsedSeconds: Int = 0
    @Published private var questionOrder: [String] = []
    @Published private var currentQuestionIndex = 0
    private var gameTimer: Timer?

    let category: GameCategory
    let mode: GameMode

    @Published private(set) var answers: [[LandmarkOption]] = []
    let landmarkInfoByKey: [String: LandmarkInfo]
    private var landmarkKeyToAnswerId: [String: String] = [:]
    private let allLandmarks: [LandmarkInfo]

    init(category: GameCategory, mode: GameMode) {
        self.category = category
        self.mode = mode

        let infos = GameViewModel.buildLandmarks(for: category)
        self.allLandmarks = infos
        self.landmarkInfoByKey = Dictionary(uniqueKeysWithValues: infos.map { ($0.key, $0) })
        prepareShuffledQuestions()
        startTimer()
    }

    deinit {
        gameTimer?.invalidate()
    }

    var currentLandmark: LandmarkInfo? {
        landmarkInfoByKey[currentCorrectKey]
    }

    var questionTitle: String {
        if mode == .guessByImage {
            return "What landmark is shown?"
        }
        if let current = currentLandmark {
            return "Which image shows\n\(current.title)?"
        }
        return "Which image is correct?"
    }

    var formattedElapsedTime: String {
        let minutes = elapsedSeconds / 60
        let seconds = elapsedSeconds % 60
        return "\(minutes):" + String(format: "%02d", seconds)
    }

    func tapAnswer(_ option: LandmarkOption) {
        guard option.landmarkKey == currentCorrectKey else {
            showCorrectPanel = false
            animateWrongCard(option.id)
            return
        }

        markedAnswerIds.insert(option.id)
        lastCorrectLandmark = landmarkInfoByKey[option.landmarkKey]
        successfulTaps = markedAnswerIds.count
        showCorrectPanel = true

        if hasWinningLine() {
            showCorrectPanel = false
            showWinScreen = true
            stopTimer()
            return
        }

        moveToNextQuestion()
    }

    func closeCorrectPanel() {
        showCorrectPanel = false
    }

    func restartGame() {
        stopTimer()
        successfulTaps = 0
        elapsedSeconds = 0
        markedAnswerIds = []
        wrongAnswerId = nil
        lastCorrectLandmark = nil
        showCorrectPanel = false
        showWinScreen = false
        prepareShuffledQuestions()
        startTimer()
    }

    private func moveToNextQuestion() {
        guard !questionOrder.isEmpty else { return }
        for step in 1...questionOrder.count {
            let idx = (currentQuestionIndex + step) % questionOrder.count
            let candidateKey = questionOrder[idx]
            if let answerId = landmarkKeyToAnswerId[candidateKey], !markedAnswerIds.contains(answerId) {
                currentQuestionIndex = idx
                currentCorrectKey = candidateKey
                return
            }
        }
    }

    private func prepareShuffledQuestions() {
        let shuffledLandmarks = allLandmarks.shuffled()
        answers = GameViewModel.buildAnswerGrid(from: shuffledLandmarks)
        landmarkKeyToAnswerId = Dictionary(uniqueKeysWithValues: answers.flatMap { $0 }.map { ($0.landmarkKey, $0.id) })
        questionOrder = answers.flatMap { $0.map(\.landmarkKey) }.shuffled()
        currentQuestionIndex = 0
        currentCorrectKey = questionOrder.first ?? ""
    }

    private func animateWrongCard(_ id: String) {
        wrongAnswerId = id
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
            if self?.wrongAnswerId == id {
                self?.wrongAnswerId = nil
            }
        }
    }

    private func startTimer() {
        gameTimer?.invalidate()
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            if !self.showWinScreen {
                self.elapsedSeconds += 1
            }
        }
    }

    private func stopTimer() {
        gameTimer?.invalidate()
        gameTimer = nil
    }

    private func hasWinningLine() -> Bool {
        let target = 5

        for row in 0..<target {
            if (0..<target).allSatisfy({ markedAnswerIds.contains("\(row)-\($0)") }) {
                return true
            }
        }

        for col in 0..<target {
            if (0..<target).allSatisfy({ markedAnswerIds.contains("\($0)-\(col)") }) {
                return true
            }
        }

        if (0..<target).allSatisfy({ markedAnswerIds.contains("\($0)-\($0)") }) {
            return true
        }

        if (0..<target).allSatisfy({ markedAnswerIds.contains("\($0)-\(target - 1 - $0)") }) {
            return true
        }

        return false
    }

    private static func buildAnswerGrid(from infos: [LandmarkInfo]) -> [[LandmarkOption]] {
        var grid: [[LandmarkOption]] = []
        var idx = 0
        for row in 0..<5 {
            var rowItems: [LandmarkOption] = []
            for col in 0..<5 {
                let item = infos[idx]
                rowItems.append(
                    LandmarkOption(
                        id: "\(row)-\(col)",
                        title: item.title,
                        landmarkKey: item.key
                    )
                )
                idx += 1
            }
            grid.append(rowItems)
        }
        return grid
    }

    private static func buildLandmarks(for category: GameCategory) -> [LandmarkInfo] {
        switch category {
        case .architecture:
            return [
                LandmarkInfo(key: "Colosseum", title: "Colosseum", description: "Built in 80 AD, the Roman amphitheater could host up to 80,000 spectators.", assetName: "Colosseum"),
                LandmarkInfo(key: "Sagrada Familia", title: "Sagrada\nFamilia", description: "Construction began in 1882, and Gaudi's unfinished basilica remains Barcelona's icon.", assetName: "Sagrada Familia"),
                LandmarkInfo(key: "Petra", title: "Petra", description: "This ancient city in Jordan is carved directly into rose-red sandstone cliffs.", assetName: "Petra"),
                LandmarkInfo(key: "Pyramids of Giza", title: "Pyramids\nof Giza", description: "Built around 2560 BC, the Great Pyramid was once the tallest man-made structure on Earth.", assetName: "Pyramids of Giza"),
                LandmarkInfo(key: "Burj Khalifa", title: "Burj Khalifa", description: "At 828 meters, Burj Khalifa is currently the tallest building in the world.", assetName: "Burj Khalifa"),
                LandmarkInfo(key: "Eiffel Tower", title: "Eiffel Tower", description: "Completed in 1889, it was the world's tallest structure for 41 years at 330 meters.", assetName: "Eiffel Tower"),
                LandmarkInfo(key: "Sydney Opera House", title: "Sydney\nOpera\nHouse", description: "Opened in 1973, its sail-like roof design became a symbol of modern architecture.", assetName: "Sydney Opera House"),
                LandmarkInfo(key: "Christ the Redeemer", title: "Christ the\nRedeemer", description: "This 30-meter Art Deco statue overlooks Rio de Janeiro from Mount Corcovado.", assetName: "Christ the Redeemer"),
                LandmarkInfo(key: "Big Ben", title: "Big Ben", description: "Big Ben is the famous clock bell at Elizabeth Tower beside the UK Parliament.", assetName: "Big Ben"),
                LandmarkInfo(key: "Neuschwanstein Castle", title: "Neuschwan\nstein Castle", description: "Built for King Ludwig II, this Bavarian castle inspired Disney-style fairytale castles.", assetName: "Neuschwanstein Castle"),
                LandmarkInfo(key: "Taj Mahal", title: "Taj Mahal", description: "Built by Shah Jahan in memory of his wife, this white marble mausoleum is in Agra, India.", assetName: "Taj Mahal"),
                LandmarkInfo(key: "Acropolis of Athens", title: "Acropolis\nof Athens", description: "Home to the Parthenon, this ancient citadel has stood over Athens since the 5th century BC.", assetName: "Acropolis of Athens"),
                LandmarkInfo(key: "Machu Picchu", title: "Machu\nPicchu", description: "This 15th-century Inca citadel sits high in the Andes at about 2,430 meters.", assetName: "Machu Picchu"),
                LandmarkInfo(key: "Statue of Liberty", title: "Statue of\nLiberty", description: "Gifted by France in 1886, Lady Liberty has welcomed arrivals to New York Harbor for generations.", assetName: "Statue of Liberty"),
                LandmarkInfo(key: "Great Wall of China", title: "Great Wall\nof China", description: "Stretching over 21,000 km, it is one of the largest defensive structures ever built.", assetName: "Great Wall of China"),
                LandmarkInfo(key: "Louvre Museum", title: "Louvre\nMuseum", description: "The Louvre in Paris is the world's most visited museum and home to the Mona Lisa.", assetName: "Louvre Museum"),
                LandmarkInfo(key: "Leaning Tower of Pisa", title: "Leaning\nTower of\nPisa", description: "This famous bell tower in Pisa is known for its unintended and iconic tilt.", assetName: "Leaning Tower of Pisa"),
                LandmarkInfo(key: "Notre Dame Cathedral", title: "Notre Dame\nCathedral", description: "Notre-Dame is a masterpiece of French Gothic architecture on the Ile de la Cite in Paris.", assetName: "Notre Dame Cathedral"),
                LandmarkInfo(key: "Brandenburg Gate", title: "Brandenb\nurg Gate", description: "This 18th-century gate in Berlin became a symbol of German unity and peace.", assetName: "Brandenburg Gate"),
                LandmarkInfo(key: "Tower Bridge", title: "Tower\nBridge", description: "London's Tower Bridge combines a bascule drawbridge with Victorian Gothic-style towers.", assetName: "Tower Bridge"),
                LandmarkInfo(key: "Buckingham Palace", title: "Buckingham\nPalace", description: "Buckingham Palace is the official London residence of the British monarch.", assetName: "Buckingham Palace"),
                LandmarkInfo(key: "Forbidden City", title: "Forbidden\nCity", description: "This vast imperial palace complex in Beijing served Chinese emperors for nearly 500 years.", assetName: "Forbidden City"),
                LandmarkInfo(key: "Mont Saint-Michel", title: "Mont\nSaint\nMichel", description: "A tidal island in Normandy crowned by a medieval abbey and winding stone streets.", assetName: "Mont Saint-Michel"),
                LandmarkInfo(key: "Hagia Sophia", title: "Hagia\nSophia", description: "Originally built as a Byzantine cathedral in 537 AD, Hagia Sophia is an Istanbul landmark.", assetName: "Hagia Sophia"),
                LandmarkInfo(key: "Alhambra", title: "Alhambra", description: "The Alhambra in Granada is a fortified palace complex famed for Moorish art and gardens.", assetName: "Alhambra")
            ]
        case .nature:
            return [
                LandmarkInfo(key: "Amazon Rainforest", title: "Amazon\nRainforest", description: "The Amazon is the largest tropical rainforest on Earth and home to immense biodiversity.", assetName: "Amazon Rainforest 1"),
                LandmarkInfo(key: "Antelope Canyon", title: "Antelope\nCanyon", description: "This slot canyon in Arizona is known for smooth sandstone curves and light beams.", assetName: "Antelope Canyon 1"),
                LandmarkInfo(key: "Banff National Park", title: "Banff\nNational Park", description: "Canada's oldest national park features glacier-fed lakes and dramatic Rocky Mountain views.", assetName: "Banff National Park 1"),
                LandmarkInfo(key: "Blue Lagoon", title: "Blue Lagoon", description: "Iceland's geothermal spa is famous for its milky-blue mineral-rich waters.", assetName: "Blue Lagoon 1"),
                LandmarkInfo(key: "Dead Sea", title: "Dead Sea", description: "Its extremely salty water lets swimmers float effortlessly.", assetName: "Dead Sea 1"),
                LandmarkInfo(key: "Grand Canyon", title: "Grand Canyon", description: "Carved by the Colorado River, it reveals nearly two billion years of Earth's history.", assetName: "Grand Canyon 1"),
                LandmarkInfo(key: "Great Barrier Reef", title: "Great Barrier\nReef", description: "The world's largest coral reef system stretches along Australia's northeast coast.", assetName: "Great Barrier Reef 1"),
                LandmarkInfo(key: "Great Blue Hole", title: "Great Blue\nHole", description: "A giant marine sinkhole off Belize, famous for circular deep-blue waters.", assetName: "Great Blue Hole 1"),
                LandmarkInfo(key: "Ha Long Bay", title: "Ha Long Bay", description: "Vietnam's bay features limestone karsts rising dramatically from emerald waters.", assetName: "Ha Long Bay 1"),
                LandmarkInfo(key: "Iguazu Falls", title: "Iguazu Falls", description: "A massive waterfall system on the Argentina-Brazil border with over 250 cascades.", assetName: "Iguazu Falls 1"),
                LandmarkInfo(key: "Lake Baikal", title: "Lake Baikal", description: "The deepest and oldest freshwater lake in the world, located in Siberia.", assetName: "Lake Baikal 1"),
                LandmarkInfo(key: "Lake Louise", title: "Lake Louise", description: "A turquoise glacier-fed lake in Banff National Park, surrounded by peaks.", assetName: "Lake Louise 1"),
                LandmarkInfo(key: "Mount Everest", title: "Mount Everest", description: "Earth's highest mountain above sea level at 8,848.86 meters.", assetName: "Mount Everest 1"),
                LandmarkInfo(key: "Mount Fuji", title: "Mount Fuji", description: "Japan's iconic stratovolcano is a sacred and cultural symbol.", assetName: "Mount Fuji 1"),
                LandmarkInfo(key: "Mount Rainier", title: "Mount Rainier", description: "A glaciated volcano in Washington state, prominent in the Cascade Range skyline.", assetName: "Mount Rainier 1"),
                LandmarkInfo(key: "Niagara Falls", title: "Niagara Falls", description: "One of the most powerful waterfalls in North America, between the U.S. and Canada.", assetName: "Niagara Falls 1"),
                LandmarkInfo(key: "Northern Lights", title: "Northern\nLights", description: "Aurora borealis is a natural light display caused by charged particles in the atmosphere.", assetName: "Northern Lights 1"),
                LandmarkInfo(key: "Plitvice Lakes", title: "Plitvice\nLakes", description: "Croatia's national park is known for terraced lakes connected by waterfalls.", assetName: "Plitvice Lakes 1"),
                LandmarkInfo(key: "Sahara Desert", title: "Sahara\nDesert", description: "The Sahara is the largest hot desert, spanning much of North Africa.", assetName: "Sahara Desert 1"),
                LandmarkInfo(key: "Torres del Paine", title: "Torres del\nPaine", description: "A Chilean national park famed for granite towers, glaciers, and vivid lakes.", assetName: "Torres del Paine 1"),
                LandmarkInfo(key: "Victoria Falls", title: "Victoria Falls", description: "A huge curtain of water on the Zambezi River between Zambia and Zimbabwe.", assetName: "Victoria Falls 1"),
                LandmarkInfo(key: "White Cliffs of Dover", title: "White Cliffs\nof Dover", description: "Bright chalk cliffs on England's southeast coast overlooking the English Channel.", assetName: "White Cliffs of Dover 1"),
                LandmarkInfo(key: "Yellowstone", title: "Yellowstone", description: "The first national park in the world, known for geysers like Old Faithful.", assetName: "Yellowstone 1"),
                LandmarkInfo(key: "Yosemite Valley", title: "Yosemite\nValley", description: "Famous for granite cliffs, waterfalls, and giant sequoias in California.", assetName: "Yosemite Valley 1"),
                LandmarkInfo(key: "Zhangjiajie Mountains", title: "Zhangjiajie\nMountains", description: "China's towering sandstone pillars inspired the floating mountains in Avatar.", assetName: "Zhangjiajie Mountains 1")
            ]
        }
    }
}
