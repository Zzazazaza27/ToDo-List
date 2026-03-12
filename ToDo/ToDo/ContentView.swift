//
//  ContentView.swift
//  ToDo
//
//  Created by Zaza on 12.03.2026.
//

import SwiftUI
import UIKit

struct RootViewControllerHost: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        TodoListRouter.createModule()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

struct ContentView: View {
    var body: some View {
        RootViewControllerHost()
            .ignoresSafeArea()
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
