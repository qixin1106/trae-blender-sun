import SwiftUI

// MARK: - 配置模型

/// 导航栏配置
public struct ExtendNestedScrollNavigationConfig {
    public let title: String
    public let leftButtons: [ExtendNestedScrollButtonConfig]
    public let rightButtons: [ExtendNestedScrollButtonConfig]
    public let backgroundColor: Color
    public let titleColor: Color
    public let titleFont: Font
    
    public init(
        title: String,
        leftButtons: [ExtendNestedScrollButtonConfig] = [],
        rightButtons: [ExtendNestedScrollButtonConfig] = [],
        backgroundColor: Color = .white,
        titleColor: Color = .black,
        titleFont: Font = .headline
    ) {
        self.title = title
        self.leftButtons = leftButtons
        self.rightButtons = rightButtons
        self.backgroundColor = backgroundColor
        self.titleColor = titleColor
        self.titleFont = titleFont
    }
}

/// 按钮配置
public struct ExtendNestedScrollButtonConfig {
    public let title: String?
    public let icon: Image?
    public let action: () -> Void
    public let tintColor: Color
    
    public init(
        title: String? = nil,
        icon: Image? = nil,
        action: @escaping () -> Void,
        tintColor: Color = .blue
    ) {
        self.title = title
        self.icon = icon
        self.action = action
        self.tintColor = tintColor
    }
}

/// 标签配置
public struct ExtendNestedScrollTabConfig {
    public let title: String
    public let unselectedColor: Color
    public let selectedColor: Color
    public let unselectedFont: Font
    public let selectedFont: Font
    public let underlineColor: Color
    public let underlineHeight: CGFloat
    
    public init(
        title: String,
        unselectedColor: Color = .gray,
        selectedColor: Color = .blue,
        unselectedFont: Font = .body,
        selectedFont: Font = .headline,
        underlineColor: Color? = nil,
        underlineHeight: CGFloat = 2
    ) {
        self.title = title
        self.unselectedColor = unselectedColor
        self.selectedColor = selectedColor
        self.unselectedFont = unselectedFont
        self.selectedFont = selectedFont
        self.underlineColor = underlineColor ?? selectedColor
        self.underlineHeight = underlineHeight
    }
}

/// 组件配置
public struct ExtendNestedScrollConfig {
    public let headerHeight: CGFloat
    public let collapsedNavHeight: CGFloat
    public let infiniteScrollThreshold: CGFloat
    public let enableInfiniteScroll: Bool
    
    public init(
        headerHeight: CGFloat = 200,
        collapsedNavHeight: CGFloat = 44,
        infiniteScrollThreshold: CGFloat = 100,
        enableInfiniteScroll: Bool = true
    ) {
        self.headerHeight = headerHeight
        self.collapsedNavHeight = collapsedNavHeight
        self.infiniteScrollThreshold = infiniteScrollThreshold
        self.enableInfiniteScroll = enableInfiniteScroll
    }
}

/// 列表加载状态
public enum ExtendNestedScrollListLoadingState {
    case idle
    case loading
    case loaded
    case failed
}

// MARK: - 组件主视图

public struct ExtendNestedScroll<HeaderView: View, Content: View>: View {
    // 配置参数
    private let navConfig: ExtendNestedScrollNavigationConfig
    private let tabConfigs: [ExtendNestedScrollTabConfig]
    private let componentConfig: ExtendNestedScrollConfig
    private let headerView: HeaderView
    private let content: (Int) -> Content
    
    // 回调
    private let onInfiniteScroll: ((Int) -> Void)?
    private let onTabChange: ((Int) -> Void)?
    
    // 内部状态
    @State private var selectedTab: Int = 0
    @State private var scrollOffset: CGFloat = 0
    @State private var listOffsets: [CGFloat] = []
    @State private var loadingStates: [ExtendNestedScrollListLoadingState] = []
    
    // 计算属性
    private var maxScrollOffset: CGFloat { componentConfig.headerHeight - componentConfig.collapsedNavHeight }
    private var isHeaderCollapsed: Bool { scrollOffset >= maxScrollOffset }
    private var navOpacity: Double { min(1.0, scrollOffset / (maxScrollOffset * 0.8)) }
    
    public init(
        navConfig: ExtendNestedScrollNavigationConfig,
        tabConfigs: [ExtendNestedScrollTabConfig],
        componentConfig: ExtendNestedScrollConfig = .init(),
        @ViewBuilder headerView: () -> HeaderView,
        @ViewBuilder content: @escaping (Int) -> Content,
        onInfiniteScroll: ((Int) -> Void)? = nil,
        onTabChange: ((Int) -> Void)? = nil
    ) {
        self.navConfig = navConfig
        self.tabConfigs = tabConfigs
        self.componentConfig = componentConfig
        self.headerView = headerView()
        self.content = content
        self.onInfiniteScroll = onInfiniteScroll
        self.onTabChange = onTabChange
        
        // 初始化状态
        _listOffsets = State(initialValue: Array(repeating: 0, count: tabConfigs.count))
        _loadingStates = State(initialValue: Array(repeating: .idle, count: tabConfigs.count))
    }
    
    public var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // 导航栏
                navigationBar
                    .frame(height: componentConfig.collapsedNavHeight)
                    .background(navConfig.backgroundColor)
                    .opacity(navOpacity)
                
                // 主内容区
                ScrollViewReader { scrollViewProxy in
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 0) {
                            // Header 视图
                            headerView
                                .frame(height: componentConfig.headerHeight)
                                .offset(y: -scrollOffset)
                            
                            // 标签栏
                            tabBar
                            
                            // 列表容器
                            ForEach(0..<tabConfigs.count, id: \.self) { index in
                                listContainer(for: index, geometry: geometry)
                                    .id(index)
                            }
                        }
                        .background(
                            GeometryReader { proxy in
                                Color.clear
                                    .preference(key: ScrollOffsetPreferenceKey.self, value: proxy.frame(in: .named("scrollView")).minY)
                            }
                        )
                    }
                    .coordinateSpace(name: "scrollView")
                    .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
                        updateScrollOffset(value)
                    }
                    .onChange(of: selectedTab) { oldValue, newValue in
                        // 切换标签时同步滚动位置
                        withAnimation(.easeInOut(duration: 0.3)) {
                            scrollViewProxy.scrollTo(newValue)
                        }
                        onTabChange?(newValue)
                    }
                }
            }
        }
        .edgesIgnoringSafeArea(.top)
    }
    
    // MARK: - 私有视图
    
    private var navigationBar: some View {
        HStack {
            // 左侧按钮
            HStack(spacing: 12) {
                ForEach(navConfig.leftButtons.indices, id: \.self) { index in
                    button(for: navConfig.leftButtons[index])
                }
            }
            
            Spacer()
            
            // 标题
            Text(navConfig.title)
                .font(navConfig.titleFont)
                .foregroundColor(navConfig.titleColor)
            
            Spacer()
            
            // 右侧按钮
            HStack(spacing: 12) {
                ForEach(navConfig.rightButtons.indices, id: \.self) { index in
                    button(for: navConfig.rightButtons[index])
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, alignment: .center)
    }
    
    private func button(for config: ExtendNestedScrollButtonConfig) -> some View {
        Button(action: config.action) {
            if let title = config.title {
                Text(title)
                    .foregroundColor(config.tintColor)
            } else if let icon = config.icon {
                icon
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundColor(config.tintColor)
            }
        }
    }
    
    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(tabConfigs.indices, id: \.self) { index in
                let config = tabConfigs[index]
                let isSelected = index == selectedTab
                
                Button(action: { selectedTab = index }) {
                    VStack(spacing: 4) {
                        Text(config.title)
                            .font(isSelected ? config.selectedFont : config.unselectedFont)
                            .foregroundColor(isSelected ? config.selectedColor : config.unselectedColor)
                            .padding(.vertical, 12)
                        
                        if isSelected {
                            Rectangle()
                                .fill(config.underlineColor)
                                .frame(height: config.underlineHeight)
                        } else {
                            Rectangle()
                                .fill(Color.clear)
                                .frame(height: config.underlineHeight)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .background(Color.white)
        .padding(.horizontal, 16)
    }
    
    private func listContainer(for index: Int, geometry: GeometryProxy) -> some View {
        let listHeight = geometry.size.height - componentConfig.collapsedNavHeight - 44 // 44 是标签栏高度
        
        return VStack(spacing: 0) {
            if index == selectedTab {
                content(index)
                    .frame(height: listHeight)
            } else {
                Color.clear
                    .frame(height: listHeight)
            }
        }
    }
    
    // MARK: - 私有方法
    
    private func updateScrollOffset(_ value: CGFloat) {
        let newOffset = max(0, -value)
        scrollOffset = min(newOffset, maxScrollOffset)
    }
}

// MARK: - 偏好键

private struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - 扩展：无限加载列表

public struct ExtendNestedScrollInfiniteList<Content: View>: View {
    private let items: [Any]
    private let loadingState: ExtendNestedScrollListLoadingState
    private let onInfiniteScroll: () -> Void
    private let onRetry: (() -> Void)?
    private let content: (Int) -> Content
    
    public init(
        items: [Any],
        loadingState: ExtendNestedScrollListLoadingState,
        onInfiniteScroll: @escaping () -> Void,
        onRetry: (() -> Void)? = nil,
        @ViewBuilder content: @escaping (Int) -> Content
    ) {
        self.items = items
        self.loadingState = loadingState
        self.onInfiniteScroll = onInfiniteScroll
        self.onRetry = onRetry
        self.content = content
    }
    
    public var body: some View {
        List {
            ForEach(items.indices, id: \.self) { index in
                content(index)
                    .onAppear {
                        if index == items.count - 1 {
                            if loadingState == .idle {
                                onInfiniteScroll()
                            }
                        }
                    }
            }
            
            // 加载指示器
            if loadingState == .loading {
                HStack {
                    Spacer()
                    ProgressView()
                        .padding()
                    Spacer()
                }
            } else if loadingState == .failed {
                HStack {
                    Spacer()
                    Button("重试") {
                        onRetry?()
                    }
                    .padding()
                    .foregroundColor(.blue)
                    Spacer()
                }
            }
        }
        .listStyle(PlainListStyle())
    }
}
