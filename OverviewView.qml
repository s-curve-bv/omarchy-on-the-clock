pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import qs.Commons
import qs.Ui
import "Model.js" as Model

// One month against its target, the year so far, and per-project hours,
// income and budget use.
Column {
  id: view

  property var service: null
  property var panel: null

  readonly property var db: service ? service.db : Model.defaults()
  readonly property string today: service ? service.today : Model.dateKey(new Date())
  // Share of today's work hours that has passed: only that much of today
  // counts toward the pace.
  readonly property real todayDone: Model.workDayDone(service ? service.now : Date.now(), db.settings)
  readonly property string currency: db.settings.currency
  readonly property var workDays: db.settings.workDays
  readonly property var holidayWeeks: db.settings.holidayWeeks

  property string month: Model.monthKey(today)
  readonly property string year: month.slice(0, 4)
  readonly property var mRange: Model.monthRange(month)
  readonly property var yRange: Model.yearRange(year)
  readonly property var mTotals: Model.totals(db, mRange[0], mRange[1])
  readonly property var yTotals: Model.totals(db, yRange[0], yRange[1])
  readonly property var allTotals: Model.totals(db, null, null)
  readonly property real mTarget: Model.monthTarget(db, month)
  readonly property real yTarget: Number(db.targets.year) || 0
  readonly property var mPace: Model.pace(mTotals.income, mTarget, mRange[0], mRange[1], today, workDays, holidayWeeks, todayDone)
  readonly property var yPace: Model.pace(yTotals.income, yTarget, yRange[0], yRange[1], today, workDays, holidayWeeks, todayDone)

  readonly property var monthIncomes: {
    var out = []
    for (var i = 1; i <= 12; i++) {
      var mk = year + "-" + (i < 10 ? "0" + i : i)
      var r = Model.monthRange(mk)
      out.push({ month: mk, income: Model.totals(db, r[0], r[1]).income })
    }
    return out
  }
  // The chart's lines: an average month (the year target / 12, or the fixed
  // monthly target), and with a year target each month's own target, from
  // what was left of the year when it started: up after a slow month, down
  // after a good one. Months to come show what they need as of now.
  readonly property real avgTarget: yTarget > 0 ? yTarget / 12 : (Number(db.targets.month) || 0)
  readonly property var monthNeeds: monthIncomes.map(function(x) {
    return yTarget > 0 ? Model.monthTarget(db, x.month) : -1
  })
  readonly property bool showNeeds: monthNeeds.some(function(v) { return v >= 0 })
  readonly property real chartMax: Math.max(avgTarget, monthNeeds.reduce(function(m, v) { return Math.max(m, v) }, 0),
                                            monthIncomes.reduce(function(m, x) { return Math.max(m, x.income) }, 0), 1)

  readonly property int hoursW: Style.space(64)
  readonly property int incomeW: Style.space(90)
  readonly property int budgetW: Style.space(200)

  function money(v) { return Model.fmtMoney(v, currency) }
  function pct(a, b) { return b > 0 ? Math.round(a / b * 100) + "%" : "" }

  // Two plain sentences: where the current pace ends up, and what it takes
  // to still reach the target. `unit` is "month" or "year".
  function forecast(p, actual, target, unit) {
    if (target <= 0) return "Set a " + (unit === "month" ? "monthly" : "yearly") + " target in Admin to see whether you're on track."
    if (p.done) {
      var end = actual - target
      return "Ended at " + money(actual) + ", " + pct(actual, target) + " of the target ("
           + (end >= 0 ? money(end) + " above" : money(-end) + " short") + ")."
    }
    if (p.total === 0) return "No work days this " + unit + ": it's all holiday."
    if (!p.started) return "This " + unit + " hasn't started yet."
    if (actual >= target) return "Target reached: " + money(actual) + " so far, " + money(actual - target) + " above the target."
    // Less than a work day in, a pace says nothing yet.
    if (p.elapsed < 1) return "Too early for a forecast: " + money(actual) + " so far, less than a work day into the " + unit + "."
    var diff = p.projected - target
    return "At your current pace you'll end the " + unit + " at " + money(p.projected) + ", "
         + (diff >= 0 ? money(diff) + " above" : money(-diff) + " short of") + " the target."
  }

  function needed(p, actual, target) {
    // Holidays make the day counts fractional; whole days read better.
    var days = Math.round(p.remaining)
    if (target <= 0 || p.done || actual >= target || days <= 0) return ""
    return "To reach " + money(target) + ", bill " + money(p.neededPerDay) + " per work day for the "
         + days + (days === 1 ? " work day" : " work days") + " left."
  }

  function behind(p, actual, target) {
    return target > 0 && !p.done && p.elapsed >= 1 && actual < target && p.projected < target
  }

  spacing: Style.spacing.lg

  component ColumnHeader: Text {
    horizontalAlignment: Text.AlignRight
    color: view.panel.dim
    font.family: view.panel.font
    font.pixelSize: Style.font.caption
    font.bold: true
  }

  // ---- Month navigation ----
  Row {
    spacing: Style.spacing.md

    Button { text: "‹"; fontFamily: view.panel.font; onClicked: view.month = Model.addMonths(view.month, -1) }
    Text {
      anchors.verticalCenter: parent.verticalCenter
      width: Style.space(180)
      horizontalAlignment: Text.AlignHCenter
      text: Qt.formatDate(Model.parseKey(view.month + "-01"), "MMMM yyyy")
      color: view.panel.fg
      font.family: view.panel.font
      font.pixelSize: Style.font.title
      font.bold: true
    }
    Button { text: "›"; fontFamily: view.panel.font; onClicked: view.month = Model.addMonths(view.month, 1) }
    Button {
      visible: view.month !== Model.monthKey(view.today)
      text: "Back to this month"
      fontFamily: view.panel.font
      onClicked: view.month = Model.monthKey(view.today)
    }
  }

  // ---- Month ----
  Column {
    width: parent.width
    spacing: Style.spacing.md

    Row {
      spacing: Style.spacing.lg
      Text {
        text: view.money(view.mTotals.income)
        color: view.panel.fg
        font.family: view.panel.font
        font.pixelSize: Style.font.display
        font.bold: true
      }
      Text {
        anchors.baseline: parent.children[0].baseline
        text: view.mTarget > 0 ? "of " + view.money(view.mTarget) + " · " + view.pct(view.mTotals.income, view.mTarget) : "no monthly target"
        color: view.panel.dim
        font.family: view.panel.font
        font.pixelSize: Style.font.subtitle
      }
    }

    ProgressBar {
      width: parent.width
      fraction: view.mTarget > 0 ? view.mTotals.income / view.mTarget : 0
      marker: view.mTarget > 0 && !view.mPace.done && view.mPace.total > 0 ? view.mPace.elapsed / view.mPace.total : -1
      foreground: view.panel.fg
    }

    Text {
      text: "Hours " + Model.fmtHours(view.mTotals.minutes) + " · billable " + Model.fmtHours(view.mTotals.billableMinutes)
            + (view.mTotals.billableMinutes > 0 ? " · avg " + view.money(view.mTotals.income / (view.mTotals.billableMinutes / 60)) + "/h" : "")
      color: view.panel.fg
      font.family: view.panel.font
      font.pixelSize: Style.font.body
    }

    Text {
      width: parent.width
      wrapMode: Text.WordWrap
      text: view.forecast(view.mPace, view.mTotals.income, view.mTarget, "month")
      color: view.behind(view.mPace, view.mTotals.income, view.mTarget) ? view.panel.urgent : view.panel.fg
      font.family: view.panel.font
      font.pixelSize: Style.font.body
    }
    Text {
      visible: text !== ""
      width: parent.width
      wrapMode: Text.WordWrap
      text: view.needed(view.mPace, view.mTotals.income, view.mTarget)
      color: view.panel.dim
      font.family: view.panel.font
      font.pixelSize: Style.font.body
    }
  }

  PanelSeparator { width: view.width; foreground: view.panel.fg }

  // ---- Year ----
  Column {
    width: parent.width
    spacing: Style.spacing.md

    PanelSectionHeader { text: "YEAR " + view.year; foreground: view.panel.fg; fontFamily: view.panel.font }

    Row {
      spacing: Style.spacing.lg
      Text {
        text: view.money(view.yTotals.income)
        color: view.panel.fg
        font.family: view.panel.font
        font.pixelSize: Style.font.heading
        font.bold: true
      }
      Text {
        anchors.baseline: parent.children[0].baseline
        text: (view.yTarget > 0 ? "of " + view.money(view.yTarget) + " · " + view.pct(view.yTotals.income, view.yTarget) + " · " : "")
              + Model.fmtHours(view.yTotals.minutes) + " h"
        color: view.panel.dim
        font.family: view.panel.font
        font.pixelSize: Style.font.body
      }
    }

    ProgressBar {
      width: parent.width
      fraction: view.yTarget > 0 ? view.yTotals.income / view.yTarget : 0
      marker: view.yTarget > 0 && !view.yPace.done && view.yPace.total > 0 ? view.yPace.elapsed / view.yPace.total : -1
      foreground: view.panel.fg
    }

    Text {
      width: parent.width
      wrapMode: Text.WordWrap
      text: view.forecast(view.yPace, view.yTotals.income, view.yTarget, "year")
      color: view.behind(view.yPace, view.yTotals.income, view.yTarget) ? view.panel.urgent : view.panel.fg
      font.family: view.panel.font
      font.pixelSize: Style.font.body
    }
    Text {
      visible: text !== ""
      width: parent.width
      wrapMode: Text.WordWrap
      text: view.needed(view.yPace, view.yTotals.income, view.yTarget)
      color: view.panel.dim
      font.family: view.panel.font
      font.pixelSize: Style.font.body
    }

    // Income per month, with an average month and each month's own target.
    // Click to open a month.
    Item {
      id: chart
      width: parent.width
      clip: true
      height: Style.space(90)
      readonly property real colW: width / 12
      readonly property real plotH: height - Style.space(16)

      Repeater {
        model: view.monthIncomes
        delegate: Item {
          id: monthBar
          required property var modelData
          required property int index
          x: index * chart.colW
          width: chart.colW
          height: chart.height

          Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: label.top
            anchors.bottomMargin: Style.spacing.xs
            width: chart.colW * 0.55
            height: Math.max(monthBar.modelData.income > 0 ? 2 : 0, chart.plotH * monthBar.modelData.income / view.chartMax)
            radius: Style.cornerRadius
            color: monthBar.modelData.month === view.month ? view.panel.accent : Qt.rgba(view.panel.fg.r, view.panel.fg.g, view.panel.fg.b, monthMouse.containsMouse ? 0.5 : 0.3)
          }
          Text {
            id: label
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(Model.parseKey(monthBar.modelData.month + "-01"), "MMM")
            color: monthBar.modelData.month === view.month ? view.panel.accent : view.panel.dim
            font.family: view.panel.font
            font.pixelSize: Style.font.caption
          }
          MouseArea {
            id: monthMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: view.month = monthBar.modelData.month
          }
        }
      }

      // An average month, dashed so it reads as a reference line, not a bar.
      Row {
        visible: view.avgTarget > 0
        y: chart.plotH - chart.plotH * view.avgTarget / view.chartMax
        spacing: Style.space(4)
        opacity: 0.5

        Repeater {
          model: Math.ceil(chart.width / Style.space(10))
          delegate: Rectangle { width: Style.space(6); height: 1; color: view.panel.fg }
        }
      }

      // Each month's own target, one line through the middle of the months.
      Shape {
        anchors.fill: parent
        visible: view.showNeeds
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
          strokeColor: view.panel.accent
          strokeWidth: 2
          fillColor: "transparent"
          capStyle: ShapePath.RoundCap
          joinStyle: ShapePath.RoundJoin
          PathPolyline {
            path: view.monthNeeds.map(function(v, i) {
              return Qt.point((i + 0.5) * chart.colW, chart.plotH - chart.plotH * Math.max(0, v) / view.chartMax)
            })
          }
        }
      }
    }

    Text {
      visible: view.avgTarget > 0
      width: parent.width
      wrapMode: Text.WordWrap
      textFormat: Text.PlainText
      text: "- - an average month, " + view.money(view.avgTarget)
            + (view.showNeeds ? "   ── each month's target, from what was left of the year" : "")
      color: view.panel.faint
      font.family: view.panel.font
      font.pixelSize: Style.font.caption
    }
  }

  PanelSeparator { width: view.width; foreground: view.panel.fg }

  // ---- Projects this month ----
  PanelSectionHeader { text: "PROJECTS · " + Qt.formatDate(Model.parseKey(view.month + "-01"), "MMMM").toUpperCase(); foreground: view.panel.fg; fontFamily: view.panel.font }

  Column {
    width: parent.width
    spacing: Style.spacing.xs

    Row {
      Item { width: view.width - view.hoursW - view.incomeW - view.budgetW; height: 1 }
      ColumnHeader { width: view.hoursW; text: "Hours" }
      ColumnHeader { width: view.incomeW; text: "Income" }
      ColumnHeader { width: view.budgetW; text: "Budget used (all time)" }
    }

    Repeater {
      model: view.db.customers

      delegate: Column {
        id: cust
        required property var modelData
        readonly property var projects: view.db.projects.filter(function(p) {
          return p.customerId === cust.modelData.id && (!p.archived || view.mTotals.byProject[p.id])
        })
        readonly property var ct: view.mTotals.byCustomer[modelData.id] || { minutes: 0, income: 0 }
        visible: projects.length > 0 && (!modelData.archived || ct.minutes > 0)
        width: view.width
        spacing: Style.spacing.xxs
        topPadding: Style.spacing.sm

        Row {
          Text {
            width: view.width - view.hoursW - view.incomeW - view.budgetW
            text: cust.modelData.name
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: view.panel.fg
            font.family: view.panel.font
            font.pixelSize: Style.font.body
            font.bold: true
          }
          Text {
            width: view.hoursW
            horizontalAlignment: Text.AlignRight
            text: Model.fmtHours(cust.ct.minutes)
            color: view.panel.fg
            font.family: view.panel.font
            font.pixelSize: Style.font.body
            font.bold: true
          }
          Text {
            width: view.incomeW
            horizontalAlignment: Text.AlignRight
            text: view.money(cust.ct.income)
            color: view.panel.fg
            font.family: view.panel.font
            font.pixelSize: Style.font.body
            font.bold: true
          }
        }

        Repeater {
          model: cust.projects
          delegate: Row {
            id: prow
            required property var modelData
            readonly property var pt: view.mTotals.byProject[modelData.id] || { minutes: 0, income: 0 }
            readonly property var budget: Model.budgetUsage(view.db, modelData, view.allTotals)

            Text {
              width: view.width - view.hoursW - view.incomeW - view.budgetW
              leftPadding: Style.spacing.lg
              text: prow.modelData.name + (prow.modelData.billable === false ? "  (internal)" : "") + "  · " + view.money(Model.rateFor(view.db, prow.modelData)) + "/h"
              textFormat: Text.PlainText
              elide: Text.ElideRight
              color: view.panel.dim
              font.family: view.panel.font
              font.pixelSize: Style.font.body
            }
            Text {
              width: view.hoursW
              horizontalAlignment: Text.AlignRight
              text: Model.fmtHours(prow.pt.minutes)
              color: view.panel.fg
              font.family: view.panel.font
              font.pixelSize: Style.font.body
            }
            Text {
              width: view.incomeW
              horizontalAlignment: Text.AlignRight
              text: view.money(prow.pt.income)
              color: view.panel.fg
              font.family: view.panel.font
              font.pixelSize: Style.font.body
            }
            Item {
              width: view.budgetW
              height: Style.font.body * 1.4

              ProgressBar {
                visible: !!prow.budget
                anchors.left: parent.left
                anchors.leftMargin: Style.spacing.xxl
                anchors.verticalCenter: parent.verticalCenter
                width: Style.space(70)
                fraction: prow.budget ? prow.budget.fraction : 0
                danger: !!prow.budget && prow.budget.fraction > 0.9
                foreground: view.panel.fg
              }
              Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: !prow.budget ? "" : (prow.budget.type === "hours"
                        ? Math.round(prow.budget.used) + " of " + prow.budget.budget + " h"
                        : Model.fmtMoneyShort(prow.budget.used, view.currency) + " of " + Model.fmtMoneyShort(prow.budget.budget, view.currency))
                color: prow.budget && prow.budget.fraction > 0.9 ? view.panel.urgent : view.panel.dim
                font.family: view.panel.font
                font.pixelSize: Style.font.bodySmall
              }
            }
          }
        }
      }
    }
  }

  Text {
    text: "Amounts excl. VAT. Budget used counts every hour ever booked on the project, not just this month."
    color: view.panel.faint
    font.family: view.panel.font
    font.pixelSize: Style.font.caption
  }
}
