import QtQuick
import QtQuick.Controls

import org.mauikit.controls as Maui

Maui.InfoDialog
{
    id: control
    padding: 0
    spacing: Maui.Style.space.small
    width: parent ? Math.min(implicitWidth, parent.width - leftMargin - rightMargin) : implicitWidth
    height: parent ? Math.min(implicitHeight, parent.height - topMargin - bottomMargin) : implicitHeight
    Binding
    {
        target: control.contentItem
        property: "rightPadding"
        value: Maui.Style.contentMargins + control.contentItem.effectiveScrollBarWidth
    }
    Binding
    {
        target: control.footer
        property: "padding"
        value: Maui.Style.contentMargins
    }

    title: i18n("Shortcuts")

    Maui.SectionGroup
    {
        template.leftPadding: 0
        leftPadding: 0
        rightPadding: 0
        title: i18n("Reader")

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("Fullscreen")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false
                Action { text: "F11" }
            }
        }
    }

    Maui.SectionGroup
    {
        template.leftPadding: 0
        leftPadding: 0
        rightPadding: 0
        title: i18n("Document")

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("First Page")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false
                Action { text: "Home" }
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("Last Page")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false
                Action { text: "End" }
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("Search")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false
                Action { text: "Ctrl" }
                Action { text: "F" }
            }
        }
    }
}
