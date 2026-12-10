//
//  Data+PhotoDate.swift
//  StreetFriends
//
//  Created by kimhyojeong on 12/10/26.
//

import Foundation
import ImageIO

extension Data {
    /// 사진 파일의 EXIF에서 찍은 날짜를 읽어요. 정보가 없으면 nil
    var photoTakenDate: Date? {
        guard let source = CGImageSourceCreateWithData(self as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let exif = properties[kCGImagePropertyExifDictionary] as? [CFString: Any],
              let text = exif[kCGImagePropertyExifDateTimeOriginal] as? String
        else { return nil }
        
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy:MM:dd HH:mm:ss" // EXIF 날짜 형식 (예: 2026:12:01 15:30:12)
        return formatter.date(from: text)
    }
}
