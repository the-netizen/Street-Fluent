import SwiftUI

/// Month title with arrows, and a row of seven days.
/// Which week and day are showing is decided by HomeViewModel.
struct WeeklyCalendarView: View {
    var viewModel: HomeViewModel
    let studyDays: Set<Date>   // days that get a dot

    private let calendar = Calendar.current

    var body: some View {
        VStack(spacing: 8) {
            header

            HStack(spacing: 0) {
                ForEach(viewModel.weekDays, id: \.self) { day in
                    Button {
                        viewModel.selectedDate = day
                    } label: {
                        DayCell(
                            date: day,
                            isSelected: calendar.isDate(day, inSameDayAs: viewModel.selectedDate),
                            didStudy: studyDays.contains(calendar.startOfDay(for: day))
                        )
                        .frame(maxWidth: .infinity)
                        .contentShape(.rect) // the whole column is tappable
                    }
                    .buttonStyle(.plain)
                    .disabled(day > Date()) // can't pick the future
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private var header: some View {
        HStack {
            Button { viewModel.showPreviousWeek() } label: {
                Image(systemName: "chevron.backward").frame(width: 44, height: 44)
            }
            .accessibilityLabel(AppStrings.previousWeek)

            Spacer()
            Text(viewModel.monthLabel)
                .font(.title3.weight(.semibold))
            Spacer()

            Button { viewModel.showNextWeek() } label: {
                Image(systemName: "chevron.forward").frame(width: 44, height: 44)
            }
            .accessibilityLabel(AppStrings.nextWeek)
            .disabled(!viewModel.canGoToNextWeek)
            .opacity(viewModel.canGoToNextWeek ? 1 : 0.4)
        }
        .buttonStyle(.plain)
        .font(.subheadline)
    }
}

struct DayCell: View {
    let date: Date
    let isSelected: Bool
    let didStudy: Bool

    var body: some View {
        VStack(spacing: 6) {
            Text(date.formatted(.dateTime.weekday(.narrow))) // S, M, T...
                .font(.caption)

            Text("\(Calendar.current.component(.day, from: date))")
                .font(.callout)
                .foregroundStyle(isSelected ? Color(.systemBackground) : Color.primary)
                .frame(width: 34, height: 34)
                .background(isSelected ? Color.road : Color.clear, in: .circle)

            Capsule()
                .fill(didStudy ? Color.sage : Color.clear)
                .frame(width: 8, height: 5)
        }
        .opacity(date > Date() ? 0.5 : 1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(date.formatted(date: .complete, time: .omitted) + (didStudy ? AppStrings.studied : ""))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    WeeklyCalendarView(viewModel: HomeViewModel(),
                       studyDays: [Calendar.current.startOfDay(for: Date())])
}
