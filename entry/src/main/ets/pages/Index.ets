// ====================================================================
// Page: Index (Quillpad L0 Home — Notes empty state)
// Android baseline: D:/OH-Appforge/_doc_screenshots_v2/Quillpad/L0_home.png
// Layout contract:
//   - Top bar: ≡ drawer + "Notes" title + 🔍 search + ⫶ sort + ⋮ overflow
//   - Empty center: 3 horizontal blue lines + "Your notes will appear here."
//   - Bottom row of 4 grayscale icons: checklist ☑ | text-note ▭ | camera 📷 | mic 🎤
//   - FAB '+' (blue circle, bottom-right)
//   - Drawer (slide-out) when ≡ tapped: "Notebooks" row → NotebooksPage
// Navigation:
//   - Drawer hamburger ≡ → opens overlay; tap "Notebooks" row → NotebooksPage
//   - All other icons → console.info TODO
// ====================================================================

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'QuillpadIndex';

@Entry
@Component
struct Index {
  @State private drawerOpen: boolean = false;

  aboutToAppear(): void {
    hilog.info(0x0000, TAG, 'Quillpad L0 home mounted');
  }

  private openNotebooks(): void {
    hilog.info(0x0000, TAG, 'drawer → NotebooksPage');
    this.drawerOpen = false;
    router.pushUrl({ url: 'pages/NotebooksPage' });
  }

  @Builder
  private TopBar() {
    Row() {
      Text('≡').fontSize(24).fontColor('#1F1F1F').width(48).height(48).textAlign(TextAlign.Center)
        .accessibilityText('Open drawer')
        .onClick(() => { this.drawerOpen = !this.drawerOpen; });
      Text('Notes').fontSize(22).fontWeight(FontWeight.Bold).fontColor('#1F1F1F')
        .layoutWeight(1).margin({ left: 4 });
      Text('🔍').fontSize(20).fontColor('#1F1F1F').width(44).height(44).textAlign(TextAlign.Center)
        .onClick(() => console.info('TODO: search'));
      Text('☱').fontSize(22).fontColor('#1F1F1F').width(44).height(44).textAlign(TextAlign.Center)
        .onClick(() => console.info('TODO: sort'));
      Text('⋮').fontSize(22).fontColor('#1F1F1F').width(40).height(44).textAlign(TextAlign.Center)
        .onClick(() => console.info('TODO: overflow'));
    }
    .width('100%').height(56).padding({ right: 4 })
    .alignItems(VerticalAlign.Center).backgroundColor('#FFFFFF');
  }

  @Builder
  private EmptyState() {
    Column() {
      // 3 stacked blue lines (varying widths)
      Column({ space: 8 }) {
        Column().width(112).height(8).backgroundColor('#1E88E5').borderRadius(4);
        Column().width(128).height(8).backgroundColor('#1E88E5').borderRadius(4);
        Column().width(72).height(8).backgroundColor('#1E88E5').borderRadius(4);
      }
      .alignItems(HorizontalAlign.Start);
      Text('Your notes will appear here.')
        .fontSize(15).fontColor('#666666').margin({ top: 24 });
    }
    .width('100%').layoutWeight(1)
    .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center);
  }

  @Builder
  private BottomActions() {
    Row() {
      Text('☑').fontSize(22).fontColor('#444444').width(48).height(56).textAlign(TextAlign.Center)
        .onClick(() => console.info('TODO: new checklist'));
      Text('▭').fontSize(22).fontColor('#444444').width(48).height(56).textAlign(TextAlign.Center)
        .onClick(() => console.info('TODO: new note'));
      Text('📷').fontSize(20).fontColor('#444444').width(48).height(56).textAlign(TextAlign.Center)
        .onClick(() => console.info('TODO: new camera note'));
      Text('🎤').fontSize(20).fontColor('#444444').width(48).height(56).textAlign(TextAlign.Center)
        .onClick(() => console.info('TODO: new voice note'));
    }
    .width('100%').padding({ left: 16, bottom: 8 })
    .backgroundColor('#FFFFFF')
    .alignItems(VerticalAlign.Center);
  }

  @Builder
  private Fab() {
    Button({ type: ButtonType.Circle, stateEffect: true }) {
      Text('+').fontSize(28).fontColor('#FFFFFF');
    }
    .width(56).height(56).backgroundColor('#1E88E5')
    .position({ x: '100%', y: '100%' })
    .markAnchor({ x: 72, y: 96 })
    .accessibilityText('Add note')
    .onClick(() => console.info('TODO: new note from FAB'));
  }

  @Builder
  private Drawer() {
    if (this.drawerOpen) {
      Stack() {
        // backdrop
        Column()
          .width('100%').height('100%').backgroundColor('#80000000')
          .onClick(() => { this.drawerOpen = false; });
        // drawer panel
        Column() {
          Text('Quillpad').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#1F1F1F')
            .padding({ left: 16, top: 24, bottom: 16 });
          Row() {
            Text('▭').fontSize(18).fontColor('#1F1F1F').margin({ left: 16, right: 16 });
            Text('All notes').fontSize(15).fontColor('#1F1F1F');
          }
          .width('100%').height(48).alignItems(VerticalAlign.Center);
          Row() {
            Text('📓').fontSize(18).fontColor('#1F1F1F').margin({ left: 16, right: 16 });
            Text('Notebooks').fontSize(15).fontColor('#1F1F1F');
          }
          .width('100%').height(48).alignItems(VerticalAlign.Center)
          .onClick(() => this.openNotebooks());
        }
        .width(260).height('100%')
        .alignItems(HorizontalAlign.Start)
        .backgroundColor('#FFFFFF');
      }
      .width('100%').height('100%')
      .alignContent(Alignment.Start);
    }
  }

  build() {
    Stack() {
      Column() {
        this.TopBar();
        this.EmptyState();
        this.BottomActions();
      }
      .width('100%').height('100%');

      this.Fab();
      this.Drawer();
    }
    .width('100%').height('100%')
    .backgroundColor('#FFFFFF');
  }
}
