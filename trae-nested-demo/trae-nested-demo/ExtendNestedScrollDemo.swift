import SwiftUI

struct ExtendNestedScrollDemo: View {
    // 列表数据
    @State private var list1Data: [String] = Array(1...20).map { "列表 1 - 第 \($0) 项" }
    @State private var list2Data: [String] = Array(1...15).map { "列表 2 - 第 \($0) 项" }
    @State private var list3Data: [String] = Array(1...5).map { "列表 3 - 第 \($0) 项" }
    
    // 加载状态
    @State private var list1LoadingState: ExtendNestedScrollListLoadingState = .idle
    @State private var list2LoadingState: ExtendNestedScrollListLoadingState = .idle
    @State private var list3LoadingState: ExtendNestedScrollListLoadingState = .idle
    
    // 导航栏配置
    private var navConfig: ExtendNestedScrollNavigationConfig {
        let leftButton = ExtendNestedScrollButtonConfig(
            title: "返回",
            action: { showAlert(title: "返回", message: "点击了返回按钮") },
            tintColor: .red
        )
        
        let rightButton = ExtendNestedScrollButtonConfig(
            title: "设置",
            action: { selectedTab = 2 },
            tintColor: .red
        )
        
        return ExtendNestedScrollNavigationConfig(
            title: "联动滚动 Demo",
            leftButtons: [leftButton],
            rightButtons: [rightButton],
            backgroundColor: Color(red: 0.95, green: 0.95, blue: 0.95),
            titleColor: .red,
            titleFont: .title2.bold()
        )
    }
    
    // 标签配置
    private var tabConfigs: [ExtendNestedScrollTabConfig] {
        [
            ExtendNestedScrollTabConfig(
                title: "列表 1",
                unselectedColor: .gray,
                selectedColor: .red,
                unselectedFont: .body,
                selectedFont: .body.bold(),
                underlineColor: .red,
                underlineHeight: 2
            ),
            ExtendNestedScrollTabConfig(
                title: "列表 2",
                unselectedColor: .gray,
                selectedColor: .red,
                unselectedFont: .body,
                selectedFont: .body.bold(),
                underlineColor: .red,
                underlineHeight: 2
            ),
            ExtendNestedScrollTabConfig(
                title: "列表 3",
                unselectedColor: .gray,
                selectedColor: .red,
                unselectedFont: .body,
                selectedFont: .body.bold(),
                underlineColor: .red,
                underlineHeight: 2
            )
        ]
    }
    
    // 组件配置
    private var componentConfig: ExtendNestedScrollConfig {
        ExtendNestedScrollConfig(
            headerHeight: 220,
            collapsedNavHeight: 44,
            infiniteScrollThreshold: 100,
            enableInfiniteScroll: true
        )
    }
    
    // 选中的标签
    @State private var selectedTab: Int = 0
    
    // 提示框
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @State private var showAlert: Bool = false
    
    var body: some View {
        ExtendNestedScroll(
            navConfig: navConfig,
            tabConfigs: tabConfigs,
            componentConfig: componentConfig,
            headerView: { customHeaderView },
            content: { index in
                switch index {
                case 0:
                    list1View
                case 1:
                    list2View
                case 2:
                    list3View
                default:
                    Text("未知列表")
                }
            },
            onInfiniteScroll: { index in
                handleInfiniteScroll(for: index)
            },
            onTabChange: { index in
                selectedTab = index
            }
        )
        .alert(isPresented: $showAlert) {
            Alert(title: Text(alertTitle), message: Text(alertMessage), dismissButton: .default(Text("确定")))
        }
    }
    
    // MARK: - 自定义 Header 视图
    
    private var customHeaderView: some View {
        VStack(spacing: 0) {
            // 图片区域
            Image(systemName: "sun.max.fill")
                .resizable()
                .frame(height: 140)
                .foregroundColor(.yellow)
                .background(Color.orange.opacity(0.2))
            
            // 文字描述
            VStack(spacing: 8) {
                Text("自定义 Header 示例")
                    .font(.title2.bold())
                    .foregroundColor(.black)
                
                Text("这是一个包含图片、文字和数据卡片的复杂 Header")
                    .font(.body)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
            .padding(.vertical, 16)
            
            // 数据卡片
            HStack(spacing: 16) {
                dataCard(title: "数据 1", value: "100")
                dataCard(title: "数据 2", value: "200")
                dataCard(title: "数据 3", value: "300")
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
        .background(Color.white)
    }
    
    private func dataCard(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title.bold())
                .foregroundColor(.red)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(red: 0.95, green: 0.95, blue: 0.95))
        .cornerRadius(8)
    }
    
    // MARK: - 列表视图
    
    private var list1View: some View {
        ExtendNestedScrollInfiniteList(
            items: list1Data,
            loadingState: list1LoadingState,
            onInfiniteScroll: { loadMoreList1() },
            onRetry: { retryLoadList1() }
        ) { index in
            Text(list1Data[index])
                .padding(.vertical, 12)
                .padding(.horizontal, 16)
        }
    }
    
    private var list2View: some View {
        ExtendNestedScrollInfiniteList(
            items: list2Data,
            loadingState: list2LoadingState,
            onInfiniteScroll: { loadMoreList2() },
            onRetry: { retryLoadList2() }
        ) { index in
            HStack(spacing: 12) {
                Image(systemName: "photo.fill")
                    .resizable()
                    .frame(width: 48, height: 48)
                    .foregroundColor(.blue)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(list2Data[index])
                        .font(.body)
                        .foregroundColor(.black)
                    
                    Text("这是列表 2 的图文项")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
        }
    }
    
    private var list3View: some View {
        // 列表 3 禁用无限加载
        List(list3Data.indices, id: \.self) { index in
            HStack(spacing: 12) {
                Text(list3Data[index])
                    .font(.body.bold())
                    .foregroundColor(.black)
                
                Spacer()
                
                Text("数据项")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
        }
        .listStyle(PlainListStyle())
    }
    
    // MARK: - 加载逻辑
    
    private func handleInfiniteScroll(for index: Int) {
        switch index {
        case 0:
            loadMoreList1()
        case 1:
            loadMoreList2()
        default:
            break
        }
    }
    
    private func loadMoreList1() {
        guard list1LoadingState == .idle else { return }
        
        list1LoadingState = .loading
        
        // 模拟网络请求
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            let newData = Array(list1Data.count + 1...list1Data.count + 10).map { "列表 1 - 第 \($0) 项" }
            list1Data.append(contentsOf: newData)
            list1LoadingState = .loaded
        }
    }
    
    private func retryLoadList1() {
        loadMoreList1()
    }
    
    private func loadMoreList2() {
        guard list2LoadingState == .idle else { return }
        
        list2LoadingState = .loading
        
        // 模拟网络请求
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            // 随机模拟加载失败
            if Int.random(in: 1...5) == 1 {
                list2LoadingState = .failed
            } else {
                let newData = Array(list2Data.count + 1...list2Data.count + 10).map { "列表 2 - 第 \($0) 项" }
                list2Data.append(contentsOf: newData)
                list2LoadingState = .loaded
            }
        }
    }
    
    private func retryLoadList2() {
        loadMoreList2()
    }
    
    // MARK: - 辅助方法
    
    private func showAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

#Preview {
    ExtendNestedScrollDemo()
}