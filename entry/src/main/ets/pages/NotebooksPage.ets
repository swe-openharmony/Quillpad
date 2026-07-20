// Page: NotebooksPage — notebook CRUD + sort + multi-select (4 scenarios)

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { MockDataSource } from '../common/MockDataSource';

const TAG = 'NotebooksPage';
const STORE = 'quill_notebooks';

interface Notebook { id: string; name: string; }
interface NotebooksFile { notebooks: Notebook[]; }

@Entry
@Component
struct NotebooksPage {
  @State private notebooks: Notebook[] = [];
  @State private sortBy: string = 'title_asc';
  @State private newOpen: boolean = false;
  @State private newName: string = '';
  @State private newError: string = '';
  @State private renameOpen: boolean = false;
  @State private renameId: string = '';
  @State private renameName: string = '';
  @State private renameError: string = '';
  @State private ctxOpen: boolean = false;
  @State private ctxId: string = '';
  @State private sortMenuOpen: boolean = false;
  @State private selectionMode: boolean = false;
  @State private selectedIds: string[] = [];

  aboutToAppear(): void {
    this.load();
  }

  onBackPress(): boolean {
    if (this.selectionMode) {
      this.selectionMode = false;
      this.selectedIds = [];
    }
    return false;
  }

  private async store(): Promise<preferences.Preferences> {
    return await preferences.getPreferences(getContext(this) as common.UIAbilityContext, { name: STORE });
  }

  private async load(): Promise<void> {
    try {
      const s = await this.store();
      this.sortBy = await s.get('sort', 'title_asc') as string;
      const saved = await s.get('nb_json', '') as string;
      if (saved.length > 0) {
        this.notebooks = (JSON.parse(saved) as NotebooksFile).notebooks;
      } else {
        this.notebooks = (await MockDataSource.loadJson<NotebooksFile>(this, 'mock_notebooks.json')).notebooks;
      }
    } catch (e) {
      hilog.error(0x0000, TAG, 'load failed: %{public}s', String(e));
    }
  }

  private async persist(): Promise<void> {
    const s = await this.store();
    const f: NotebooksFile = { notebooks: this.notebooks };
    await s.put('nb_json', JSON.stringify(f));
    await s.put('sort', this.sortBy);
    await s.flush();
  }

  private sorted(): Notebook[] {
    const arr = this.notebooks.slice();
    arr.sort((a: Notebook, b: Notebook) => {
      if (this.sortBy === 'title_asc') { return a.name < b.name ? -1 : (a.name > b.name ? 1 : 0); }
      if (this.sortBy === 'title_desc') { return a.name < b.name ? 1 : (a.name > b.name ? -1 : 0); }
      if (this.sortBy === 'created_asc') { return a.id < b.id ? -1 : 1; }
      return a.id < b.id ? 1 : -1;   // created_desc
    });
    return arr;
  }

  private nameExists(name: string, exceptId: string): boolean {
    for (const nb of this.notebooks) {
      if (nb.name === name && nb.id !== exceptId) { return true; }
    }
    return false;
  }

  private confirmNew(): void {
    const name = this.newName.trim().length > 0 ? this.newName.trim() : 'Untitled';
    if (this.nameExists(name, '')) {
      this.newError = 'Name already exists';
      return;
    }
    this.notebooks = this.notebooks.concat([{ id: `${Date.now()}`, name: name }]);
    this.newOpen = false;
    this.persist();
  }

  private confirmRename(): void {
    const name = this.renameName.trim().length > 0 ? this.renameName.trim() : 'Untitled';
    if (this.nameExists(name, this.renameId)) { this.renameError = 'Name already exists'; return; }
    this.notebooks = this.notebooks.map((nb: Notebook) => {
      if (nb.id === this.renameId) { const r: Notebook = { id: nb.id, name: name }; return r; }
      return nb;
    });
    this.renameOpen = false;
    this.persist();
  }

  private deleteNotebook(id: string): void {
    this.notebooks = this.notebooks.filter((nb: Notebook) => nb.id !== id);
    this.ctxOpen = false;
    this.persist();
  }

  private toggleSel(id: string): void {
    if (this.selectedIds.includes(id)) {
      this.selectedIds = this.selectedIds.filter((x: string) => x !== id);
    } else {
      this.selectedIds = this.selectedIds.concat([id]);
    }
  }

  private deleteSelected(): void {
    this.notebooks = this.notebooks.filter((nb: Notebook) => !this.selectedIds.includes(nb.id));
    this.selectionMode = false;
    this.selectedIds = [];
    this.persist();
  }

  @Builder
  private TopBar() {
    if (this.selectionMode) {
      Row() {
        Text('✕').fontSize(22).fontColor('#1F1F1F').width(48).height(48).textAlign(TextAlign.Center)
          .onClick(() => { this.selectionMode = false; this.selectedIds = []; });
        Text(`${this.selectedIds.length} selected`).fontSize(18).fontColor('#1F1F1F').layoutWeight(1).margin({ left: 8 });
        Text('Select all').fontSize(14).fontColor('#1976D2').padding(10)
          .onClick(() => { this.selectedIds = this.notebooks.map((nb: Notebook) => nb.id); });
        Text('Delete selected').fontSize(14).fontColor('#D32F2F').padding(10).onClick(() => this.deleteSelected());
      }.width('100%').height(56).padding({ left: 8, right: 8 }).alignItems(VerticalAlign.Center).backgroundColor('#E3F2FD');
    } else {
      Row() {
        Text('☰').fontSize(22).fontColor('#1F1F1F').width(48).height(48).textAlign(TextAlign.Center)
          .onClick(() => router.back());
        Text('Notebooks').fontSize(20).fontWeight(FontWeight.Medium).fontColor('#1F1F1F').layoutWeight(1).margin({ left: 8 });
        Text('⇅').fontSize(20).fontColor('#1F1F1F').width(44).height(44).textAlign(TextAlign.Center)
          .accessibilityText('Sort by').onClick(() => { this.sortMenuOpen = true; });
        Text('+').fontSize(26).fontColor('#1F1F1F').width(44).height(44).textAlign(TextAlign.Center)
          .accessibilityText('Create a notebook').onClick(() => { this.newName = ''; this.newError = ''; this.newOpen = true; });
      }.width('100%').height(56).padding({ left: 8, right: 8 }).alignItems(VerticalAlign.Center).backgroundColor('#FFFFFF');
    }
  }

  @Builder
  private NotebookRow(nb: Notebook) {
    Row() {
      if (this.selectionMode) {
        Column().width(22).height(22).border({ width: 2, color: '#1976D2', radius: 4 })
          .backgroundColor(this.selectedIds.includes(nb.id) ? '#1976D2' : Color.Transparent).margin({ left: 16, right: 12 });
      } else {
        Text('📓').fontSize(20).margin({ left: 16, right: 12 });
      }
      Text(nb.name).fontSize(16).fontColor('#1F1F1F').layoutWeight(1);
    }
    .width('100%').height(60).alignItems(VerticalAlign.Center).backgroundColor('#FFFFFF')
    .border({ width: { bottom: 0.5 }, color: '#EEEEEE' })
    .onClick(() => {
      if (this.selectionMode) { this.toggleSel(nb.id); }
      else { router.pushUrl({ url: 'pages/NotesListPage', params: { name: nb.name } }); }
    })
    .gesture(LongPressGesture({ repeat: false }).onAction(() => {
      if (!this.selectionMode) { this.ctxId = nb.id; this.ctxOpen = true; }
    }));
  }

  @Builder
  private MenuItem(label: string, onTap: () => void) {
    Text(label).width('100%').fontSize(15).fontColor('#1F1F1F').padding({ left: 24, right: 24, top: 14, bottom: 14 })
      .onClick(() => onTap());
  }

  private ctxName(): string {
    for (const nb of this.notebooks) { if (nb.id === this.ctxId) { return nb.name; } }
    return '';
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column() {
        this.TopBar();
        if (this.notebooks.length === 0) {
          Column() {
            Text('📓').fontSize(64).fontColor('#BBBBBB').margin({ bottom: 12 });
            Text('No notebooks yet').fontSize(16).fontColor('#666666');
          }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center);
        } else {
          List() {
            ForEach(this.sorted(), (nb: Notebook) => {
              ListItem() { this.NotebookRow(nb); }
            }, (nb: Notebook) => nb.id + '|' + nb.name);   // key includes name so a rename re-renders the row
          }.layoutWeight(1).width('100%');
        }
      }.width('100%').height('100%').backgroundColor('#FFFFFF');

      if (this.sortMenuOpen) {
        Column() {
          Text('Sort by').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#1F1F1F').padding(16);
          this.MenuItem('Title ascending', () => { this.sortBy = 'title_asc'; this.sortMenuOpen = false; this.persist(); });
          this.MenuItem('Title descending', () => { this.sortBy = 'title_desc'; this.sortMenuOpen = false; this.persist(); });
          this.MenuItem('Created ascending', () => { this.sortBy = 'created_asc'; this.sortMenuOpen = false; this.persist(); });
          this.MenuItem('Created descending', () => { this.sortBy = 'created_desc'; this.sortMenuOpen = false; this.persist(); });
        }.width(320).backgroundColor('#FFFFFF').borderRadius(12).shadow({ radius: 12, color: '#40000000' });
      }

      if (this.newOpen) {
        Column() {
          Text('New notebook').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#1F1F1F').padding(16);
          TextInput({ placeholder: 'Notebook name', text: this.newName })
            .id('newNotebookInput')
            .margin({ left: 16, right: 16, bottom: 8 }).onChange((v: string) => { this.newName = v; this.newError = ''; });
          if (this.newError.length > 0) { Text(this.newError).fontSize(13).fontColor('#D32F2F').padding({ left: 16, bottom: 8 }); }
          Row() {
            Text('Cancel').fontSize(15).fontColor('#1976D2').padding(16).onClick(() => { this.newOpen = false; });
            Text('Create').fontSize(15).fontColor('#1976D2').padding(16).onClick(() => this.confirmNew());
          }.justifyContent(FlexAlign.End).width('100%');
        }.width(320).backgroundColor('#FFFFFF').borderRadius(12).shadow({ radius: 12, color: '#40000000' });
      }

      if (this.renameOpen) {
        Column() {
          Text('Rename notebook').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#1F1F1F').padding(16);
          TextInput({ placeholder: 'Notebook name', text: this.renameName })
            .id('renameNotebookInput')
            .margin({ left: 16, right: 16, bottom: 8 }).onChange((v: string) => { this.renameName = v; this.renameError = ''; });
          if (this.renameError.length > 0) { Text(this.renameError).fontSize(13).fontColor('#D32F2F').padding({ left: 16, bottom: 8 }); }
          Row() {
            Text('Cancel').fontSize(15).fontColor('#1976D2').padding(16).onClick(() => { this.renameOpen = false; });
            Text('Save').fontSize(15).fontColor('#1976D2').padding(16).onClick(() => this.confirmRename());
          }.justifyContent(FlexAlign.End).width('100%');
        }.width(320).backgroundColor('#FFFFFF').borderRadius(12).shadow({ radius: 12, color: '#40000000' });
      }

      if (this.ctxOpen) {
        Column() {
          Text(this.ctxName()).fontSize(14).fontColor('#666666').padding(12);
          this.MenuItem('Rename', () => { this.renameId = this.ctxId; this.renameName = this.ctxName(); this.renameError = ''; this.ctxOpen = false; this.renameOpen = true; });
          this.MenuItem('Delete', () => this.deleteNotebook(this.ctxId));
          this.MenuItem('Select more', () => { this.ctxOpen = false; this.selectionMode = true; this.selectedIds = [this.ctxId]; });
        }.width(280).backgroundColor('#FFFFFF').borderRadius(12).shadow({ radius: 12, color: '#40000000' });
      }
    }.width('100%').height('100%');
  }
}
