import SwiftUI

private struct ActiveBurst: Identifiable {
    let id = UUID()
    let pos: CellPos
    let scoreText: String
}

struct BoardView: View {
    let state: GameState
    let regionColors: [Color]
    let showPattern: Bool
    let onTapCell: (CellPos) -> Void
    let onDoubleTapCell: (CellPos) -> Void
    let onDragCell: (CellPos) -> Void

    @State private var lastDraggedCell: CellPos? = nil
    @State private var dragStartCell: CellPos? = nil
    @State private var isDraggingGesture = false
    @State private var lastTapTime: Date? = nil
    @State private var lastTappedCell: CellPos? = nil
    @State private var activeBursts: [ActiveBurst] = []
    @State private var showGreatBanner = false

    var body: some View {
        let n = state.level.n
        let cellSpacing: CGFloat = n <= 5 ? 6.0 : (n <= 7 ? 4.5 : 3.0)

        GeometryReader { outerGeo in
            let side = min(outerGeo.size.width - 32, outerGeo.size.height - 16)

            ZStack {
                ZStack(alignment: .topTrailing) {
                    GeometryReader { boardGeo in
                        let boardWidth = boardGeo.size.width
                        let totalSpacing = cellSpacing * CGFloat(n - 1)
                        let cellSize = max(1, (boardWidth - totalSpacing) / CGFloat(n))

                        ZStack {
                            VStack(spacing: cellSpacing) {
                                ForEach(0..<n, id: \.self) { r in
                                    HStack(spacing: cellSpacing) {
                                        ForEach(0..<n, id: \.self) { c in
                                            let pos = CellPos(row: r, col: c)
                                            let reg = state.level.getRegionAt(pos)
                                            let color = regionColors[reg % regionColors.count]
                                            CellView(
                                                pos: pos,
                                                n: n,
                                                regionColor: color,
                                                regionIndex: reg,
                                                showPattern: showPattern,
                                                mark: state.getMarkAt(pos),
                                                isGiven: state.isGiven(pos),
                                                isError: state.lastErrorCell == pos,
                                                errorKey: state.errorKey,
                                                isHighlighted: state.highlightedCell == pos
                                            )
                                        }
                                    }
                                }
                            }
                            .contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { value in
                                        let currentCell = cellAt(
                                            point: value.location,
                                            cellSize: cellSize,
                                            cellSpacing: cellSpacing,
                                            n: n
                                        )
                                        if dragStartCell == nil {
                                            dragStartCell = cellAt(
                                                point: value.startLocation,
                                                cellSize: cellSize,
                                                cellSpacing: cellSpacing,
                                                n: n
                                            )
                                        }
                                        let dist = hypot(
                                            value.location.x - value.startLocation.x,
                                            value.location.y - value.startLocation.y
                                        )
                                        if !isDraggingGesture && (dist > 8 || (currentCell != nil && currentCell != dragStartCell)) {
                                            isDraggingGesture = true
                                            if let start = dragStartCell {
                                                lastDraggedCell = start
                                                SoundService.shared.playTap()
                                                onDragCell(start)
                                            }
                                        }
                                        if isDraggingGesture, let cell = currentCell, cell != lastDraggedCell {
                                            lastDraggedCell = cell
                                            SoundService.shared.playTap()
                                            onDragCell(cell)
                                        }
                                    }
                                    .onEnded { value in
                                        if !isDraggingGesture {
                                            let tapped = dragStartCell ?? cellAt(
                                                point: value.location,
                                                cellSize: cellSize,
                                                cellSpacing: cellSpacing,
                                                n: n
                                            )
                                            if let pos = tapped {
                                                handleTap(pos)
                                            }
                                        }
                                        dragStartCell = nil
                                        lastDraggedCell = nil
                                        isDraggingGesture = false
                                    }
                            )

                            ForEach(activeBursts) { burst in
                                let cx = CGFloat(burst.pos.col) * (cellSize + cellSpacing) + cellSize / 2
                                let cy = CGFloat(burst.pos.row) * (cellSize + cellSpacing) + cellSize / 2
                                SparkleBurstView(
                                    center: CGPoint(x: cx, y: cy),
                                    scoreText: burst.scoreText,
                                    onComplete: {
                                        activeBursts.removeAll { $0.id == burst.id }
                                    }
                                )
                            }
                        }
                    }
                    .padding(12)
                    .background(Color.white)
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.08), radius: 9, x: 0, y: 6)

                    if showGreatBanner {
                        HStack(spacing: 2) {
                            Text("✨ ")
                                .font(.system(size: 12))
                            Text("Great!")
                                .font(.system(size: 14, weight: .black))
                                .tracking(0.5)
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 4)
                        .background(Color(hex: 0x4CAF50))
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white, lineWidth: 2)
                        )
                        .shadow(color: Color(hex: 0x4CAF50).opacity(0.4), radius: 4, x: 0, y: 3)
                        .offset(x: -8, y: -14)
                        .transition(.scale)
                    }
                }
                .frame(width: max(120, side), height: max(120, side))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onChange(of: state.level.levelNumber) { _ in
            dragStartCell = nil
            lastDraggedCell = nil
            isDraggingGesture = false
            lastTapTime = nil
            lastTappedCell = nil
            activeBursts.removeAll()
            showGreatBanner = false
        }
        .onChange(of: state.lastSuccessCell) { newCell in
            guard let cell = newCell else {
                showGreatBanner = false
                return
            }
            let scoreText = state.status == .won ? "+\(state.score)" : "+100"
            activeBursts.append(ActiveBurst(pos: cell, scoreText: scoreText))
            withAnimation(.interpolatingSpring(stiffness: 200, damping: 12)) {
                showGreatBanner = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                withAnimation(.easeOut(duration: 0.2)) {
                    showGreatBanner = false
                }
            }
        }
    }

    private func cellAt(point: CGPoint, cellSize: CGFloat, cellSpacing: CGFloat, n: Int) -> CellPos? {
        let step = cellSize + cellSpacing
        guard step > 0, point.x >= 0, point.y >= 0 else { return nil }
        let c = Int(floor(point.x / step))
        let r = Int(floor(point.y / step))
        guard r >= 0 && r < n && c >= 0 && c < n else { return nil }
        return CellPos(row: r, col: c)
    }

    private func handleTap(_ pos: CellPos) {
        let now = Date()
        if lastTappedCell == pos,
           let last = lastTapTime,
           now.timeIntervalSince(last) < 0.32 {
            lastTapTime = nil
            lastTappedCell = nil
            onDoubleTapCell(pos)
        } else {
            lastTapTime = now
            lastTappedCell = pos
            SoundService.shared.playTap()
            onTapCell(pos)
        }
    }
}
