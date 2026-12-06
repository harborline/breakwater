//
//  AboutView.swift
//  NetBirdiOS
//
//  Created by Pascal Fischer on 01.08.23.
//

import SwiftUI
import NetBirdSDK

struct AboutView: View {
    @EnvironmentObject var viewModel: ViewModel

    var body: some View {
        List {
            Section {
                HStack {
                    Spacer()
                    VStack(spacing: 12) {
                        HarborlineWordmark()
                        VStack(spacing: 4) {
                            Text("Version \(appVersion)")
                                .font(.custom("Nunito-Regular", size: 15, relativeTo: .subheadline))
                                .foregroundColor(Color("TextSecondary"))
                            Text("Core \(goVersion)")
                                .font(.custom("Nunito-Regular", size: 12, relativeTo: .caption))
                                .foregroundColor(Color("TextSecondary"))
                        }
                    }
                    Spacer()
                }
                .listRowBackground(Color.clear)
            }

            Section {
                if let termsURL = URL(string: "https://www.gnu.org/licenses/gpl-3.0.html") {
                    Link(destination: termsURL) {
                        HStack {
                            Text("GNU General Public License v3")
                                .foregroundColor(Color("TextPrimary"))
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(Color("TextSecondary"))
                                .font(.custom("Nunito-Regular", size: 14))
                        }
                    }
                }

                if let privacyURL = URL(string: "https://theharborline.co/privacy") {
                    Link(destination: privacyURL) {
                        HStack {
                            Text("Privacy policy")
                                .foregroundColor(Color("TextPrimary"))
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(Color("TextSecondary"))
                                .font(.custom("Nunito-Regular", size: 14))
                        }
                    }
                }
                Link("Terms of use", destination: URL(string: "https://theharborline.co/terms")!)
                Link("Support", destination: URL(string: "https://theharborline.co/support")!)
                Link("Breakwater VPN corresponding source", destination: URL(string: "https://github.com/harborline/breakwater")!)
                Link("Upstream source and attribution", destination: URL(string: "https://github.com/netbirdio/ios-client")!)
            }

            Section {
                HStack {
                    Spacer()
                    Text("Breakwater VPN by The Harborline Company")
                        .font(.custom("Nunito-Regular", size: 13, relativeTo: .footnote))
                        .foregroundColor(Color("TextSecondary"))
                    Spacer()
                }
                .listRowBackground(Color.clear)
            }
        }
        .listStyle(InsetGroupedListStyle())
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "unknown"
    }

    /// Version of the Go client baked into NetBirdSDK.xcframework at compile time.
    private var goVersion: String {
        let version = NetBirdSDKGoClientVersion()
        return version.isEmpty ? "unknown" : version
    }
}

struct AboutView_Previews: PreviewProvider {
    static var previews: some View {
        AboutView()
    }
}
