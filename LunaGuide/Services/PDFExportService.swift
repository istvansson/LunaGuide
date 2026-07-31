import Foundation
import PDFKit
import UIKit
import CoreData

class PDFExportService {

    static func generateReport(symptoms: [Symptom], cycles: [Cycle]) -> Data {

        let pdfMetaData = [
            kCGPDFContextCreator: "Luna Guide",
            kCGPDFContextAuthor: "User",
            kCGPDFContextTitle: "Health Report"
        ] as CFDictionary

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as? [String: Any] ?? [:]

        let pageWidth: CGFloat = 612
        let pageHeight: CGFloat = 792

        let renderer = UIGraphicsPDFRenderer(
            bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight),
            format: format
        )

        let data = renderer.pdfData { context in

            context.beginPage()

            let title = "Luna Guide Health Report"

            title.draw(
                at: CGPoint(x: 50, y: 50),
                withAttributes: [
                    .font: UIFont.boldSystemFont(ofSize: 20)
                ]
            )

            var yPosition: CGFloat = 100

            // MARK: Cycle summary
            let avgCycle = calculateAverageCycle(cycles: cycles)

            drawText("Average Cycle: \(avgCycle) days", y: &yPosition)

            // MARK: Symptoms summary
            let moodAvg = average(symptoms.map { Int($0.mood) })
            let energyAvg = average(symptoms.map { Int($0.energy) })

            drawText("Mood avg: \(moodAvg)", y: &yPosition)
            drawText("Energy avg: \(energyAvg)", y: &yPosition)

            // MARK: Notes
            drawText("Notes:", y: &yPosition)

            for symptom in symptoms.suffix(5) {
                drawText(symptom.notes ?? "-", y: &yPosition)
            }
        }

        return data
    }

    // MARK: Helpers

    static func drawText(_ text: String, y: inout CGFloat) {

        text.draw(
            at: CGPoint(x: 50, y: y),
            withAttributes: [
                .font: UIFont.systemFont(ofSize: 12)
            ]
        )

        y += 20
    }

    static func average(_ values: [Int]) -> Int {
        guard !values.isEmpty else { return 0 }

        return values.reduce(0, +) / values.count
    }

    static func calculateAverageCycle(cycles: [Cycle]) -> Int {
        guard !cycles.isEmpty else { return 28 }

        let lengths = cycles.map { Int($0.length) }

        return average(lengths)
    }
}
