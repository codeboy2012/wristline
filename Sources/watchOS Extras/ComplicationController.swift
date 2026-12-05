import ClockKit
import CoreData


class ComplicationController: NSObject, CLKComplicationDataSource {
    
    // MARK: - Complication Configuration

    func getComplicationDescriptors(handler: @escaping ([CLKComplicationDescriptor]) -> Void) {
        let descriptors = [
            CLKComplicationDescriptor(identifier: "complication", displayName: "Wristline", supportedFamilies:[
                .circularSmall,
                .modularSmall,
                .utilitarianLarge,
                .extraLarge
            ])
            // Multiple complication support can be added here with more descriptors
        ]
        
        // Call the handler with the currently supported complication descriptors
        handler(descriptors)
    }
    
    func handleSharedComplicationDescriptors(_ complicationDescriptors: [CLKComplicationDescriptor]) {
        // Do any necessary work to support these newly shared complication descriptors
    }

    // MARK: - Timeline Configuration
    
    func getTimelineEndDate(for complication: CLKComplication, withHandler handler: @escaping (Date?) -> Void) {
        // Call the handler with the last entry date you can currently provide or nil if you can't support future timelines
        handler(nil)
    }
    
    func getPrivacyBehavior(for complication: CLKComplication, withHandler handler: @escaping (CLKComplicationPrivacyBehavior) -> Void) {
        // Call the handler with your desired behavior when the device is locked
        handler(.showOnLockScreen)
    }

    // MARK: - Timeline Population
    
    func getCurrentTimelineEntry(for complication: CLKComplication, withHandler handler: @escaping (CLKComplicationTimelineEntry?) -> Void) {
        guard let template = template(for: complication.family, unreadCount: UnreadCounter.count()) else {
            handler(nil)
            return
        }
        
        // Call the handler with the current timeline entry
        handler(CLKComplicationTimelineEntry(date: Date(), complicationTemplate: template))
    }
    
    func getTimelineEntries(for complication: CLKComplication, after date: Date, limit: Int, withHandler handler: @escaping ([CLKComplicationTimelineEntry]?) -> Void) {
        // Call the handler with the timeline entries after the given date
        handler(nil)
    }

    // MARK: - Sample Templates
    
    func getLocalizableSampleTemplate(for complication: CLKComplication, withHandler handler: @escaping (CLKComplicationTemplate?) -> Void) {
        // This method will be called once per supported complication, and the results will be cached
        handler(template(for: complication.family, unreadCount: 3))
    }
    
    
    // MARK: - Templates
    /// Returns the template for a complication family, showing the supplied unread count.
    private func template(for family: CLKComplicationFamily, unreadCount: Int) -> CLKComplicationTemplate? {
        switch family {
        case .circularSmall:
            return CLKComplicationTemplateCircularSmallSimpleText(textProvider: compactProvider(for: unreadCount))
        case .modularSmall:
            return CLKComplicationTemplateModularSmallSimpleText(textProvider: compactProvider(for: unreadCount))
        case .utilitarianLarge:
            return CLKComplicationTemplateUtilitarianLargeFlat(textProvider: CLKSimpleTextProvider(text: summary(for: unreadCount)))
        case .extraLarge:
            return CLKComplicationTemplateExtraLargeSimpleText(textProvider: CLKSimpleTextProvider(text: "\(unreadCount)"))
        default:
            return nil
        }
    }
    
    /// The count as it fits in the compact circular and modular families.
    private func compactProvider(for unreadCount: Int) -> CLKTextProvider {
        CLKSimpleTextProvider(text: unreadCount > 99 ? "99+" : "\(unreadCount)")
    }
    
    /// A longer description of the count for the wide families.
    private func summary(for unreadCount: Int) -> String {
        unreadCount == 0 ? "No unread" : "\(unreadCount) unread"
    }
}


/// Reads the unread count from the app's Core Data store without disturbing it.
private enum UnreadCounter {
    /// The name used for both the Core Data model and its SQLite store.
    private static let storeName = "Matrix"
    
    /// The total number of unread messages across every room the user is in.
    static func count() -> Int {
        guard
            let modelURL = Bundle.main.url(forResource: storeName, withExtension: "momd"),
            let model = NSManagedObjectModel(contentsOf: modelURL)
        else { return 0 }
        
        let storeURL = NSPersistentContainer.defaultDirectoryURL()
            .appendingPathComponent("\(storeName).sqlite")
        
        guard FileManager.default.fileExists(atPath: storeURL.path) else { return 0 }
        
        let coordinator = NSPersistentStoreCoordinator(managedObjectModel: model)
        
        do {
            _ = try coordinator.addPersistentStore(type: .sqlite,
                                                   at: storeURL,
                                                   options: [NSReadOnlyPersistentStoreOption: true])
        } catch {
            return 0
        }
        
        let context = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
        context.persistentStoreCoordinator = coordinator
        
        let request = NSFetchRequest<NSDictionary>(entityName: "Room")
        request.predicate = NSPredicate(format: "isSpace != true")
        request.resultType = .dictionaryResultType
        request.propertiesToFetch = ["unreadCount"]
        
        guard let rows = try? context.fetch(request) else { return 0 }
        
        return rows.reduce(0) { total, row in
            total + ((row["unreadCount"] as? NSNumber)?.intValue ?? 0)
        }
    }
}


/// Asks ClockKit to rebuild the watch face complication after the unread count changes.
enum ComplicationUpdater {
    static func reloadUnreadCount() {
        let server = CLKComplicationServer.sharedInstance()
        server.activeComplications?.forEach { server.reloadTimeline(for: $0) }
    }
}
