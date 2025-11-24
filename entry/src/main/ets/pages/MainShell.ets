import { CART_BADGE_KEY } from '../common/storage/SessionManager';
import { HomeTab } from './tabs/HomeTab';
import { LibraryTab } from './tabs/LibraryTab';
import { CartTab } from './tabs/CartTab';
import { ProfileTab } from './tabs/ProfileTab';

@Component
export struct MainShell {
  @Consume('rootNav') rootNav: NavPathStack;
  @StorageLink(CART_BADGE_KEY) cartBadge: number = 0;
  @State currentIndex: number = 0;

  @Builder
  private TabLabel(title: string, index: number) {
    Column() {
      Text(title)
        .fontSize(12)
        .fontColor(this.currentIndex === index ? Color.Black : '#999999')
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Regular)
        .padding({ top: 4, bottom: 4, left: 8, right: 8 })
    }
    .height(36)
    .backgroundColor(Color.Transparent)
  }

  build() {
    Column() {
      Tabs({ index: this.currentIndex }) {
        TabContent() {
          HomeTab({ switchTab: (index: number) => {
            this.currentIndex = index;
          }});
        }
        .tabBar(this.TabLabel('首页', 0))

        TabContent() {
          LibraryTab();
        }
        .tabBar(this.TabLabel('书库', 1))

        TabContent() {
          CartTab({ switchTab: (index: number) => {
            this.currentIndex = index;
          }});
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
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F8')
  }
}
