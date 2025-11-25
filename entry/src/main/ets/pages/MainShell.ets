import { CART_BADGE_KEY } from '../common/storage/SessionManager';
import { ACTIVE_TAB_KEY } from '../common/storage/StorageKeys';
import { HomeTab } from './tabs/HomeTab';
import { LibraryTab } from './tabs/LibraryTab';
import { CartTab } from './tabs/CartTab';
import { ProfileTab } from './tabs/ProfileTab';

@Component
export struct MainShell {
  @Consume('rootNav') rootNav: NavPathStack;
  @StorageLink(CART_BADGE_KEY) cartBadge: number = 0;
  @StorageLink(ACTIVE_TAB_KEY) currentIndex: number = 0;
  private tabsController: TabsController = new TabsController();

  @Builder
  private TabLabel(title: string, index: number) {
    Column() {
      Text(title)
        .fontSize(12)
        .fontColor(this.currentIndex === index ? Color.White : '#8E8E93')
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Regular)
        .padding({ top: 4, bottom: 4, left: 8, right: 8 })
    }
    .height(50)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(Color.Transparent)
  }

  build() {
    Column() {
      Tabs({ controller: this.tabsController, index: this.currentIndex, barPosition: BarPosition.End }) {
        TabContent() {
          HomeTab();
        }
        .tabBar(this.TabLabel('首页', 0))

        TabContent() {
          LibraryTab();
        }
        .tabBar(this.TabLabel('书库', 1))

        TabContent() {
          CartTab();
        }
        .tabBar(this.TabLabel(`购物袋${this.cartBadge > 0 ? `(${this.cartBadge})` : ''}`, 2))

        TabContent() {
          ProfileTab();
        }
        .tabBar(this.TabLabel('我的', 3))
      }
      .onChange((index: number) => {
        this.currentIndex = index;
      })
      .backgroundColor('#000000')
      .barBackgroundColor('#1C1C1E')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#000000')
  }
}
