/* SPDX-FileCopyrightText: 2026 Nolan Bragan
 * SPDX-License-Identifier: GPL-2.0-or-later
 */
import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation {
    id: presentation

    function nextSlide() {
        presentation.goToNextSlide();
    }

    Timer {
        id: advanceTimer
        interval: 5000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: nextSlide()
    }

    Slide {
        centeredText: qsTr("Installing Apexis OS")
    }

    Slide {
        centeredText: qsTr("Performance-oriented Arch, rolling release")
    }

    Slide {
        centeredText: qsTr("Btrfs snapshots protect your system")
    }

    function onActivate() {
        presentation.currentSlide = 0;
    }

    function onLeave() {
    }
}
