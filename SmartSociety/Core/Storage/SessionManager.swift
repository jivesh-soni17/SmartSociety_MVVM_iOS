import Foundation

struct UserModel: Codable {
    let userId: String
    let userName: String
    let userMobile: String
    let userEmail: String?
    let userProfilePic: String?
    let userType: String?
    let userEmploymentType: String?
    let societyId: String
    let societyName: String
    let unitId: String
    let unitName: String
    let blockName: String?
    let userStatus: String?
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case userName = "user_name"
        case userMobile = "user_mobile"
        case userEmail = "user_email"
        case userProfilePic = "user_profile_pic"
        case userType = "user_type"
        case userEmploymentType = "user_employment_type"
        case societyId = "society_id"
        case societyName = "society_name"
        case unitId = "unit_id"
        case unitName = "unit_name"
        case blockName = "block_name"
        case userStatus = "user_status"
    }
}

struct SocietyUnitModel: Codable {
    let societyId: String
    let societyName: String
    let societyAddress: String?
    let unitId: String
    let unitName: String
    let blockName: String?
    let userType: String?
    let userStatus: String?
    let societyLogo: String?
    
    enum CodingKeys: String, CodingKey {
        case societyId = "society_id"
        case societyName = "society_name"
        case societyAddress = "society_address"
        case unitId = "unit_id"
        case unitName = "unit_name"
        case blockName = "block_name"
        case userType = "user_type"
        case userStatus = "user_status"
        case societyLogo = "society_logo"
    }
}

final class SessionManager {
    static let shared = SessionManager()
    
    private(set) var currentUser: UserModel?
    private(set) var currentSociety: SocietyUnitModel?
    private(set) var availableSocieties: [SocietyUnitModel] = []
    
    var isLoggedIn: Bool {
        return currentUser != nil && (LocalStorage.shared.getPrimitive(forKey: AppConstants.StorageKeys.isUserLoggedIn) as? Bool ?? false)
    }
    
    private init() {
        loadSession()
    }
    
    func saveUserSession(user: UserModel, societies: [SocietyUnitModel], apiKey: String?) {
        self.currentUser = user
        self.availableSocieties = societies
        if let firstSociety = societies.first(where: { $0.societyId == user.societyId && $0.unitId == user.unitId }) ?? societies.first {
            self.currentSociety = firstSociety
        }
        
        LocalStorage.shared.set(user, forKey: AppConstants.StorageKeys.currentUser)
        LocalStorage.shared.set(societies, forKey: AppConstants.StorageKeys.userSocietyList)
        LocalStorage.shared.set(currentSociety, forKey: AppConstants.StorageKeys.selectedSociety)
        LocalStorage.shared.setPrimitive(true, forKey: AppConstants.StorageKeys.isUserLoggedIn)
        
        if let key = apiKey {
            LocalStorage.shared.setPrimitive(key, forKey: AppConstants.StorageKeys.apiKey)
        }
        
        NotificationCenter.default.post(name: AppConstants.NotificationNames.userDidLogin, object: nil)
    }
    
    func switchSociety(to society: SocietyUnitModel) {
        self.currentSociety = society
        LocalStorage.shared.set(society, forKey: AppConstants.StorageKeys.selectedSociety)
        NotificationCenter.default.post(name: AppConstants.NotificationNames.societyChanged, object: society)
    }
    
    func logout() {
        self.currentUser = nil
        self.currentSociety = nil
        self.availableSocieties = []
        
        LocalStorage.shared.remove(forKey: AppConstants.StorageKeys.currentUser)
        LocalStorage.shared.remove(forKey: AppConstants.StorageKeys.selectedSociety)
        LocalStorage.shared.remove(forKey: AppConstants.StorageKeys.userSocietyList)
        LocalStorage.shared.remove(forKey: AppConstants.StorageKeys.isUserLoggedIn)
        LocalStorage.shared.remove(forKey: AppConstants.StorageKeys.apiKey)
        
        NotificationCenter.default.post(name: AppConstants.NotificationNames.userDidLogout, object: nil)
    }
    
    private func loadSession() {
        self.currentUser = LocalStorage.shared.get(forKey: AppConstants.StorageKeys.currentUser, as: UserModel.self)
        self.currentSociety = LocalStorage.shared.get(forKey: AppConstants.StorageKeys.selectedSociety, as: SocietyUnitModel.self)
        self.availableSocieties = LocalStorage.shared.get(forKey: AppConstants.StorageKeys.userSocietyList, as: [SocietyUnitModel].self) ?? []
    }
}
