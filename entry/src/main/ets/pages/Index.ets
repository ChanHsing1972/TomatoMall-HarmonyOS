import { SessionManager } from '../common/storage/SessionManager';
import { MainShell } from './MainShell';
import { LoginPage } from './auth/LoginPage';
import { RegisterPage } from './auth/RegisterPage';
import { BookDetailPage } from './product/BookDetailPage';
import { ReaderPage } from './product/ReaderPage';
import { OrdersPage } from './orders/OrdersPage';
import { OrderDetailPage } from './orders/OrderDetailPage';
import { CouponCenterPage } from './orders/CouponCenterPage';
import { MessageCenterPage } from './message/MessageCenterPage';
import { ConversationPage } from './message/ConversationPage';
import { AiAssistantPage } from './tools/AiAssistantPage';
import { ProfileEditPage } from './profile/ProfileEditPage';

@Entry
@Component
export struct Index {
  @Provide('rootNav') rootNav: NavPathStack = new NavPathStack();

  aboutToAppear(): void {
    SessionManager.initDefaults();
  }

  @Builder
  private buildRoute(name: string) {
    if (name === 'Login') {
      LoginPage();
    } else if (name === 'Register') {
      RegisterPage();
    } else if (name === 'BookDetail') {
      BookDetailPage();
    } else if (name === 'Reader') {
      ReaderPage();
    } else if (name === 'Orders') {
      OrdersPage();
    } else if (name === 'OrderDetail') {
      OrderDetailPage();
    } else if (name === 'Coupons') {
      CouponCenterPage();
    } else if (name === 'Messages') {
      MessageCenterPage();
    } else if (name === 'Conversation') {
      ConversationPage();
    } else if (name === 'AiAssistant') {
      AiAssistantPage();
    } else if (name === 'ProfileEdit') {
      ProfileEditPage();
    } else {
      Column() {
        Text('暂未实现的页面')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#666666')
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding({ top: 40 })
      }
      .width('100%')
      .height('100%');
    }
  }

  build() {
    Navigation(this.rootNav) {
      MainShell();
    }
    .navDestination(this.buildRoute)
    .hideTitleBar(true)
    .mode(NavigationMode.Stack);
  }
}
