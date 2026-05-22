// ====================================================================
// Page: NotebooksPage
// App: Quillpad
// Reference samples:
//   - D:/OH-Appforge/_hmos_samples/ComponentUXExamples (List/ListItem)
//   - D:/OH-Appforge/spec_to_app/harmony/opus-4.7/Catima/entry/src/main/ets/pages/
//     BarcodeSelectorPage.ets (proven layout pattern)
// Android baseline screenshot:
//   - D:/OH-Appforge/_doc_screenshots_v2/Quillpad/L1_1_notebooks_populated.png
// Android view tree:
//   - D:/OH-Appforge/_doc_screenshots_v2/Quillpad/L1_1_notebooks_populated.xml
// Layout contract (from Android view.xml):
//   - Top bar: drawer hamburger (Navigate up) + "Notebooks" title + Sort + Create buttons
//   - Vertical RecyclerView of notebook rows: leading icon + name text
//   - 3 mock rows: Personal, Recipes, Work
// Status: ALIGNED to Android populated baseline.
// ====================================================================

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { MockDataSource } from '../common/MockDataSource';

const TAG = 'NotebooksPage';

interface Notebook {
  id: string;
  name: string;
}

interface NotebooksFile {
  notebooks: Notebook[];
}

@Entry
@Component
struct NotebooksPage {
  // Populated from rawfile/mock_notebooks.json at aboutToAppear — NOT hardcoded.
  @State private notebooks: Notebook[] = [];

  aboutToAppear(): void {
    this.loadNotebooks();
  }

  private async loadNotebooks(): Promise<void> {
    try {
      const data = await MockDataSource.loadJson<NotebooksFile>(this, 'mock_notebooks.json');
      this.notebooks = data.notebooks;
      hilog.info(0x0000, TAG, 'loaded %{public}d notebooks from rawfile', this.notebooks.length);
    } catch (e) {
      hilog.error(0x0000, TAG, 'load failed: %{public}s', String(e));
      this.notebooks = [];
    }
  }

  private onDrawerClick(): void {
    hilog.info(0x0000, TAG, 'drawer hamburger tapped (Navigate up)');
  }

  private onSortByClick(): void {
    hilog.info(0x0000, TAG, 'Sort by tapped');
  }

  private onCreateNotebookClick(): void {
    hilog.info(0x0000, TAG, 'Create a notebook tapped');
    const created: Notebook = { id: `${Date.now()}`, name: 'Untitled' };
    this.notebooks = [...this.notebooks, created];
  }

  private onNotebookClick(nb: Notebook): void {
    hilog.info(0x0000, TAG, 'open notebook %{public}s', nb.name);
  }

  @Builder
  private TopBar() {
    Row() {
      // Drawer hamburger — Android "Navigate up" content-desc on app bar.
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Text('☰').fontSize(22).fontColor('#1F1F1F');
      }
      .width(40).height(40).backgroundColor(Color.Transparent)
      .accessibilityText('Navigate up')
      .onClick(() => this.onDrawerClick());

      Text('Notebooks')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1F1F1F')
        .layoutWeight(1)
        .margin({ left: 16 });

      // Sort-by button (Android content-desc "Sort by")
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Text('⇅').fontSize(20).fontColor('#1F1F1F');
      }
      .width(40).height(40).backgroundColor(Color.Transparent)
      .accessibilityText('Sort by')
      .onClick(() => this.onSortByClick());

      // Create-notebook button (Android content-desc "Create a notebook")
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Text('+').fontSize(24).fontColor('#1F1F1F');
      }
      .width(40).height(40).backgroundColor(Color.Transparent)
      .accessibilityText('Create a notebook')
      .onClick(() => this.onCreateNotebookClick());
    }
    .width('100%')
    .height(56)
    .padding({ left: 8, right: 8 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor('#FFFFFF');
  }

  @Builder
  private NotebookRow(nb: Notebook) {
    Row() {
      // Leading icon (Android: image_view at bounds[42,...][105,...] — ~63px circle)
      Column()
        .width(28).height(28)
        .borderRadius(14)
        .backgroundColor('#E0E0E0')
        .margin({ left: 16, right: 24 });

      Text(nb.name)
        .fontSize(16)
        .fontColor('#1F1F1F')
        .layoutWeight(1);
    }
    .width('100%')
    .height(56)
    .alignItems(VerticalAlign.Center)
    .backgroundColor('#FFFFFF')
    .onClick(() => this.onNotebookClick(nb));
  }

  build() {
    Column() {
      this.TopBar();

      // Vertical list of notebook rows (Android RecyclerView).
      List() {
        ForEach(this.notebooks, (nb: Notebook) => {
          ListItem() {
            this.NotebookRow(nb);
          }
        }, (nb: Notebook) => nb.id);
      }
      .layoutWeight(1)
      .width('100%')
      .divider({ strokeWidth: 0.5, color: '#E0E0E0' });
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF');
  }
}
