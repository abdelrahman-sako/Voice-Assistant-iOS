//
//  VoiceAssistantView.swift
//  LabibaBotFramwork
//
//  Created by Abdulrahman on 7/31/19.
//  Copyright © 2019 Abdul Rahman. All rights reserved.
//

import UIKit
import Speech
import MobileCoreServices

//import MediaPlayer


protocol VoiceRecognitionProtocol {
    func didStartSpeechToText()
    func finishRecognitionWithText(text:String)
    func didRecognizeText(text:String)
    func didStopRecording()
    func changeFromVoiceToKeyboardType()
}

final class VoiceMicrophoneButton: UIButton {
    override func layoutSubviews() {
        super.layoutSubviews()
        // Use unscaled bounds even while the recording animation changes the frame.
        layer.cornerRadius = min(bounds.width, bounds.height) / 2
    }
}

class VoiceAssistantView: UIView {
    
    @IBOutlet weak var suggestionCollectionView: UICollectionView!
    class func create() -> VoiceAssistantView
    {
        return bundle.loadNibNamed(String(describing: VoiceAssistantView.self), owner: nil, options: nil)![0] as! VoiceAssistantView
    }
    
    @IBOutlet weak var suggestionsHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var swiftyWavesView: SwiftyWaveView!
    @IBOutlet weak var micButton: UIButton!
    @IBOutlet weak var keyboardButton: UIButton!
    @IBOutlet weak var attchmentButton: UIButton!
    @IBOutlet weak var backgroundView: UIView!
    
    var delegate:VoiceRecognitionProtocol?
    let speechToTextManager = SpeechToTextManager.shared
    var isAnimating:Bool = false
    var suggestions : [String] = AssistantConfig.config.suggestions
    var onSuggestionClicked: ((String)->Void)?
    
    static var HEIGHT: CGFloat = {
        switch UIScreen.current {
        case .iPhone5_8 ,.iPhone6_1 , .iPhone6_5:
            return 170
        case .iPhone5_5 :
            return 190
        case  .iPad9_7, .iPad10_5 ,.iPad12_9,.ipad:
            return 200
        default:
            return 170
        }
    }()
    
    override func awakeFromNib() {
        self.layoutIfNeeded()
        swiftyWavesView.isHidden = true
        suggestionsHeightConstraint.constant = suggestions.isEmpty ? 0 : 45
        swiftyWavesView.colors = AssistantConfig.micViewTheme.waveColors
        suggestionCollectionView.register(cellClass: SuggestionCell.self)
        suggestionCollectionView.delegate = self
        suggestionCollectionView.dataSource = self
        backgroundView.backgroundColor = AssistantConfig.sheetViewTheme.viewStyle.backgroundColor
        if let image = AssistantConfig.micViewTheme.image {
            micButton.setImage(image, for: .normal)
        }
        //        micButton.tintColor = Labiba._MicButtonTintColor
        //        keyboardButton.tintColor = Labiba._KeyboardIconTintColor
        //        attchmentButton.tintColor = Labiba._KeyboardIconTintColor
        //        micButton.backgroundColor = Labiba._MicButtonBackGroundColor
        //        micButton.alpha = Labiba._MicButtonAlpha
        
        micButton.tintColor = AssistantConfig.micViewTheme.viewStyle.tintColor
        //        keyboardButton.tintColor = Labiba.VoiceAssistantView.keyboardButton.tintColor
        //        attchmentButton.tintColor = Labiba.VoiceAssistantView.attachmentButton.tintColor
        micButton.backgroundColor = AssistantConfig.micViewTheme.viewStyle.backgroundColor
        //  micButton.alpha = Labiba.VoiceAssistantView.micButton.alpha
        
        micButton.imageView?.contentMode = .scaleAspectFit
        //        micButton.setImage(Labiba._MicButtonIcon, for: .normal)
        //        keyboardButton.setImage(Labiba._KeyboardButtonIcon, for: .normal)
        //        attchmentButton.setImage(Labiba._AttachmentButtonIcon, for: .normal)
        //        attchmentButton.isHidden = Labiba.isAttachmentButtonHidden
        
        // micButton.setImage(Labiba.VoiceAssistantView.micButton.icon, for: .normal)
        //        keyboardButton.setImage(Labiba.VoiceAssistantView.keyboardButton.icon, for: .normal)
        //        attchmentButton.setImage(Labiba.VoiceAssistantView.attachmentButton.icon, for: .normal)
        //        attchmentButton.isHidden = Labiba.VoiceAssistantView.attachmentButton.isHidden
        
        backgroundView.applySemanticAccordingToBotLang()
        //        if Labiba.Bot_Type == .voiceAndKeyboard || Labiba.Bot_Type == .voiceToVoice{
        //            keyboardButton.isHidden = false
        //
        //        }
        
        //        if let colors = Labiba._bottomBackgroundGradient {
        //            self.applyGradient(colours: colors.colors, locations: nil)
        //        }
        //        switch Labiba.VoiceAssistantView.background {
        //        case .solid(color: let color):
        //            self.backgroundView.backgroundColor = color
        //        case .gradient(gradientSpecs: let grad):
        //            self.applyGradient(colours:grad.colors, locations: nil)
        //        case .image(image: _):break
        //        }
        
        
        
        speechToTextManager.delegate = self
        // activateHeadPhonesStatus()
    }

    //    func activateHeadPhonesStatus(){
    //        NotificationCenter.default.addObserver(self, selector: #selector(audioRouteChangeListener(_:)), name: AVAudioSession.routeChangeNotification, object: nil)
    //    }
    //
    //    @objc func audioRouteChangeListener(_ notification:Notification) {
    //        guard let userInfo = notification.userInfo,
    //            let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
    //            let reason = AVAudioSession.RouteChangeReason(rawValue:reasonValue) else {
    //                return
    //        }
    //        switch reason {
    //        case .unknown:
    //            if isListening{
    //                 self.finishRecording(submitTextIfExist:false)
    //            }else{
    //               self.startRecording(_ :UIButton())
    //            }
    //
    //        default:
    //            break
    //        }
    //
    //    }
    
    
    
    func popUp(on view: UIView) -> Void
    {
        let root = view
        let r = root.frame
        let w = r.size.width
        _ = r.size.height
        self.frame = CGRect(x: 0, y: 0 , width: w, height: VoiceAssistantView.HEIGHT )
        let views = UIView(frame: CGRect(x: 0, y: 0 , width: w, height: 200 ))
        views.backgroundColor = .red
        root.addSubview(self)
        //root.addSubview(views)
        let ty = root.frame.height - self.frame.size.height - 20
        self.reconfigure(y: ty)
    }
    
    
    
    func dismiss() -> Void
    {
        self.removeFromSuperview()
    }
    
    
    
    private let topViewC = getTheMostTopViewController()
    
    
    func reconfigure(y: CGFloat) -> Void
    {
        let insets = topViewC?.additionalSafeAreaInsets
        
        var f = self.frame
        f.origin.y = y - (insets?.bottom ?? 0.0)
        self.frame = f
    }
    
    func startRecordingAnimation()  {
        swiftyWavesView?.stop()
        micButton.isEnabled = false // app could crash if user press the micButton while it's animating because it will start speechToText on the same bus again
        DispatchQueue.main.asyncAfter(deadline: .now() + (isAnimating ? 0.2 : 0)) {
            UIView.animate(withDuration: 0.2, animations: {
                self.micButton.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
            }) { (result) in
                guard self.speechToTextManager.isRecording || self.speechToTextManager.isStarting else {
                    self.swiftyWavesView.isHidden = true
                    self.swiftyWavesView?.stop()
                    self.micButton.isHidden = false
                    self.micButton.transform = .identity
                    self.isAnimating = false
                    self.micButton.isEnabled = true
                    return
                }
                self.swiftyWavesView.isHidden = false
                self.micButton.isHidden = true
                self.keyboardButton.isHidden = true
                //                if !Labiba.VoiceAssistantView.attachmentButton.isHidden {
                //                    self.attchmentButton.isHidden = true
                //                }
                self.isAnimating = false
                self.micButton.isEnabled = true
            }
        }
        
        isAnimating = true
        swiftyWavesView.start()
    }
    
    @IBAction func startRecording(_ sender: UIButton) {
        startRecordingAnimation()
        speechToTextManager.start()
    }
    
    @IBAction func keybordTypeAction(_ sender: Any) {
        //        delegate?.changeFromVoiceToKeyboardType()
        //        if Labiba.Bot_Type == .voiceToVoice {
        //            Labiba.setEnableTextToSpeech(enable: false)
        //        }
    }
    @IBAction func attachmentAction(_ sender: UIButton) {
        //        let topVC = getTheMostTopViewController()
        //        let documentPicker = UIDocumentPickerViewController(documentTypes:  Labiba.VoiceAssistantView.attachmentTypes.map({ $0 as String }), in: .import)
        //        documentPicker.delegate = self
        //        topVC?.present(documentPicker, animated: true, completion: nil)
    }
}

extension VoiceAssistantView : SpeechToTextDelegate {
    func speechToTextDidStartRecognition() {
        startRecordingAnimation()
    }
    func speechToText(didRecognizeText text: String) {
        
    }
    
    func speechToText(didFinishWithText text: String) {
        delegate?.finishRecognitionWithText(text: text)
        self.swiftyWavesView?.stop()
    }
    
    func speechToText(updateVoicePowerInDB dbPower: Float) {
        self.swiftyWavesView?.voicePower = CGFloat(dbPower)
    }
    
    func speechToTextFinishRecording() {
        DispatchQueue.main.asyncAfter(deadline: .now() + (isAnimating ? 0.2 : 0)) {
            guard !self.speechToTextManager.isRecording, !self.speechToTextManager.isStarting else {
                return
            }
            self.swiftyWavesView.isHidden = true
            //            if Labiba.Bot_Type == .voiceAndKeyboard || Labiba.Bot_Type == .voiceToVoice {
            //                self.keyboardButton.isHidden = false
            //                if !Labiba.VoiceAssistantView.attachmentButton.isHidden {
            //                    self.attchmentButton.isHidden = false
            //                }
            //            }
            UIView.animate(withDuration: 0.3, animations: {
                self.micButton.isHidden = false
                self.micButton.transform = CGAffineTransform(scaleX: 1, y:1)
            }) { (result) in
                self.isAnimating = false
                self.micButton.isEnabled = true
            }
        }
        isAnimating = true
        self.swiftyWavesView?.stop()
        delegate?.didStopRecording()
    }
    
    
    
}



extension VoiceAssistantView: UICollectionViewDelegate , UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return suggestions.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let suggestion = suggestions[indexPath.row]
        let cell = collectionView.dequeueReusableCell(withClass: SuggestionCell.self, for:  indexPath)
        cell.setData(data: suggestion)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let suggestion = suggestions[indexPath.row]
        onSuggestionClicked?(suggestion)
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let height = collectionView.frame.height
        
        let label = UILabel(frame: CGRect.zero)
        label.text = suggestions[indexPath.item]
        label.sizeToFit()
        return CGSize(width: label.frame.width + 8, height: height)
    }
    
}
