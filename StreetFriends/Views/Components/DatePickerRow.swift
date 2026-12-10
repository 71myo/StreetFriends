//
//  DatePickerRow.swift
//  StreetFriends
//
//  Created by Hyojeong on 9/1/25.
//

import SwiftUI

struct DatePickerRow: View {
    let title: String
    @Binding var date: Date
    var latestDate: Date = .now // 고를 수 있는 마지막 날짜 (기본값: 오늘)
    
    var body: some View {
        Text(date.formattedDot)
            .font(.pretendard(.medium, size: 16))
            .foregroundStyle(.netural60)
            .padding(12)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .frame(minHeight: 40)
            .accessibilityHidden(true)
            .overlay(alignment: .trailing) {
                DatePicker(title, selection: $date,
                           in: ...latestDate, // 이 날짜 이후는 선택 불가 (기본: 미래 날짜 방지)
                           displayedComponents: .date)
                .labelsHidden()
                .tint(.green60)
                .colorMultiply(.clear)
            }
    }
}

#Preview {
    DatePickerRow(title: "마주친 날", date: .constant(.now))
}
