/*
 *   Copyright 2020 Camilo Higuita <milo.h@aol.com>
 *
 *   This program is free software; you can redistribute it and/or modify
 *   it under the terms of the GNU Library General Public License as
 *   published by the Free Software Foundation; either version 2, or
 *   (at your option) any later version.
 *
 *   This program is distributed in the hope that it will be useful,
 *   but WITHOUT ANY WARRANTY; without even the implied warranty of
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *   GNU General Public License for more details
 *
 *   You should have received a copy of the GNU Library General Public
 *   License along with this program; if not, write to the
 *   Free Software Foundation, Inc.,
 *   51 Franklin Street, Fifth Floor, Boston, MA  02110-1301, USA.
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.maui.shelf
import org.mauikit.controls as Maui
import org.mauikit.filebrowsing as FB

Maui.SettingsDialog
{
    id: control

    property var viewerSettings

    Maui.InfoDialog
    {
        id: confirmationDialog
        implicitWidth: Maui.Style.units.gridUnit * 22
        template.iconSizeHint: 32
        template.iconVisible: true
        template.visible: true
        Binding
        {
            target: confirmationDialog.footer.contentItem
            property: "layoutDirection"
            value: Qt.RightToLeft
        }
        padding: 0
        spacing: Maui.Style.space.small
        width: parent ? Math.min(implicitWidth, parent.width - leftMargin - rightMargin) : implicitWidth
        height: parent ? Math.min(implicitHeight, parent.height - topMargin - bottomMargin) : implicitHeight
        Binding
        {
            target: confirmationDialog.contentItem
            property: "rightPadding"
            value: Maui.Style.contentMargins + confirmationDialog.contentItem.effectiveScrollBarWidth
        }
        Binding
        {
            target: confirmationDialog.footer
            property: "padding"
            value: Maui.Style.contentMargins
        }
        property string url : ""

        title : "Remove Source"
        message : "Are you sure you want to remove the source: \n "+url
        template.iconSource: "emblem-warning"

        standardButtons: Dialog.Discard | Dialog.Cancel
        Component.onCompleted: standardButton(Dialog.Discard).text = i18n("Remove")

        onDiscarded:
        {
            if(url.length>0)
                Library.removeSource(url)
            confirmationDialog.close()
        }

        onRejected: confirmationDialog.close()
    }

    Maui.SectionGroup
    {
        title: i18n("General")
        Maui.FlexSectionItem
        {
            label1.text: i18n("Auto Scan")
            label2.text: i18n("Automatically rescan document sources while Shelf is open to keep your collection up to date.")

            Switch
            {
                checkable: true
                checked: viewerSettings.autoScan
                onToggled: viewerSettings.autoScan = !viewerSettings.autoScan
            }
        }


        Maui.FlexSectionItem
        {
            label1.text: i18n("Previews")
            label2.text: i18n("Display thumbnail previews.")

            Switch
            {
                checkable: true
                checked: viewerSettings.showThumbnails
                onToggled: viewerSettings.showThumbnails = !viewerSettings.showThumbnails
            }
        }
    }

    function cleanSourcePath(path)
    {
        var value = String(path || "")

        if(value.startsWith("file://"))
            value = value.replace("file://", "")

        return value.replace(FB.FM.homePath(), "~")
    }

    Maui.SectionGroup
    {
        title: i18n("Text Detection")

        Maui.FlexSectionItem
        {
            label1.text: i18n("Enable OCR")
            label2.text: i18n("Enable optical character recognition when supported by the document viewer.")

            Switch
            {
                checked: viewerSettings.enableOCR
                onToggled: viewerSettings.enableOCR = !viewerSettings.enableOCR
            }
        }
    }

    Maui.SectionGroup
    {
        title: i18n("Sources")

        ColumnLayout
        {
            Layout.fillWidth: true
            spacing: Maui.Style.space.medium

            Repeater
            {

                id: _sourcesList

                model: Library.sources

                delegate: Maui.ListDelegate
                {
                    Layout.fillWidth: true
                    template.iconSource: modelData.icon
                    template.iconSizeHint: Maui.Style.iconSizes.small
                    template.label1.text: modelData.label
                    template.label2.text: control.cleanSourcePath(modelData.path)

                    template.content: ToolButton
                    {
                        icon.name: "edit-clear"
                        flat: true
                        onClicked:
                        {
                            confirmationDialog.url = modelData.path
                            confirmationDialog.open()
                        }
                    }
                }
            }

            Button
            {
                Layout.fillWidth: true
                text: i18n("Add")
                onClicked:
                {
                    var props = ({'browser.settings.onlyDirs' : true,
                                     'callback' : function(urls)
                                     {
                                         Library.addSources(urls)
                                     }})
                    var dialog = _fileDialog.createObject(root, props)
                    dialog.open()
                }
            }
        }
    }

}
