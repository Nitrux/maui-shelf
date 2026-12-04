import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.mauikit.controls as Maui
import org.mauikit.filebrowsing as FB
import org.mauikit.documents as Poppler

import org.maui.shelf as Shelf

Maui.PageLayout
{
    id: root

    required property var viewerSettings
    required property var windowRoot

    signal openFileRequested(string path)

    background: null
    readonly property bool useSplitToolBars: height > width

    altHeader: Maui.Handy.isMobile && !root.useSplitToolBars
    headerMargins: Maui.Style.defaultPadding
    floatingFooter: root.useSplitToolBars
    headBar.forceCenterMiddleContent: true
    headBar.preferredHeight: Maui.Style.rowHeightAlt
    headBar.topPadding: Maui.Style.defaultPadding
    headBar.bottomPadding: Maui.Style.defaultPadding
    footBar.preferredHeight: Maui.Style.rowHeightAlt
    footBar.topPadding: Maui.Style.defaultPadding
    footBar.bottomPadding: Maui.Style.defaultPadding
    footerMargins: root.useSplitToolBars ? Maui.Style.defaultPadding : 0

    property bool selectionMode: false
    property bool navigationPending: false

    onVisibleChanged:
    {
        if (visible)
            navigationPending = false
    }

    function openDocument(path)
    {
        _menu.close()
        navigationPending = true
        root.openFileRequested(path)
    }

    function applyTypeFilter(index)
    {
        _typeFilter.currentIndex = index
        _mobileTypeFilter.currentIndex = index
        _libraryList.sources = _typeFilter._sources[index]
    }

    function setCurrentLibraryIndex(index)
    {
        if (!_browser.currentView)
            return

        _browser.currentView.currentIndex = index
        _browser.currentView.forceActiveFocus()
    }

    FB.DeleteDialog
    {
        id: _deleteFilesDialog
        onConfirmed: (urls) =>
        {
            _libraryList.removeFiles(urls)
            if (_selectionbar.count > 0 && urls.length === _selectionbar.count
                    && urls.every(url => _selectionbar.contains(url)))
            {
                _selectionbar.clear()
                root.selectionMode = false
            }
        }
    }

    LibraryMenu
    {
        id: _menu
        index: _browser.currentIndex
        model: _libraryModel
    }

    Component
    {
        id: _continueReadingComponent

        Rectangle
        {
            id: _continueReading
            color: Maui.Theme.alternateBackgroundColor
            radius: Maui.Style.radiusV
            border.color: Maui.Theme.backgroundColor
            border.width: 1

            implicitHeight: _recentHeader.implicitHeight
                            + Maui.Style.space.medium
                            + 172
                            + Maui.Style.space.medium
                            + _clearButton.implicitHeight
                            + (Maui.Style.contentMargins * 2)

            Maui.SectionHeader
            {
                id: _recentHeader
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Maui.Style.contentMargins
                text1: i18n("Continue Reading")
                text2: i18n("Open a recent document to continue reading where you left off.")
            }

            Button
            {
                id: _clearButton
                text: i18n("Clear All")
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: Maui.Style.contentMargins
                onClicked: Shelf.ReadingProgress.clearRecent()
            }

            Flickable
            {
                id: _recentList
                anchors.top: _recentHeader.bottom
                anchors.topMargin: Maui.Style.space.medium
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: _clearButton.top
                anchors.bottomMargin: Maui.Style.space.medium
                clip: true
                contentWidth: _recentRow.width + (horizontalPadding * 2)
                contentHeight: height
                boundsBehavior: Flickable.StopAtBounds
                flickableDirection: Flickable.HorizontalFlick
                leftMargin: horizontalPadding
                rightMargin: horizontalPadding

                readonly property int delegateWidth: 148
                readonly property int delegateSpacing: Maui.Style.space.medium
                readonly property int horizontalPadding: Maui.Style.space.medium

                ScrollBar.horizontal: ScrollBar
                {
                    policy: ScrollBar.AsNeeded
                    visible: _recentList.contentWidth > _recentList.width
                }

                Row
                {
                    id: _recentRow
                    x: _recentList.horizontalPadding
                    height: _recentList.height - (_recentList.ScrollBar.horizontal && _recentList.ScrollBar.horizontal.visible ? _recentList.ScrollBar.horizontal.height : 0)
                    spacing: _recentList.delegateSpacing

                    Repeater
                    {
                        model: Shelf.ReadingProgress.recentFiles

                        delegate: Maui.GridBrowserDelegate
                        {
                            required property var modelData

                            height: _recentRow.height
                            width: _recentList.delegateWidth

                            imageSource: viewerSettings.showThumbnails ? (modelData.preview || modelData.thumbnail || "") : ""
                            iconSource: modelData.icon || "application-pdf"
                            iconSizeHint: Maui.Style.iconSizes.big
                            imageHeight: 80
                            imageWidth: _recentList.delegateWidth

                            label1.text: modelData.label || ""
                            label2.text: modelData.page > 0
                                         ? (modelData.totalPages > 0
                                            ? i18n("p. %1 / %2", modelData.page + 1, modelData.totalPages)
                                            : i18n("p. %1", modelData.page + 1))
                                         : ""
                            template.fillMode: Image.PreserveAspectFit
                            template.labelSizeHint: 28

                            onClicked: root.openDocument(modelData.url || modelData.path)
                        }
                    }
                }
            }
        }
    }

    leftContent: [
        Maui.ToolButtonMenu
        {
            icon.name: viewerSettings.viewType === Maui.AltBrowser.ViewType.List ? "view-list-details" : "view-list-icons"

            MenuItem
            {
                text: i18n("List")
                checkable: true
                icon.name: "view-list-details"
                checked: viewerSettings.viewType === Maui.AltBrowser.ViewType.List
                onTriggered: viewerSettings.viewType = Maui.AltBrowser.ViewType.List
            }

            MenuItem
            {
                text: i18n("Grid")
                checkable: true
                icon.name: "view-list-icons"
                checked: viewerSettings.viewType === Maui.AltBrowser.ViewType.Grid
                onTriggered: viewerSettings.viewType = Maui.AltBrowser.ViewType.Grid
            }

            MenuSeparator {}

            MenuItem
            {
                text: i18n("Title")
                checkable: true
                checked: _libraryModel.sort === "label"
                onTriggered: _libraryModel.sort = "label"
            }

            MenuItem
            {
                text: i18n("Date")
                checkable: true
                checked: _libraryModel.sort === "modified"
                onTriggered: _libraryModel.sort = "modified"
            }

            MenuItem
            {
                text: i18n("Size")
                checkable: true
                checked: _libraryModel.sort === "size"
                onTriggered: _libraryModel.sort = "size"
            }

            MenuSeparator {}

            MenuItem
            {
                text: i18n("Ascending")
                checked: _libraryModel.sortOrder === Qt.AscendingOrder
                onTriggered: _libraryModel.sortOrder = Qt.AscendingOrder
            }

            MenuItem
            {
                text: i18n("Descending")
                checked: _libraryModel.sortOrder === Qt.DescendingOrder
                onTriggered: _libraryModel.sortOrder = Qt.DescendingOrder
            }
        },

        ToolSeparator
        {
            bottomPadding: 10
            topPadding: 10
        }
    ]

    middleContent: Item
    {
        Layout.fillWidth: true
        implicitHeight: _librarySearchField.implicitHeight

        Maui.SearchField
        {
            id: _librarySearchField
            anchors.centerIn: parent
            width: Math.min(parent.width, Maui.Style.units.gridUnit * 24)
            placeholderText: i18n("Search...")
            onAccepted: _libraryModel.filter = text
            onCleared: _libraryModel.filter = ""
        }
    }

    rightContent: [
        ToolSeparator
        {
            visible: root.useSplitToolBars
            bottomPadding: 10
            topPadding: 10
        },

        Label
        {
            visible: !root.useSplitToolBars
            text: i18n("Show")
            font.weight: Font.DemiBold
            verticalAlignment: Text.AlignVCenter
        },

        ComboBox
        {
            id: _typeFilter
            visible: !root.useSplitToolBars
            implicitWidth: 120

            model: [i18n("All"), i18n("PDFs"), i18n("EPUBs"), i18n("Comics")]

            readonly property var _sources: [
                ["collection:///"],
                ["documents:///"],
                ["epubs:///"],
                ["comics:///"]
            ]

            onActivated: (idx) => root.applyTypeFilter(idx)
        },

        ToolSeparator
        {
            visible: !root.useSplitToolBars
            bottomPadding: 10
            topPadding: 10
        },

        Maui.ToolButtonMenu
        {
            icon.name: "overflow-menu"

            MenuItem
            {
                text: i18n("Shortcuts")
                icon.name: "configure-shortcuts"
                onTriggered: windowRoot.openShortcutsDialog()
            }

            MenuItem
            {
                text: i18n("Settings")
                icon.name: "settings-configure"
                onTriggered: windowRoot.openSettingsDialog()
            }

            MenuItem
            {
                text: i18n("About")
                icon.name: "documentinfo"
                onTriggered: windowRoot.about()
            }
        }
    ]

    footerColumn: [
        Maui.ToolBar
        {
            visible: root.useSplitToolBars
            width: parent ? parent.width : 0
            position: ToolBar.Footer
            background: Rectangle
            {
                color: Maui.Theme.backgroundColor
                radius: Maui.Style.radiusV
                border.color: Maui.Theme.alternateBackgroundColor
                border.pixelAligned: false
                antialiasing: true
            }

            middleContent: RowLayout
            {
                Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                spacing: Maui.Style.space.small

                Label
                {
                    text: i18n("Show")
                    font.weight: Font.DemiBold
                    verticalAlignment: Text.AlignVCenter
                }

                ComboBox
                {
                    id: _mobileTypeFilter
                    implicitWidth: 120
                    currentIndex: _typeFilter.currentIndex
                    model: _typeFilter.model

                    onActivated: (index) => root.applyTypeFilter(index)
                }
            }
        }
    ]

    readonly property bool hasRecentFiles: Shelf.ReadingProgress.recentFiles.length > 0
    readonly property int recentSectionPadding: Maui.Style.space.medium
    readonly property int recentSectionHeight: hasRecentFiles
                                              ? Math.min(440, Math.max(156, Math.ceil((_continueLoader.item ? _continueLoader.item.implicitHeight : 220) + (recentSectionPadding * 2))))
                                              : 0

    ColumnLayout
    {
        anchors.fill: parent
        spacing: Maui.Style.space.medium

        Item
        {
            visible: root.hasRecentFiles
            Layout.fillWidth: true
            Layout.preferredHeight: visible ? root.recentSectionHeight : 0
            Layout.minimumHeight: 0
            Layout.maximumHeight: 440
            clip: true

            Loader
            {
                id: _continueLoader
                anchors.fill: parent
                anchors.margins: root.recentSectionPadding
                active: root.hasRecentFiles
                visible: active
                asynchronous: true
                sourceComponent: _continueReadingComponent

                Connections
                {
                    target: Shelf.ReadingProgress
                    function onRecentFilesChanged()
                    {
                        _continueLoader.active = root.hasRecentFiles
                    }
                }
            }
        }

        Item
        {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            Maui.AltBrowser
            {
                id: _browser
                anchors.fill: parent
                clip: true
                background: null
                headBar.visible: false
                viewType: viewerSettings.viewType
                enableLassoSelection: true
                gridView.itemSize: Math.min(180, Math.floor(gridView.availableWidth / 3))
                gridView.itemHeight: 220

                Connections
                {
                    target: _browser.currentView
                    function onItemsSelected(indexes)
                    {
                        for (var i in indexes)
                        {
                            const item = _browser.model.get(indexes[i])
                            _selectionbar.append(item.path, item)
                        }
                    }
                }

                holder.visible: _browser.count === 0
                holder.title: i18n("Nothing here!")
                holder.body: i18n("Add sources to manage your documents.")
                holder.emoji: "document-new"
                model: Maui.BaseModel
                {
                    id: _libraryModel
                    sort: "modified"
                    sortOrder: Qt.DescendingOrder
                    filterRole: "label"
                    recursiveFilteringEnabled: true
                    sortCaseSensitivity: Qt.CaseInsensitive
                    filterCaseSensitivity: Qt.CaseInsensitive
                    list: Shelf.LibraryList
                    {
                        id: _libraryList
                        autoScan: viewerSettings.autoScan
                    }
                }

                gridDelegate: Item
                {
                    height: GridView.view.cellHeight
                    width: GridView.view.cellWidth

                    Maui.GridBrowserDelegate
                    {
                        id: _gridTemplate
                        anchors.fill: parent
                        anchors.margins: !windowRoot.isWide ? Maui.Style.space.tiny : Maui.Style.space.big
                        imageHeight: _browser.gridView.itemSize
                        imageWidth: _browser.gridView.itemSize
                        isCurrentItem: parent.GridView.isCurrentItem || checked
                        label1.text: model.label
                        label2.text: Maui.Handy.formatSize(model.size)
                        imageSource: viewerSettings.showThumbnails ? (model.thumbnail || model.preview || "") : ""
                        iconSource: model.icon
                        iconSizeHint: Maui.Style.iconSizes.huge
                        template.labelSizeHint: 32
                        template.fillMode: Image.PreserveAspectFit
                        checkable: root.selectionMode
                        checked: _selectionbar.contains(model.path)
                        onToggled: _selectionbar.append(model.path, _browser.model.get(index))

                        Connections
                        {
                            target: _selectionbar
                            function onUriRemoved(uri)
                            {
                                if (uri === model.path)
                                    _gridTemplate.checked = false
                            }

                            function onUriAdded(uri)
                            {
                                if (uri === model.path)
                                    _gridTemplate.checked = true
                            }

                            function onCleared()
                            {
                                _gridTemplate.checked = false
                            }
                        }

                        onClicked: (mouse) =>
                        {
                            root.setCurrentLibraryIndex(index)
                            const item = _browser.model.get(index)

                            if (root.selectionMode || (mouse.button === Qt.LeftButton && (mouse.modifiers & Qt.ControlModifier)))
                            {
                                _selectionbar.append(item.path, item)
                            }
                            else if (Maui.Handy.singleClick)
                            {
                                root.openDocument(item.url)
                            }
                        }

                        onDoubleClicked:
                        {
                            root.setCurrentLibraryIndex(index)
                            if (!Maui.Handy.singleClick && !root.selectionMode)
                            {
                                const item = _browser.model.get(index)
                                root.openDocument(item.url)
                            }
                        }

                        onPressAndHold:
                        {
                            if (root.navigationPending)
                                return

                            root.setCurrentLibraryIndex(index)
                            _menu.show()
                        }

                        onRightClicked:
                        {
                            if (root.navigationPending)
                                return

                            root.setCurrentLibraryIndex(index)
                            _menu.show()
                        }
                    }
                }

                listDelegate: Maui.ListBrowserDelegate
                {
                    id: _listDelegate
                    isCurrentItem: ListView.isCurrentItem || checked
                    height: Math.floor(Maui.Style.rowHeight * 1.6)
                    width: ListView.view.width
                    label1.text: model.label
                    label2.text: Maui.Handy.formatSize(model.size)
                    label3.text: Qt.formatDateTime(new Date(model.modified), "d MMM yyyy")
                    imageSource: viewerSettings.showThumbnails ? (model.thumbnail || model.preview || "") : ""
                    iconSource: model.icon
                    iconSizeHint: Maui.Style.iconSizes.medium
                    checkable: root.selectionMode
                    checked: _selectionbar.contains(model.path)
                    onToggled: _selectionbar.append(model.path, _browser.model.get(index))

                    Connections
                    {
                        target: _selectionbar
                        function onUriRemoved(uri)
                        {
                            if (uri === model.path)
                                _listDelegate.checked = false
                        }

                        function onUriAdded(uri)
                        {
                            if (uri === model.path)
                                _listDelegate.checked = true
                        }

                        function onCleared()
                        {
                            _listDelegate.checked = false
                        }
                    }

                    onClicked: (mouse) =>
                    {
                        root.setCurrentLibraryIndex(index)
                        const item = _browser.model.get(index)

                        if (root.selectionMode || (mouse.button === Qt.LeftButton && (mouse.modifiers & Qt.ControlModifier)))
                        {
                            _selectionbar.append(item.path, item)
                        }
                        else if (Maui.Handy.singleClick)
                        {
                            root.openDocument(item.url)
                        }
                    }

                    onDoubleClicked:
                    {
                        root.setCurrentLibraryIndex(index)
                        if (!Maui.Handy.singleClick && !root.selectionMode)
                        {
                            const item = _browser.model.get(index)
                            root.openDocument(item.url)
                        }
                    }

                    onPressAndHold:
                    {
                        if (root.navigationPending)
                            return

                        root.setCurrentLibraryIndex(index)
                        _menu.show()
                    }

                    onRightClicked:
                    {
                        if (root.navigationPending)
                            return

                        root.setCurrentLibraryIndex(index)
                        _menu.show()
                    }
                }
            }
        }
    }

    Maui.SelectionBar
    {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Maui.Style.space.medium
        id: _selectionbar
        width: parent ? Math.min(parent.width - (Maui.Style.space.medium * 2), implicitWidth) : implicitWidth
        maxListHeight: root.height - Maui.Style.space.medium

        listDelegate: Maui.ListBrowserDelegate
        {
            width: Maui.Style.iconSizes.big + Maui.Style.space.medium
            height: Maui.Style.iconSizes.big + Maui.Style.space.small
            label1.text: ""
            label2.text: ""
            imageSource: viewerSettings.showThumbnails ? (model.thumbnail || model.preview || "") : ""
            iconSource: model.icon
            iconSizeHint: Maui.Style.iconSizes.big
            checked: true
            checkable: true
            background: Item {}
            onToggled: _selectionbar.removeAtIndex(index)
        }

        onExitClicked:
        {
            clear()
            root.selectionMode = false
        }

        Action
        {
            text: ""
            icon.name: "edit-delete"
            onTriggered:
            {
                removeFiles(_selectionbar.uris)
            }
        }
    }

    function filterSelection(url)
    {
        if (_selectionbar.contains(url))
            return _selectionbar.uris

        return [url]
    }

    function openFolders(paths)
    {
        _libraryList.sources = paths
    }

    function removeFiles(urls)
    {
        if (!urls || urls.length === 0)
            return

        _deleteFilesDialog.urls = Array.from(urls)
        _deleteFilesDialog.open()
    }

}
